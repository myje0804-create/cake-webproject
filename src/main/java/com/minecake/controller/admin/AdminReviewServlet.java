package com.minecake.controller.admin;

import java.io.IOException;
import java.sql.SQLException;

import com.minecake.dao.ReviewDAO;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

/**
 * AdminReviewServlet — 관리자 후기 관리 (예지)
 * (관리자인지는 AdminFilter가 먼저 확인함)
 *
 * GET  /admin/review?status=all|visible|hidden&star=all|5|4|3|low&page=1
 *        → 요약 숫자 + 후기 목록(20개씩) → admin/reviewList.jsp
 * POST /admin/review  action=hide|show|delete, reviewId
 *        → 숨김 / 다시 보이기 / 삭제 후 보던 목록으로 (redirect)
 */
@WebServlet("/admin/review")
public class AdminReviewServlet extends HttpServlet {

    public static final int PAGE_SIZE = 20;
    private final ReviewDAO reviewDAO = new ReviewDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");
        String status = cleanStatus(req.getParameter("status"));
        String star = cleanStar(req.getParameter("star"));
        int page = parsePage(req.getParameter("page"));

        try {
            int total = reviewDAO.countForAdmin(status, star);
            int totalPages = Math.max(1, (total + PAGE_SIZE - 1) / PAGE_SIZE);
            if (page > totalPages) page = totalPages;

            req.setAttribute("status", status);
            req.setAttribute("star", star);
            req.setAttribute("page", page);
            req.setAttribute("totalPages", totalPages);
            req.setAttribute("filteredCount", total);
            req.setAttribute("reviews", reviewDAO.findForAdmin(status, star, (page - 1) * PAGE_SIZE, PAGE_SIZE));
            req.setAttribute("summary", reviewDAO.countSummary());
            req.setAttribute("avgRating", reviewDAO.findAverageRating());
            req.setAttribute("msg", req.getParameter("msg"));
            req.getRequestDispatcher("/admin/reviewList.jsp").forward(req, resp);
        } catch (SQLException e) {
            throw new ServletException("후기 목록을 불러오지 못했어요.", e);
        }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");
        String ctx = req.getContextPath();

        int id;
        try { id = Integer.parseInt(req.getParameter("reviewId").trim()); }
        catch (Exception e) { resp.sendError(HttpServletResponse.SC_BAD_REQUEST, "후기 번호가 없어요."); return; }

        String action = req.getParameter("action");
        // 처리 후 보던 필터·페이지 그대로 돌아가기
        String back = "status=" + cleanStatus(req.getParameter("status"))
                    + "&star=" + cleanStar(req.getParameter("star"))
                    + "&page=" + parsePage(req.getParameter("page"));

        try {
            String msg;
            if ("hide".equals(action)) {
                reviewDAO.updateHidden(id, true);
                msg = "hidden";
            } else if ("show".equals(action)) {
                reviewDAO.updateHidden(id, false);
                msg = "shown";
            } else if ("delete".equals(action)) {
                reviewDAO.delete(id);
                resp.sendRedirect(ctx + "/admin/review?" + back + "&msg=deleted");
                return;
            } else {
                resp.sendError(HttpServletResponse.SC_BAD_REQUEST, "알 수 없는 작업이에요.");
                return;
            }
            resp.sendRedirect(ctx + "/admin/review?" + back + "&msg=" + msg + "#r" + id);
        } catch (SQLException e) {
            throw new ServletException("후기를 처리하지 못했어요.", e);
        }
    }

    private static String cleanStatus(String s) {
        return ("visible".equals(s) || "hidden".equals(s)) ? s : "all";
    }

    private static String cleanStar(String s) {
        return ("5".equals(s) || "4".equals(s) || "3".equals(s) || "low".equals(s)) ? s : "all";
    }

    private static int parsePage(String s) {
        try { return Math.max(1, Integer.parseInt(s.trim())); }
        catch (Exception e) { return 1; }
    }
}

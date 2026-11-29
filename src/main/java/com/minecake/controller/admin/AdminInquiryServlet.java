package com.minecake.controller.admin;

import java.io.IOException;
import java.sql.SQLException;

import com.minecake.dao.SupportDAO;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

/**
 * AdminInquiryServlet — 관리자 1:1 문의 답변 (예지)
 * (관리자인지는 AdminFilter가 먼저 확인함)
 *
 * GET  /admin/inquiry?filter=waiting|done     문의 목록 (기본: 전체, 답변 대기가 위로) → admin/inquiryList.jsp
 * POST /admin/inquiry  inquiryId, answer      답변 저장·수정 → 목록으로 (redirect)
 */
@WebServlet("/admin/inquiry")
public class AdminInquiryServlet extends HttpServlet {

    public static final int MAX_ANSWER = 2000;
    private final SupportDAO supportDAO = new SupportDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");
        String filter = req.getParameter("filter");
        if (!"waiting".equals(filter) && !"done".equals(filter)) filter = "all";
        try {
            req.setAttribute("filter", filter);
            req.setAttribute("inquiries", supportDAO.findAllInquiries(filter));
            req.setAttribute("waitingCount", supportDAO.countWaitingInquiries());
            req.setAttribute("msg", req.getParameter("msg"));
            req.getRequestDispatcher("/admin/inquiryList.jsp").forward(req, resp);
        } catch (SQLException e) {
            throw new ServletException("문의 목록을 불러오지 못했어요.", e);
        }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");
        String ctx = req.getContextPath();
        String back = req.getParameter("filter");
        String backQuery = ("waiting".equals(back) || "done".equals(back)) ? "&filter=" + back : "";

        int id;
        try { id = Integer.parseInt(req.getParameter("inquiryId").trim()); }
        catch (Exception e) { resp.sendError(HttpServletResponse.SC_BAD_REQUEST, "문의 번호가 없어요."); return; }

        String answer = req.getParameter("answer") == null ? "" : req.getParameter("answer").trim();
        if (answer.isEmpty()) {
            resp.sendRedirect(ctx + "/admin/inquiry?msg=empty" + backQuery + "#q" + id);
            return;
        }
        if (answer.length() > MAX_ANSWER) answer = answer.substring(0, MAX_ANSWER);

        try {
            supportDAO.answerInquiry(id, answer);
            resp.sendRedirect(ctx + "/admin/inquiry?msg=answered" + backQuery + "#q" + id);
        } catch (SQLException e) {
            throw new ServletException("답변을 저장하지 못했어요.", e);
        }
    }
}

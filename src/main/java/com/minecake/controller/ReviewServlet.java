package com.minecake.controller;

import java.io.File;
import java.io.IOException;
import java.io.InputStream;
import java.net.URLEncoder;
import java.nio.file.Files;
import java.nio.file.StandardCopyOption;
import java.sql.SQLException;

import com.minecake.dao.OrderDAO;
import com.minecake.dao.ReviewDAO;
import com.minecake.dto.Member;
import com.minecake.dto.Order;
import com.minecake.dto.OrderItem;
import com.minecake.dto.Review;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.MultipartConfig;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import jakarta.servlet.http.Part;

/**
 * ReviewServlet — 고객 후기 작성 (예지)
 *
 * GET  /review?action=list&sort=latest|high|low&photo=1&page=1   후기 목록 (로그인 필요 없음) → review/list.jsp
 * GET  /review?action=write&orderId=9&productId=77   후기 쓰기 화면 → review/write.jsp
 * POST /review  (multipart) orderId, productId, rating(1~5), content, photo(선택)
 *        → 저장 후 마이페이지로 (redirect)
 *
 * 규칙: 로그인 필수 · 내 주문 · "픽업 완료" 상태 · 그 주문에 있는 케이크 · 한 번만
 * 사진: jpg/png/webp, 5MB 이하 → webapp/images/reviews/user/ 에 저장 (깃에는 안 올라감)
 */
@WebServlet("/review")
@MultipartConfig(maxFileSize = 5 * 1024 * 1024, maxRequestSize = 6 * 1024 * 1024)
public class ReviewServlet extends HttpServlet {

    public static final int PAGE_SIZE = 12;
    public static final int MIN_CONTENT = 10;
    public static final int MAX_CONTENT = 500;
    private static final String UPLOAD_DIR = "/images/reviews/user";

    private final OrderDAO orderDAO = new OrderDAO();
    private final ReviewDAO reviewDAO = new ReviewDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");
        String ctx = req.getContextPath();

        if (!"write".equals(req.getParameter("action"))) {   // 기본: 후기 목록
            list(req, resp);
            return;
        }

        int orderId = toInt(req.getParameter("orderId"));
        int productId = toInt(req.getParameter("productId"));

        Member user = loginUser(req);
        if (user == null) {
            String back = ctx + "/review?action=write&orderId=" + orderId + "&productId=" + productId;
            resp.sendRedirect(ctx + "/member/login.jsp?need=1&returnUrl=" + URLEncoder.encode(back, "UTF-8"));
            return;
        }

        try {
            String problem = check(user, orderId, productId);
            if (problem != null) {
                resp.sendRedirect(ctx + "/order?action=mypage&msg=" + problem);
                return;
            }
            Order order = orderDAO.findById(orderId, user.getMemberId());
            req.setAttribute("order", order);
            req.setAttribute("item", findItem(order, productId));
            req.setAttribute("error", req.getParameter("error"));
            req.getRequestDispatcher("/review/write.jsp").forward(req, resp);
        } catch (SQLException e) {
            throw new ServletException("후기 쓰기 화면을 열지 못했어요.", e);
        }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");
        String ctx = req.getContextPath();

        Member user = loginUser(req);
        if (user == null) {
            resp.sendRedirect(ctx + "/member/login.jsp?need=1");
            return;
        }

        int orderId = toInt(req.getParameter("orderId"));
        int productId = toInt(req.getParameter("productId"));
        int rating = toInt(req.getParameter("rating"));
        String content = req.getParameter("content") == null ? "" : req.getParameter("content").trim();
        String back = ctx + "/review?action=write&orderId=" + orderId + "&productId=" + productId + "&error=";

        try {
            String problem = check(user, orderId, productId);
            if (problem != null) {
                resp.sendRedirect(ctx + "/order?action=mypage&msg=" + problem);
                return;
            }
            if (rating < 1 || rating > 5) { resp.sendRedirect(back + "rating"); return; }
            if (content.length() < MIN_CONTENT) { resp.sendRedirect(back + "short"); return; }
            if (content.length() > MAX_CONTENT) content = content.substring(0, MAX_CONTENT);

            // 사진 (선택)
            String imageUrl = null;
            Part photo = null;
            try { photo = req.getPart("photo"); }
            catch (IllegalStateException tooBig) { resp.sendRedirect(back + "big"); return; }
            if (photo != null && photo.getSize() > 0) {
                imageUrl = savePhoto(photo, orderId, productId);
                if (imageUrl == null) { resp.sendRedirect(back + "type"); return; }
            }

            Review r = new Review();
            r.setOrderId(orderId);
            r.setMemberId(user.getMemberId());
            r.setProductId(productId);
            r.setRating(rating);
            r.setContent(content);
            r.setImageUrl(imageUrl);
            reviewDAO.insert(r);

            resp.sendRedirect(ctx + "/order?action=mypage&msg=reviewed#o" + orderId);
        } catch (SQLException e) {
            throw new ServletException("후기를 저장하지 못했어요.", e);
        }
    }

    /** 후기 목록 — 누구나 볼 수 있음 */
    private void list(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String sort = req.getParameter("sort");
        if (!"high".equals(sort) && !"low".equals(sort)) sort = "latest";
        boolean photoOnly = "1".equals(req.getParameter("photo"));
        int page = Math.max(1, toInt(req.getParameter("page")));

        try {
            int total = reviewDAO.countPublic(photoOnly);
            int totalPages = Math.max(1, (total + PAGE_SIZE - 1) / PAGE_SIZE);
            if (page > totalPages) page = totalPages;

            req.setAttribute("reviews", reviewDAO.findPublic(sort, photoOnly, (page - 1) * PAGE_SIZE, PAGE_SIZE));
            req.setAttribute("sort", sort);
            req.setAttribute("photoOnly", photoOnly);
            req.setAttribute("page", page);
            req.setAttribute("totalPages", totalPages);
            req.setAttribute("filteredCount", total);
            req.setAttribute("ratingCounts", reviewDAO.countByRating());
            req.setAttribute("avgRating", reviewDAO.findAverageRating());
            req.getRequestDispatcher("/review/list.jsp").forward(req, resp);
        } catch (SQLException e) {
            throw new ServletException("후기 목록을 불러오지 못했어요.", e);
        }
    }

    /** 후기를 쓸 수 있는지 확인 — 문제가 있으면 마이페이지 안내 코드, 없으면 null */
    private String check(Member user, int orderId, int productId) throws SQLException {
        Order order = orderDAO.findById(orderId, user.getMemberId());
        if (order == null || findItem(order, productId) == null) return "noorder";
        if (!Order.PICKED_UP.equals(order.getStatus())) return "notyet";
        if (reviewDAO.exists(user.getMemberId(), orderId, productId)) return "reviewdone";
        return null;
    }

    private OrderItem findItem(Order order, int productId) {
        if (order == null || order.getItems() == null) return null;
        for (OrderItem it : order.getItems()) {
            if (it.getProductId() == productId) return it;
        }
        return null;
    }

    /** 사진 저장 → "/images/reviews/user/파일이름" (사진이 아니면 null) */
    private String savePhoto(Part photo, int orderId, int productId) throws IOException {
        String ext;
        try (InputStream in = photo.getInputStream()) {
            ext = imageType(in.readNBytes(12));
        }
        if (ext == null) return null;

        String realDir = getServletContext().getRealPath(UPLOAD_DIR);
        if (realDir == null) throw new IOException("사진 저장 폴더를 찾을 수 없어요.");
        File dir = new File(realDir);
        if (!dir.exists() && !dir.mkdirs()) throw new IOException("사진 저장 폴더를 만들 수 없어요.");

        String name = "review_" + orderId + "_" + productId + "_" + System.currentTimeMillis() + "." + ext;
        try (InputStream in = photo.getInputStream()) {
            Files.copy(in, new File(dir, name).toPath(), StandardCopyOption.REPLACE_EXISTING);
        }
        return UPLOAD_DIR + "/" + name;
    }

    /** 파일 앞부분으로 진짜 사진인지 확인 (확장자만 믿지 않음) */
    private static String imageType(byte[] b) {
        if (b.length >= 3 && (b[0] & 0xFF) == 0xFF && (b[1] & 0xFF) == 0xD8 && (b[2] & 0xFF) == 0xFF) return "jpg";
        if (b.length >= 8 && (b[0] & 0xFF) == 0x89 && b[1] == 'P' && b[2] == 'N' && b[3] == 'G') return "png";
        if (b.length >= 12 && b[0] == 'R' && b[1] == 'I' && b[2] == 'F' && b[3] == 'F'
                && b[8] == 'W' && b[9] == 'E' && b[10] == 'B' && b[11] == 'P') return "webp";
        return null;
    }

    private static int toInt(String s) {
        try { return Integer.parseInt(s.trim()); } catch (Exception e) { return 0; }
    }

    private Member loginUser(HttpServletRequest req) {
        HttpSession session = req.getSession(false);
        return session == null ? null : (Member) session.getAttribute("loginUser");
    }
}

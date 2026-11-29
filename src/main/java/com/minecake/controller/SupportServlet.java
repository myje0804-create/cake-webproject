package com.minecake.controller;

import java.io.IOException;
import java.net.URLEncoder;
import java.sql.SQLException;
import java.util.List;

import com.minecake.dao.SupportDAO;
import com.minecake.dto.Member;
import com.minecake.dto.Notice;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

/**
 * SupportServlet — 고객센터 (공지사항: 선우 · 1:1 문의: 예지)
 *
 * GET  /support  또는 ?action=list         공지사항 목록              → support/notice.jsp
 * GET  /support?action=inquiry            내 1:1 문의 + 문의 쓰기 폼  → support/inquiry.jsp  (로그인 필요)
 * POST /support  action=write             1:1 문의 저장 (로그인 회원)
 * POST /support  action=create|update|delete   공지 등록·수정·삭제 (관리자만)
 */
@WebServlet("/support")
public class SupportServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    public static final int MAX_TITLE = 100;
    public static final int MAX_CONTENT = 2000;

    private final SupportDAO supportDAO = new SupportDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");
        String action = req.getParameter("action");

        // ---------- 1:1 문의 (예지) ----------
        if ("inquiry".equals(action)) {
            Member user = loginUser(req);
            if (user == null) {
                redirectToLogin(req, resp);
                return;
            }
            try {
                req.setAttribute("inquiries", supportDAO.findInquiriesByMember(user.getMemberId()));
                req.setAttribute("msg", req.getParameter("msg"));
                req.getRequestDispatcher("/support/inquiry.jsp").forward(req, resp);
            } catch (SQLException e) {
                throw new ServletException("문의 내역을 불러오지 못했어요.", e);
            }
            return;
        }

        // ---------- 공지사항 목록 (선우) ----------
        List<Notice> noticeList = null;
        try {
            noticeList = supportDAO.findAll();
        } catch (SQLException e) {
            e.printStackTrace();
        }
        req.setAttribute("noticeList", noticeList);
        req.getRequestDispatcher("/support/notice.jsp").forward(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");
        String action = req.getParameter("action");

        // ---------- 1:1 문의 쓰기 (로그인한 회원 누구나) ----------
        if ("write".equals(action)) {
            writeInquiry(req, resp);
            return;
        }

        // ---------- 공지 등록·수정·삭제 (관리자만) ----------
        if (!isAdmin(req)) {
            resp.sendError(HttpServletResponse.SC_FORBIDDEN, "관리자만 공지사항을 관리할 수 있습니다.");
            return;
        }
        try {
            if ("create".equals(action)) {
                String title = req.getParameter("title");
                String content = req.getParameter("content");
                if (title != null && !title.trim().isEmpty() && content != null && !content.trim().isEmpty()) {
                    supportDAO.insertNotice(title.trim(), content.trim());
                }
            } else if ("update".equals(action)) {
                int noticeId = Integer.parseInt(req.getParameter("noticeId"));
                String title = req.getParameter("title");
                String content = req.getParameter("content");
                if (title != null && !title.trim().isEmpty() && content != null && !content.trim().isEmpty()) {
                    supportDAO.updateNotice(noticeId, title.trim(), content.trim());
                }
            } else if ("delete".equals(action)) {
                int noticeId = Integer.parseInt(req.getParameter("noticeId"));
                supportDAO.deleteNotice(noticeId);
            }
        } catch (NumberFormatException | SQLException e) {
            e.printStackTrace();
        }
        resp.sendRedirect(req.getContextPath() + "/support?action=list");
    }

    // ---------------- 1:1 문의 저장 ----------------
    private void writeInquiry(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        Member user = loginUser(req);
        if (user == null) {
            redirectToLogin(req, resp);
            return;
        }
        String title = trim(req.getParameter("title"));
        String content = trim(req.getParameter("content"));
        String back = req.getContextPath() + "/support?action=inquiry";
        if (title.isEmpty() || content.isEmpty()) {
            resp.sendRedirect(back + "&msg=empty");
            return;
        }
        if (title.length() > MAX_TITLE) title = title.substring(0, MAX_TITLE);
        if (content.length() > MAX_CONTENT) content = content.substring(0, MAX_CONTENT);
        try {
            supportDAO.insertInquiry(user.getMemberId(), title, content);
            resp.sendRedirect(back + "&msg=written");   // 새로고침해도 두 번 안 써지게
        } catch (SQLException e) {
            throw new ServletException("문의를 저장하지 못했어요.", e);
        }
    }

    // ---------------- 도우미 ----------------
    private Member loginUser(HttpServletRequest req) {
        HttpSession session = req.getSession(false);
        return session == null ? null : (Member) session.getAttribute("loginUser");
    }

    private boolean isAdmin(HttpServletRequest req) {
        Member member = loginUser(req);
        return member != null && "ADMIN".equalsIgnoreCase(member.getRole());
    }

    private void redirectToLogin(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        String ctx = req.getContextPath();
        resp.sendRedirect(ctx + "/member/login.jsp?need=1&returnUrl="
                + URLEncoder.encode(ctx + "/support?action=inquiry", "UTF-8"));
    }

    private String trim(String s) {
        return s == null ? "" : s.trim();
    }
}

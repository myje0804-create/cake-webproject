package com.minecake.controller;

import java.io.IOException;
import java.net.URLEncoder;
import java.sql.SQLException;

import com.minecake.dao.SupportDAO;
import com.minecake.dto.Member;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

/**
 * SupportServlet — 고객센터 1:1 문의 (예지)
 *
 * GET  /support                    내 문의 목록 + 문의 쓰기 폼  → support/inquiry.jsp
 * POST /support  action=write      문의 저장 → 다시 목록으로 (redirect)
 *
 * 로그인한 회원만 쓸 수 있음. 제목 최대 100자, 내용 최대 2000자
 * (공지·FAQ는 action=notice / action=faq 로 나중에 추가하면 됨)
 */
@WebServlet("/support")
public class SupportServlet extends HttpServlet {

    public static final int MAX_TITLE = 100;
    public static final int MAX_CONTENT = 2000;

    private final SupportDAO supportDAO = new SupportDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");
        Member user = loginUser(req);
        if (user == null) {
            redirectToLogin(req, resp);
            return;
        }
        try {
            req.setAttribute("inquiries", supportDAO.findByMember(user.getMemberId()));
            req.setAttribute("msg", req.getParameter("msg"));
            req.getRequestDispatcher("/support/inquiry.jsp").forward(req, resp);
        } catch (SQLException e) {
            throw new ServletException("문의 내역을 불러오지 못했어요.", e);
        }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");
        Member user = loginUser(req);
        if (user == null) {
            redirectToLogin(req, resp);
            return;
        }
        if (!"write".equals(req.getParameter("action"))) {
            resp.sendError(HttpServletResponse.SC_BAD_REQUEST, "알 수 없는 요청이에요.");
            return;
        }

        String title = trim(req.getParameter("title"));
        String content = trim(req.getParameter("content"));
        String ctx = req.getContextPath();
        if (title.isEmpty() || content.isEmpty()) {
            resp.sendRedirect(ctx + "/support?msg=empty");
            return;
        }
        if (title.length() > MAX_TITLE) title = title.substring(0, MAX_TITLE);
        if (content.length() > MAX_CONTENT) content = content.substring(0, MAX_CONTENT);

        try {
            supportDAO.insertInquiry(user.getMemberId(), title, content);
            resp.sendRedirect(ctx + "/support?msg=written");   // 새로고침해도 두 번 안 써지게
        } catch (SQLException e) {
            throw new ServletException("문의를 저장하지 못했어요.", e);
        }
    }

    private Member loginUser(HttpServletRequest req) {
        HttpSession session = req.getSession(false);
        return session == null ? null : (Member) session.getAttribute("loginUser");
    }

    private void redirectToLogin(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        String ctx = req.getContextPath();
        resp.sendRedirect(ctx + "/member/login.jsp?need=1&returnUrl=" + URLEncoder.encode(ctx + "/support", "UTF-8"));
    }

    private String trim(String s) {
        return s == null ? "" : s.trim();
    }
}

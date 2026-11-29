package com.minecake.controller;

import java.io.IOException;
import java.sql.SQLException;
import java.util.List;

import com.minecake.dao.SupportDAO;
import com.minecake.dto.Notice;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import jakarta.servlet.http.HttpSession;

/**
 * SupportServlet — 역할 C
 * 할 일: 공지·FAQ·1:1 문의
 * 주소 예시: /support?action=list
 */
@WebServlet("/support")
public class SupportServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");
        // TODO: action 값에 따라 DAO 호출 → req.setAttribute(...) → JSP로 forward
        String action = req.getParameter("action"); // [추가] action 파라미터 읽기
        if (action == null || action.isEmpty() || "list".equals(action)) { // [추가] 목록 조회 분기
        List<Notice> noticeList = null;

        try {
            SupportDAO dao = new SupportDAO();
            noticeList = dao.findAll();
        } catch (SQLException e) {
            e.printStackTrace();
        }
        System.out.println("noticeList count = " + (noticeList == null ? "null" : noticeList.size()));
        req.setAttribute("noticeList", noticeList);
        req.getRequestDispatcher("/support/notice.jsp").forward(req, resp);
    }
}
    

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");
        if (!isAdmin(req)) {
            resp.sendError(HttpServletResponse.SC_FORBIDDEN, "관리자만 공지사항을 관리할 수 있습니다.");
            return;
        }
        String action = req.getParameter("action");
        SupportDAO dao = new SupportDAO();

        try {
            if ("create".equals(action)) {
                String title = req.getParameter("title");
                String content = req.getParameter("content");
                if (title != null && !title.trim().isEmpty() && content != null && !content.trim().isEmpty()) {
                    dao.insertNotice(title.trim(), content.trim());
                }
            } else if ("update".equals(action)) {
                int noticeId = Integer.parseInt(req.getParameter("noticeId"));
                String title = req.getParameter("title");
                String content = req.getParameter("content");
                if (title != null && !title.trim().isEmpty() && content != null && !content.trim().isEmpty()) {
                    dao.updateNotice(noticeId, title.trim(), content.trim());
                }
            } else if ("delete".equals(action)) {
                int noticeId = Integer.parseInt(req.getParameter("noticeId"));
                dao.deleteNotice(noticeId);
            }
        } catch (NumberFormatException | SQLException e) {
            e.printStackTrace();
        }

        resp.sendRedirect(req.getContextPath() + "/support?action=list");
        // [추가] 등록 / 수정 / 삭제 처리 및 리다이렉트 끝
    }

    private boolean isAdmin(HttpServletRequest req) {
    HttpSession session = req.getSession(false);
    if (session == null) {
        return false;
    }

    Object loginUser = session.getAttribute("loginUser");
    if (loginUser instanceof com.minecake.dto.Member) {
        com.minecake.dto.Member member = (com.minecake.dto.Member) loginUser;
        return "ADMIN".equalsIgnoreCase(member.getRole());
    }

    return false;
}
    // [추가] 세션의 관리자 권한 확인 메서드 끝
    
}

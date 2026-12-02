package com.minecake.controller.admin;

import com.minecake.dao.MemberDAO;
import com.minecake.dao.OrderDAO;
import com.minecake.dto.Member;
import com.minecake.dto.Order;
import com.minecake.util.PasswordUtil;

import java.io.IOException;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import jakarta.servlet.http.HttpSession;
import java.sql.SQLException;
import java.util.Collections;
import java.util.List;

/**
 * AdminMemberServlet — 역할 C
 * 할 일: 회원 목록, 회원별 주문 이력
 * 주소 예시: /admin/member?action=list
 */
@WebServlet("/admin/member")
public class AdminMemberServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;
    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        if (!isAdmin(req)) {
            resp.sendError(HttpServletResponse.SC_FORBIDDEN, "관리자만 접근할 수 있습니다.");
            return;
        }

       try {
            MemberDAO memberDAO = new MemberDAO();
            List<Member> memberList = memberDAO.findAll();

            int selectedMemberId = parseIntOrDefault(req.getParameter("memberId"), -1);
            if (selectedMemberId <= 0 && memberList != null && !memberList.isEmpty()) {
                selectedMemberId = memberList.get(0).getMemberId();
            }

            List<Order> memberOrderList = Collections.emptyList();
            Member selectedMember = null;

            if (selectedMemberId > 0) {
                selectedMember = memberDAO.findById(selectedMemberId);
                OrderDAO orderDAO = new OrderDAO();
                memberOrderList = orderDAO.findByMemberId(selectedMemberId);
            }

            req.setCharacterEncoding("UTF-8");
            req.setAttribute("memberList", memberList);
            req.setAttribute("selectedMember", selectedMember);
            req.setAttribute("selectedMemberId", selectedMemberId);
            req.setAttribute("memberOrderList", memberOrderList);
            req.setAttribute("msg", req.getParameter("msg"));

            req.getRequestDispatcher("/admin/memberList.jsp").forward(req, resp);
        } catch (SQLException e) {
            throw new ServletException("회원 목록 또는 주문 내역 조회 중 오류가 발생했습니다.", e);
        }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");
        if (!isAdmin(req)) {
            resp.sendError(HttpServletResponse.SC_FORBIDDEN, "관리자만 회원 정보를 수정할 수 있습니다.");
            return;
        }

        String action = req.getParameter("action");
        if (!"update".equals(action)) {
            resp.sendRedirect(req.getContextPath() + "/admin/member");
            return;
        }

        int memberId = parseIntOrDefault(req.getParameter("memberId"), -1);
        String name = trim(req.getParameter("name"));
        String phone = trim(req.getParameter("phone"));
        String email = trim(req.getParameter("email"));
        String role = trim(req.getParameter("role"));
        String rawPassword = req.getParameter("password");

        if (memberId <= 0 || name.isEmpty() || role.isEmpty()) {
            resp.sendRedirect(req.getContextPath() + "/admin/member?memberId=" + memberId + "&msg=invalid");
            return;
        }

        try {
            MemberDAO memberDAO = new MemberDAO();
            Member existing = memberDAO.findById(memberId);
            if (existing == null) {
                resp.sendRedirect(req.getContextPath() + "/admin/member?msg=notfound");
                return;
            }

            // 새 비밀번호 입력 시에만 SHA-256 적용, 비워두면 기존 해시값 유지
            String passwordToSave = existing.getPassword();
            if (rawPassword != null && !rawPassword.trim().isEmpty()) {
                passwordToSave = PasswordUtil.hash(rawPassword.trim());
            }

            Member updated = new Member();
            updated.setMemberId(memberId);
            updated.setPassword(passwordToSave);
            updated.setName(name);
            updated.setPhone(phone);
            updated.setEmail(email);
            updated.setRole(role.toUpperCase());

            memberDAO.updateByAdmin(updated);

           resp.sendRedirect(req.getContextPath() + "/admin/memberList.jsp?memberId=" + memberId + "&msg=updated");
        } catch (SQLException e) {
            throw new ServletException("회원 정보 수정 중 오류가 발생했습니다.", e);
        }
    }

    private boolean isAdmin(HttpServletRequest req) {
        HttpSession session = req.getSession(false);
        if (session == null) {
            return false;
        }
        Object loginUser = session.getAttribute("loginUser");
        if (loginUser instanceof Member) {
            Member member = (Member) loginUser;
            return "ADMIN".equalsIgnoreCase(member.getRole());
        }
        return false;
    }

    private int parseIntOrDefault(String value, int defaultVal) {
        if (value == null) return defaultVal;
        try {
            return Integer.parseInt(value.trim());
        } catch (NumberFormatException e) {
            return defaultVal;
        }
    }

    private String trim(String s) {
        return s == null ? "" : s.trim();
    }
}


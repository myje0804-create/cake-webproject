package com.minecake.controller.admin;

import com.minecake.dao.MemberDAO;
import com.minecake.dao.OrderDAO;
import com.minecake.dto.Member;
import com.minecake.dto.Order;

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
 * 할 일: 회원 목록, 회원 상세 정보, 회원별 주문 이력 (조회만 — 관리자는 회원 정보를 수정하지 않음)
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

            req.getRequestDispatcher("/admin/memberList.jsp").forward(req, resp);
        } catch (SQLException e) {
            throw new ServletException("회원 목록 또는 주문 내역 조회 중 오류가 발생했습니다.", e);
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
}


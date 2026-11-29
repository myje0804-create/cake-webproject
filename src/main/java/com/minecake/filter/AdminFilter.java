package com.minecake.filter;

import java.io.IOException;
import java.net.URLEncoder;

import com.minecake.dto.Member;

import jakarta.servlet.Filter;
import jakarta.servlet.FilterChain;
import jakarta.servlet.ServletException;
import jakarta.servlet.ServletRequest;
import jakarta.servlet.ServletResponse;
import jakarta.servlet.annotation.WebFilter;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

/**
 * AdminFilter — /admin/ 으로 시작하는 모든 주소 앞에서 "관리자인지" 먼저 확인 (예지)
 *
 * 비유: 관리자실 문 앞의 경비원.
 *  - 로그인 안 했으면 → 로그인 화면으로 (로그인 후 원래 가려던 곳으로 돌아옴)
 *  - 로그인했지만 일반 회원이면 → 403 (들어갈 수 없음)
 *  - 관리자(role = ADMIN)면 → 통과
 * 관리자 화면(JSP·Servlet)마다 따로 검사 코드를 넣지 않아도 전부 보호됨
 */
@WebFilter("/admin/*")
public class AdminFilter implements Filter {

    @Override
    public void doFilter(ServletRequest request, ServletResponse response, FilterChain chain)
            throws IOException, ServletException {
        HttpServletRequest req = (HttpServletRequest) request;
        HttpServletResponse resp = (HttpServletResponse) response;

        HttpSession session = req.getSession(false);
        Member user = session == null ? null : (Member) session.getAttribute("loginUser");

        if (user == null) {
            String ctx = req.getContextPath();
            String back = "GET".equalsIgnoreCase(req.getMethod()) ? req.getRequestURI() : ctx + "/admin/dashboard.jsp";
            if ("GET".equalsIgnoreCase(req.getMethod()) && req.getQueryString() != null) back += "?" + req.getQueryString();
            resp.sendRedirect(ctx + "/member/login.jsp?need=1&returnUrl=" + URLEncoder.encode(back, "UTF-8"));
            return;
        }
        if (!"ADMIN".equals(user.getRole())) {
            resp.sendError(HttpServletResponse.SC_FORBIDDEN, "관리자만 들어갈 수 있어요.");
            return;
        }
        chain.doFilter(request, response);
    }
}

<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="com.minecake.util.HtmlUtil" %>
<%--
  member/login.jsp — 로그인 (⑤ 회원)
  담당: 역할 B · 처리: MemberServlet (POST /member, action=login)
--%>
<%
    String ctx = request.getContextPath();
    String error = (String) request.getAttribute("error");        // 로그인 실패 메시지
    boolean joined = "1".equals(request.getParameter("joined"));  // 회원가입 직후
    boolean need = "1".equals(request.getParameter("need"));      // 로그인이 필요한 화면에서 넘어옴
    String returnUrl = request.getParameter("returnUrl");          // 로그인 후 돌아갈 곳
    String loginId = request.getParameter("loginId");              // 실패 시 아이디 다시 채우기
    String social = request.getParameter("social");                // 구글 로그인 결과 (config / cancel / fail)
%>
<!DOCTYPE html>
<html lang="ko">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>로그인 | Mine Cake</title>
  <link rel="stylesheet" href="<%= ctx %>/css/common.css">
  <link rel="stylesheet" href="<%= ctx %>/css/header.css">
  <link rel="stylesheet" href="<%= ctx %>/css/footer.css">
  <link rel="stylesheet" href="<%= ctx %>/css/member.css?v=2">
</head>
<body>
  <jsp:include page="/common/header.jsp" />

  <main class="container member-page">
    <section class="member-card">
      <h1 class="member-title">로그인</h1>
      <p class="member-sub">로그인하고 나만의 케이크를 주문해 보세요</p>

      <% if (joined) { %>
        <p class="alert alert-ok">회원가입이 완료됐어요. 로그인해 주세요.</p>
      <% } else if (need) { %>
        <p class="alert alert-info">로그인이 필요한 메뉴예요.</p>
      <% } %>
      <% if ("config".equals(social)) { %>
        <p class="alert alert-error">구글 로그인이 아직 설정되지 않았어요. (GOOGLE_CLIENT_ID, GOOGLE_CLIENT_SECRET 환경변수 필요)</p>
      <% } else if ("cancel".equals(social)) { %>
        <p class="alert alert-info">구글 로그인을 취소했어요.</p>
      <% } else if ("fail".equals(social)) { %>
        <p class="alert alert-error">구글 로그인에 실패했어요. 잠시 뒤 다시 시도해 주세요.</p>
      <% } %>
      <% if (error != null) { %>
        <p class="alert alert-error"><%= HtmlUtil.escape(error) %></p>
      <% } %>

      <form method="post" action="<%= ctx %>/member" class="member-form">
        <input type="hidden" name="action" value="login">
        <input type="hidden" name="returnUrl" value="<%= HtmlUtil.escape(returnUrl) %>">

        <label for="loginId">아이디</label>
        <input type="text" id="loginId" name="loginId" value="<%= HtmlUtil.escape(loginId) %>"
               required autocomplete="username" autofocus>

        <label for="password">비밀번호</label>
        <input type="password" id="password" name="password" required autocomplete="current-password">

        <button type="submit" class="btn btn-orange btn-block">로그인</button>
      </form>

      <div class="social-divider"><span>또는</span></div>
      <a class="btn-google" href="<%= ctx %>/auth/google<%= returnUrl == null || returnUrl.isEmpty() ? "" : "?returnUrl=" + java.net.URLEncoder.encode(returnUrl, "UTF-8") %>">
        <svg width="20" height="20" viewBox="0 0 48 48" aria-hidden="true"><path fill="#EA4335" d="M24 9.5c3.5 0 6.6 1.2 9.1 3.6l6.8-6.8C35.8 2.4 30.3 0 24 0 14.6 0 6.6 5.4 2.6 13.2l7.9 6.2C12.4 13.7 17.7 9.5 24 9.5z"/><path fill="#4285F4" d="M46.1 24.5c0-1.6-.1-3.1-.4-4.5H24v9h12.4c-.5 2.9-2.2 5.3-4.6 6.9l7.4 5.8c4.3-4 6.9-9.9 6.9-17.2z"/><path fill="#FBBC05" d="M10.5 28.6c-.5-1.4-.8-2.9-.8-4.6s.3-3.2.8-4.6l-7.9-6.2C.9 16.6 0 20.2 0 24s.9 7.4 2.6 10.8l7.9-6.2z"/><path fill="#34A853" d="M24 48c6.5 0 11.9-2.1 15.9-5.8l-7.4-5.8c-2.1 1.4-4.8 2.3-8.5 2.3-6.3 0-11.6-4.2-13.5-10l-7.9 6.2C6.6 42.6 14.6 48 24 48z"/></svg>
        <span>Google로 계속하기</span>
      </a>
      <p class="social-hint">처음이면 구글 계정으로 바로 회원가입돼요</p>

      <p class="member-switch">아직 회원이 아니신가요? <a href="<%= ctx %>/member/join.jsp">회원가입</a></p>
    </section>
  </main>

  <jsp:include page="/common/footer.jsp" />
</body>
</html>

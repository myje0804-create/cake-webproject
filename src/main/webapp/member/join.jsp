<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="com.minecake.util.HtmlUtil" %>
<%--
  member/join.jsp — 회원가입 (⑤ 회원)
  담당: 역할 B · 처리: MemberServlet (POST /member, action=join)
--%>
<%
    String ctx = request.getContextPath();
    String error = (String) request.getAttribute("error");   // 가입 실패 메시지
%>
<!DOCTYPE html>
<html lang="ko">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>회원가입 | Mine Cake</title>
  <link rel="stylesheet" href="<%= ctx %>/css/common.css">
  <link rel="stylesheet" href="<%= ctx %>/css/header.css">
  <link rel="stylesheet" href="<%= ctx %>/css/footer.css">
  <link rel="stylesheet" href="<%= ctx %>/css/member.css?v=2">
</head>
<body>
  <jsp:include page="/common/header.jsp" />

  <main class="container member-page">
    <section class="member-card">
      <h1 class="member-title">회원가입</h1>
      <p class="member-sub">픽업 안내를 위해 이름과 연락처를 정확히 적어 주세요</p>

      <% if (error != null) { %>
        <p class="alert alert-error"><%= HtmlUtil.escape(error) %></p>
      <% } %>

      <form method="post" action="<%= ctx %>/member" class="member-form" id="joinForm">
        <input type="hidden" name="action" value="join">

        <label for="loginId">아이디 <span class="req">*</span></label>
        <input type="text" id="loginId" name="loginId" value="<%= HtmlUtil.escape(request.getParameter("loginId")) %>"
               required pattern="[a-zA-Z0-9]{4,20}" autocomplete="username"
               title="영문과 숫자 4~20자">
        <p class="hint">영문과 숫자 4~20자</p>

        <label for="password">비밀번호 <span class="req">*</span></label>
        <input type="password" id="password" name="password" required minlength="6" autocomplete="new-password">
        <p class="hint">6자 이상</p>

        <label for="passwordConfirm">비밀번호 확인 <span class="req">*</span></label>
        <input type="password" id="passwordConfirm" name="passwordConfirm" required minlength="6" autocomplete="new-password">
        <p class="hint" id="pwMatch"></p>

        <label for="name">이름 <span class="req">*</span></label>
        <input type="text" id="name" name="name" value="<%= HtmlUtil.escape(request.getParameter("name")) %>"
               required maxlength="30" autocomplete="name">

        <label for="phone">전화번호</label>
        <input type="tel" id="phone" name="phone" value="<%= HtmlUtil.escape(request.getParameter("phone")) %>"
               placeholder="010-1234-5678" pattern="[0-9\-]{9,13}" autocomplete="tel">

        <label for="email">이메일</label>
        <input type="email" id="email" name="email" value="<%= HtmlUtil.escape(request.getParameter("email")) %>"
               maxlength="100" autocomplete="email">

        <button type="submit" class="btn btn-orange btn-block">가입하기</button>
      </form>

      <div class="social-divider"><span>또는</span></div>
      <a class="btn-google" href="<%= ctx %>/auth/google">
        <svg width="20" height="20" viewBox="0 0 48 48" aria-hidden="true"><path fill="#EA4335" d="M24 9.5c3.5 0 6.6 1.2 9.1 3.6l6.8-6.8C35.8 2.4 30.3 0 24 0 14.6 0 6.6 5.4 2.6 13.2l7.9 6.2C12.4 13.7 17.7 9.5 24 9.5z"/><path fill="#4285F4" d="M46.1 24.5c0-1.6-.1-3.1-.4-4.5H24v9h12.4c-.5 2.9-2.2 5.3-4.6 6.9l7.4 5.8c4.3-4 6.9-9.9 6.9-17.2z"/><path fill="#FBBC05" d="M10.5 28.6c-.5-1.4-.8-2.9-.8-4.6s.3-3.2.8-4.6l-7.9-6.2C.9 16.6 0 20.2 0 24s.9 7.4 2.6 10.8l7.9-6.2z"/><path fill="#34A853" d="M24 48c6.5 0 11.9-2.1 15.9-5.8l-7.4-5.8c-2.1 1.4-4.8 2.3-8.5 2.3-6.3 0-11.6-4.2-13.5-10l-7.9 6.2C6.6 42.6 14.6 48 24 48z"/></svg>
        <span>Google로 계속하기</span>
      </a>
      <p class="social-hint">처음이면 구글 계정으로 바로 회원가입돼요</p>

      <p class="member-switch">이미 회원이신가요? <a href="<%= ctx %>/member/login.jsp">로그인</a></p>
    </section>
  </main>

  <jsp:include page="/common/footer.jsp" />

  <script>
    // 비밀번호 확인이 맞는지 입력하는 동안 바로 알려주기
    (function () {
      const pw = document.getElementById('password');
      const pw2 = document.getElementById('passwordConfirm');
      const msg = document.getElementById('pwMatch');
      function check() {
        if (!pw2.value) { msg.textContent = ''; return; }
        const ok = pw.value === pw2.value;
        msg.textContent = ok ? '비밀번호가 일치해요.' : '비밀번호가 일치하지 않아요.';
        msg.className = 'hint ' + (ok ? 'ok' : 'bad');
      }
      pw.addEventListener('input', check);
      pw2.addEventListener('input', check);
    })();
  </script>
</body>
</html>

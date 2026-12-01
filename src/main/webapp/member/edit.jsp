<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.io.*,java.sql.*,com.minecake.util.*,com.minecake.dao.*,com.minecake.dto.*,java.util.*" %>
<%--
  member/edit.jsp — 회원 정보 수정
  할 일: ⑤ 회원 정보 수정
  담당: 역할 B (README.md 역할 분담 참고)
--%>
<% String ctx = request.getContextPath(); %>
<%
    Member loginUser = (Member) session.getAttribute("loginUser");
    if (loginUser == null) {
        response.sendRedirect(request.getContextPath() + "/member/login.jsp");
        return;
    }

    Member member = (Member) request.getAttribute("member");
    if (member == null) {
        member = loginUser;
    }

    String error = (String) request.getAttribute("error");
    String updated = request.getParameter("updated");
%>
<!DOCTYPE html>
<html lang="ko">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>회원 정보 수정 | Mine Cake</title>
  <link rel="stylesheet" href="<%= ctx %>/css/common.css">
  <link rel="stylesheet" href="<%= ctx %>/css/header.css">
  <link rel="stylesheet" href="<%= ctx %>/css/footer.css">
  <link rel="stylesheet" href="<%= ctx %>/css/member.css">
</head>
<body>
  <jsp:include page="/common/header.jsp" />

  <main class="container" style="padding-block: 56px;">
    <h1 class="section-title">회원 정보 수정</h1>
    <% if ("1".equals(updated)) { %>
        <p style="color: green;">회원 정보가 수정되었어요.</p>
    <% } %>
    <% if (error != null) { %>
        <p style="color: red;"><%= error %></p>
    <% } %>

    <form class = "edit-form" action="<%= request.getContextPath() %>/member" method="post">
        <input type="hidden" name="action" value="edit">

        <div class="edit-field">
            <label>아이디</label>
            <input type="text" value="<%= member.getLoginId() != null ? member.getLoginId() : "" %>" readonly>
        </div>

        <div class="edit-field">
            <label for="name">이름</label>
            <input type="text" id="name" name="name" value="<%= member.getName() != null ? member.getName() : "" %>" required>
        </div>

        <div class="edit-field">
            <label for="phone">전화번호</label>
            <input type="text" id="phone" name="phone" value="<%= member.getPhone() != null ? member.getPhone() : "" %>" placeholder="010-1234-5678">
        </div>

        <div class="edit-field">
            <label for="email">이메일</label>
            <input type="email" id="email" name="email" value="<%= member.getEmail() != null ? member.getEmail() : "" %>">
        </div>

        <div class="edit-field">
            <label for="password">새 비밀번호 (변경할 때만 입력)</label>
            <input type="password" id="password" name="password" placeholder="6자 이상 (변경 안 하면 비워두세요)">
        </div>

        <div class="edit-field">
            <label for="passwordConfirm">새 비밀번호 확인</label>
            <input type="password" id="passwordConfirm" name="passwordConfirm" placeholder="새 비밀번호 재입력">
        </div>

        <button type="submit" class="edit-submit">저장하기</button>
    </form>
    
  </main>

  <jsp:include page="/common/footer.jsp" />
</body>
</html>

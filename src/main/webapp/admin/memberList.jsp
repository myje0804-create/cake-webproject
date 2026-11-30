<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.io.*,java.sql.*,com.minecake.util.*,com.minecake.dao.*,com.minecake.dto.*,java.util.*,java.time.format.*" %>
<%--
  admin/memberList.jsp — 회원 관리
  할 일: 전체 회원 목록, 회원별 주문 이력
  담당: 역할 C (README.md 역할 분담 참고)
--%>
<%
  String ctx = request.getContextPath();

  // 관리자 권한 확인
  boolean isAdmin = false;
  Object loginUserObj = session.getAttribute("loginUser");
  if (loginUserObj instanceof Member) {
    Member loginMember = (Member) loginUserObj;
    if ("ADMIN".equalsIgnoreCase(loginMember.getRole())) {
      isAdmin = true;
    }
  }
  if (!isAdmin) {
    response.sendError(HttpServletResponse.SC_FORBIDDEN, "관리자만 접근할 수 있습니다.");
    return;
  }

  @SuppressWarnings("unchecked")
  List<Member> memberList = (List<Member>) request.getAttribute("memberList");
  Member selectedMember = (Member) request.getAttribute("selectedMember");
  Integer selectedMemberIdObj = (Integer) request.getAttribute("selectedMemberId");
  int selectedMemberId = (selectedMemberIdObj != null) ? selectedMemberIdObj : -1;
  @SuppressWarnings("unchecked")
  List<Order> memberOrderList = (List<Order>) request.getAttribute("memberOrderList");

  // memberList.jsp로 직접 이동한 경우 DB에서 직접 조회
  if (memberList == null) {
    try {
      MemberDAO memberDAO = new MemberDAO();
      memberList = memberDAO.findAll();

      String paramId = request.getParameter("memberId");
      if (paramId != null && !paramId.trim().isEmpty()) {
        try {
          selectedMemberId = Integer.parseInt(paramId.trim());
        } catch (NumberFormatException ignored) {
          selectedMemberId = -1;
        }
      }
      if (selectedMemberId <= 0 && memberList != null && !memberList.isEmpty()) {
        selectedMemberId = memberList.get(0).getMemberId();
      }

      if (selectedMemberId > 0) {
        selectedMember = memberDAO.findById(selectedMemberId);
        OrderDAO orderDAO = new OrderDAO();
        memberOrderList = orderDAO.findByMemberId(selectedMemberId);
      }
    } catch (SQLException e) {
      e.printStackTrace();
    }
  }

  if (memberOrderList == null) {
    memberOrderList = Collections.emptyList();
  }

  String msg = request.getParameter("msg");
  DateTimeFormatter fmt = DateTimeFormatter.ofPattern("yyyy-MM-dd HH:mm");
%>
<!DOCTYPE html>
<html lang="ko">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>회원 관리 | Mine Cake</title>
  <link rel="stylesheet" href="<%= ctx %>/css/common.css">
  <link rel="stylesheet" href="<%= ctx %>/css/header.css">
  <link rel="stylesheet" href="<%= ctx %>/css/footer.css">
  <link rel="stylesheet" href="<%= ctx %>/css/admin.css">
<style>
    .admin-section { margin-top: 28px; }
    .admin-table { width: 100%; border-collapse: collapse; margin-top: 12px; }
    .admin-table th, .admin-table td { border: 1px solid #ddd; padding: 10px; text-align: left; }
    .admin-edit-box { margin-top: 28px; padding: 20px; border: 1px solid #ddd; border-radius: 8px; }
    .admin-edit-row { margin-bottom: 12px; display: flex; flex-direction: column; gap: 4px; }
    .admin-edit-row input, .admin-edit-row select { padding: 8px; max-width: 420px; }
  </style>
</head>
<body>
  <jsp:include page="/common/header.jsp" />

  <main class="container" style="padding-block: 56px;">
    <h1 class="section-title">회원 관리</h1>
   <% if ("updated".equals(msg)) { %>
      <p style="color: green; font-weight: 600;">회원 정보가 수정되었습니다.</p>
    <% } else if ("invalid".equals(msg)) { %>
      <p style="color: #c00; font-weight: 600;">입력값을 다시 확인해 주세요.</p>
    <% } %>

    <section class="admin-section">
      <h2>전체 회원 목록</h2>
      <table id="memberList" class="admin-table">
        <thead>
          <tr>
            <th scope="col">멤버 아이디</th>
            <th scope="col">로그인 아이디</th>
            <th scope="col">비밀번호</th>
            <th scope="col">이름</th>
            <th scope="col">전화번호</th>
            <th scope="col">이메일</th>
            <th scope="col">역할</th>
            <th scope="col">생성일</th>
            <th scope="col">주문 / 수정</th>
          </tr>
        </thead>
        <tbody>
          <% if (memberList != null && !memberList.isEmpty()) {
               for (Member m : memberList) {
                 String createdStr = (m.getCreatedAt() != null) ? m.getCreatedAt().format(fmt) : "";
          %>
            <tr>
              <td><%= m.getMemberId() %></td>
              <td><%= m.getLoginId() != null ? m.getLoginId() : "" %></td>
              <td>SHA-256 보호됨</td>
              <td><%= m.getName() != null ? m.getName() : "" %></td>
              <td><%= m.getPhone() != null ? m.getPhone() : "" %></td>
              <td><%= m.getEmail() != null ? m.getEmail() : "" %></td>
              <td><%= m.getRole() != null ? m.getRole() : "" %></td>
              <td><%= createdStr %></td>
              <td>
                <button onclick="location.href='<%= ctx %>/admin/memberList.jsp?memberId=<%= m.getMemberId() %>'"> 조회 및 수정</button>
              </td>
            </tr>
          <%   }
             } else { %>
            <tr>
              <td colspan="9">등록된 회원이 없습니다.</td>
            </tr>
          <% } %>
        </tbody>
      </table>
    </section>

    <% if (selectedMember != null) { %>
      <section class="admin-edit-box">
        <h2>회원 정보 수정 (회원번호: <%= selectedMember.getMemberId() %> / <%= selectedMember.getLoginId() %>)</h2>
        <form action="<%= ctx %>/admin/member" method="post">
          <input type="hidden" name="action" value="update">
          <input type="hidden" name="memberId" value="<%= selectedMember.getMemberId() %>">

          <div class="admin-edit-row">
            <label for="editName">이름</label>
            <input id="editName" type="text" name="name" value="<%= selectedMember.getName() != null ? selectedMember.getName() : "" %>" required>
          </div>

          <div class="admin-edit-row">
            <label for="editPassword">새 비밀번호 (변경할 때만 입력 — SHA-256 저장)</label>
            <input id="editPassword" type="password" name="password" placeholder="변경하지 않으려면 비워 두세요">
          </div>

          <div class="admin-edit-row">
            <label for="editPhone">전화번호</label>
            <input id="editPhone" type="text" name="phone" value="<%= selectedMember.getPhone() != null ? selectedMember.getPhone() : "" %>">
          </div>

          <div class="admin-edit-row">
            <label for="editEmail">이메일</label>
            <input id="editEmail" type="email" name="email" value="<%= selectedMember.getEmail() != null ? selectedMember.getEmail() : "" %>">
          </div>

          <div class="admin-edit-row">
            <label for="editRole">역할</label>
            <select id="editRole" name="role">
              <option value="USER" <%= "USER".equalsIgnoreCase(selectedMember.getRole()) ? "selected" : "" %>>USER</option>
              <option value="ADMIN" <%= "ADMIN".equalsIgnoreCase(selectedMember.getRole()) ? "selected" : "" %>>ADMIN</option>
            </select>
          </div>

          <button type="submit">회원 정보 저장</button>
        </form>
      </section>
    <% } %>

    <section class="admin-section">
      <h2>회원별 구매 목록 <%= selectedMemberId > 0 ? "(회원번호: " + selectedMemberId + ")" : "" %></h2>
      <table id="memberOrder" class="admin-table">
        <thead>
          <tr>
            <th scope="col">주문 아이디</th>
            <th scope="col">고객 아이디</th>
            <th scope="col">총 가격</th>
            <th scope="col">픽업 일</th>
            <th scope="col">픽업 시간</th>
            <th scope="col">상태</th>
            <th scope="col">주문일</th>
          </tr>
        </thead>
        <tbody>
          <% if (memberOrderList != null && !memberOrderList.isEmpty()) {
               for (Order order : memberOrderList) {
                 String orderedStr = (order.getOrderedAt() != null) ? order.getOrderedAt().format(fmt) : "";
          %>
            <tr>
              <td><%= order.getOrderId() %></td>
              <td><%= order.getMemberId() %></td>
              <td><%= order.getTotalPrice() %></td>
              <td><%= order.getPickupDate() != null ? order.getPickupDate() : "" %></td>
              <td><%= order.getPickupTime() != null ? order.getPickupTime() : "" %></td>
              <td><%= order.getStatus() != null ? order.getStatus() : "" %></td>
              <td><%= orderedStr %></td>
            </tr>
          <%   }
             } else { %>
            <tr>
              <td colspan="7">해당 회원의 주문 내역이 없습니다.</td>
            </tr>
          <% } %>
        </tbody>
      </table>
    </section>
  </main>

  <jsp:include page="/common/footer.jsp" />
</body>
</html>
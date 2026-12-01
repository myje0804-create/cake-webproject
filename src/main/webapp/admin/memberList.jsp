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
    /* ===== 회원 관리 화면 (이 페이지 전용, 색·글자는 common.css 변수) ===== */
    .ml-page { padding-block: 56px; max-width: calc(var(--max-width) + 100px); }
    .ml-wrap { max-width: 1300px; margin: 0 auto; display: flex; flex-direction: column; gap: 36px; }
    .ml-head { display: flex; flex-wrap: wrap; align-items: center; justify-content: space-between; gap: 12px; }
    .ml-head p { margin: 0; color: var(--ink-soft); font-size: var(--fs-md); }
    .ml-head strong { color: var(--ink); }
    .ml-back { font-size: var(--fs-md); color: var(--ink-soft); }
    .ml-back:hover { color: var(--ink); }
    .ml-msg { margin: 0; padding: 10px 16px; border-radius: 999px; text-align: center; font-weight: 700; background: var(--success-bg); color: var(--success); }
    .ml-msg.error { background: var(--danger-bg); color: var(--danger); }

    .ml-section { display: flex; flex-direction: column; gap: 14px; }
    .ml-section h2 { margin: 0; font-size: var(--fs-4xl); }
    .ml-section h2 small { margin-left: 8px; font-size: var(--fs-md); font-weight: 400; color: var(--ink-soft); }

    /* 표 */
    .ml-table-box { overflow-x: auto; border: 2px solid var(--ink); border-radius: var(--radius); background: var(--paper); }
    .ml-table { width: 100%; border-collapse: collapse; font-size: var(--fs-md); }
    .ml-table th, .ml-table td { padding: 17px 18px; text-align: left; border-bottom: 1px solid var(--line); white-space: nowrap; vertical-align: middle; }
    .ml-table th { background: var(--cream); font-size: var(--fs-base); font-weight: 700; color: var(--ink-soft); }
    .ml-table tbody tr:last-child td { border-bottom: none; }
    .ml-table tbody tr:hover td { background: var(--cream); }
    .ml-table tr.selected td { background: #FDF2F4; }
    .ml-table tr.selected td:first-child { box-shadow: inset 4px 0 0 var(--orange-dark); }
    .ml-table .num { font-variant-numeric: tabular-nums; color: var(--ink-soft); }
    .ml-table .strong { font-weight: 700; }
    .ml-table .muted { color: var(--ink-soft); font-size: var(--fs-base); }
    .ml-table .empty { padding: 40px 16px; text-align: center; color: var(--ink-soft); }
    .ml-table .price { font-weight: 700; font-variant-numeric: tabular-nums; }

    .ml-badge { display: inline-block; padding: 4px 14px; border-radius: 999px; font-size: var(--fs-sm); font-weight: 700; background: var(--line); color: var(--ink-soft); }
    .ml-badge.admin { background: var(--ink); color: var(--cream); }
    .ml-badge.status { background: var(--orange); color: var(--on-accent); }
    .ml-badge.status.done { background: var(--line); color: var(--ink-soft); }

    /* 버튼 (admin.css의 button 기본 모양 덮어쓰기) */
    .ml-page .ml-btn {
      margin: 0; padding: 9px 20px; border: 1.5px solid var(--ink); border-radius: 999px;
      background: var(--paper); color: var(--ink); font: inherit; font-size: var(--fs-base); font-weight: 700; cursor: pointer;
      transition: background .15s, color .15s;
    }
    .ml-page .ml-btn:hover, .ml-page .ml-btn.on { background: var(--ink); color: var(--cream); }
    .ml-page .ml-save {
      margin: 6px 0 0; padding: 14px 34px; border: 1.5px solid var(--orange); border-radius: 999px;
      background: var(--orange); color: var(--on-accent); font: inherit; font-size: var(--fs-md); font-weight: 700; cursor: pointer;
    }
    .ml-page .ml-save:hover { background: var(--orange-hover); border-color: var(--orange-hover); }

    /* 회원 정보 수정 */
    .ml-edit { padding: 38px 40px; border: 2px solid var(--ink); border-radius: var(--radius); background: var(--paper); }
    .ml-edit h2 { margin: 0 0 26px; font-size: var(--fs-4xl); }
    .ml-edit h2 small { margin-left: 8px; font-size: var(--fs-md); font-weight: 400; color: var(--ink-soft); }
    .ml-form { display: grid; grid-template-columns: repeat(2, minmax(0, 1fr)); gap: 22px 30px; }
    .ml-row { display: flex; flex-direction: column; gap: 7px; min-width: 0; }
    .ml-row label { font-size: var(--fs-base); font-weight: 700; color: var(--ink-soft); }
    .ml-row input, .ml-row select {
      width: 100%; padding: 14px 16px; border: 1.5px solid var(--line); border-radius: 10px;
      background: var(--cream); font: inherit; font-size: var(--fs-md); color: var(--ink);
    }
    .ml-row input:focus, .ml-row select:focus { outline: none; border-color: var(--orange-dark); background: var(--white); }
    .ml-form-actions { grid-column: 1 / -1; display: flex; justify-content: flex-end; }

    @media (max-width: 760px) {
      .ml-form { grid-template-columns: 1fr; }
      .ml-edit { padding: 22px 18px; }
    }
  </style>
</head>
<body>
  <jsp:include page="/common/header.jsp" />

  <main class="container ml-page">
    <h1 class="section-title">회원 관리</h1>
    <div class="ml-wrap">
    <div class="ml-head">
      <p>전체 회원 <strong><%= memberList == null ? 0 : memberList.size() %></strong>명 · 회원을 고르면 정보 수정과 주문 내역을 볼 수 있어요</p>
      <a href="<%= ctx %>/admin/dashboard.jsp" class="ml-back">← 관리자 홈</a>
    </div>
   <% if ("updated".equals(msg)) { %>
      <p class="ml-msg">회원 정보가 수정되었습니다.</p>
    <% } else if ("invalid".equals(msg)) { %>
      <p class="ml-msg error">입력값을 다시 확인해 주세요.</p>
    <% } %>

    <section class="ml-section">
      <h2>전체 회원 목록</h2>
      <div class="ml-table-box">
      <table id="memberList" class="ml-table">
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
            <tr class="<%= m.getMemberId() == selectedMemberId ? "selected" : "" %>">
              <td class="num"><%= m.getMemberId() %></td>
              <td class="strong"><%= m.getLoginId() != null ? m.getLoginId() : "" %></td>
              <td class="muted">SHA-256 보호됨</td>
              <td><%= m.getName() != null ? m.getName() : "" %></td>
              <td class="num"><%= m.getPhone() != null ? m.getPhone() : "-" %></td>
              <td><%= m.getEmail() != null && !m.getEmail().isEmpty() ? m.getEmail() : "<span class=\"muted\">-</span>" %></td>
              <td><span class="ml-badge <%= "ADMIN".equalsIgnoreCase(m.getRole()) ? "admin" : "" %>"><%= m.getRole() != null ? m.getRole() : "" %></span></td>
              <td class="num"><%= createdStr %></td>
              <td>
                <button type="button" class="ml-btn <%= m.getMemberId() == selectedMemberId ? "on" : "" %>" onclick="location.href='<%= ctx %>/admin/memberList.jsp?memberId=<%= m.getMemberId() %>#edit'">조회 및 수정</button>
              </td>
            </tr>
          <%   }
             } else { %>
            <tr>
              <td colspan="9" class="empty">등록된 회원이 없습니다.</td>
            </tr>
          <% } %>
        </tbody>
      </table>
      </div>
    </section>

    <% if (selectedMember != null) { %>
      <section class="ml-edit" id="edit">
        <h2>회원 정보 수정 <small>회원번호 <%= selectedMember.getMemberId() %> · @<%= selectedMember.getLoginId() %></small></h2>
        <form action="<%= ctx %>/admin/member" method="post" class="ml-form">
          <input type="hidden" name="action" value="update">
          <input type="hidden" name="memberId" value="<%= selectedMember.getMemberId() %>">

          <div class="ml-row">
            <label for="editName">이름</label>
            <input id="editName" type="text" name="name" value="<%= selectedMember.getName() != null ? selectedMember.getName() : "" %>" required>
          </div>

          <div class="ml-row">
            <label for="editPassword">새 비밀번호 (변경할 때만 입력 — SHA-256 저장)</label>
            <input id="editPassword" type="password" name="password" placeholder="변경하지 않으려면 비워 두세요">
          </div>

          <div class="ml-row">
            <label for="editPhone">전화번호</label>
            <input id="editPhone" type="text" name="phone" value="<%= selectedMember.getPhone() != null ? selectedMember.getPhone() : "" %>">
          </div>

          <div class="ml-row">
            <label for="editEmail">이메일</label>
            <input id="editEmail" type="email" name="email" value="<%= selectedMember.getEmail() != null ? selectedMember.getEmail() : "" %>">
          </div>

          <div class="ml-row">
            <label for="editRole">역할</label>
            <select id="editRole" name="role">
              <option value="USER" <%= "USER".equalsIgnoreCase(selectedMember.getRole()) ? "selected" : "" %>>USER</option>
              <option value="ADMIN" <%= "ADMIN".equalsIgnoreCase(selectedMember.getRole()) ? "selected" : "" %>>ADMIN</option>
            </select>
          </div>

          <div class="ml-form-actions"><button type="submit" class="ml-save">회원 정보 저장</button></div>
        </form>
      </section>
    <% } %>

    <section class="ml-section">
      <h2>회원별 구매 목록 <small><%= selectedMemberId > 0 ? "회원번호 " + selectedMemberId + " · " + memberOrderList.size() + "건" : "" %></small></h2>
      <div class="ml-table-box">
      <table id="memberOrder" class="ml-table">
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
              <td class="num">#<%= order.getOrderId() %></td>
              <td class="num"><%= order.getMemberId() %></td>
              <td class="price"><%= HtmlUtil.won(order.getTotalPrice()) %>원</td>
              <td class="num"><%= order.getPickupDate() != null ? order.getPickupDate() : "" %></td>
              <td class="num"><%= order.getPickupTime() != null ? order.getPickupTime() : "" %></td>
              <td><span class="ml-badge status <%= Order.PICKED_UP.equals(order.getStatus()) ? "done" : "" %>"><%= order.getStatus() != null ? order.getStatusLabel() : "" %></span></td>
              <td class="num"><%= orderedStr %></td>
            </tr>
          <%   }
             } else { %>
            <tr>
              <td colspan="7" class="empty">해당 회원의 주문 내역이 없습니다.</td>
            </tr>
          <% } %>
        </tbody>
      </table>
      </div>
    </section>
    </div>
  </main>

  <jsp:include page="/common/footer.jsp" />
</body>
</html>
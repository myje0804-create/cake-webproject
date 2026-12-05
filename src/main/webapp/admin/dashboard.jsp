<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.List, java.time.LocalDate, com.minecake.dao.OrderDAO, com.minecake.dao.SupportDAO, com.minecake.dto.Order, com.minecake.dto.Member, com.minecake.util.HtmlUtil" %>
<%--
  admin/dashboard.jsp — 관리자 홈 (관리자가 로그인하면 여기로 옴)
  담당: 예지 · 관리자인지는 AdminFilter가 먼저 확인함
  할 일: 오늘 주문 · 제작 중 · 오늘 픽업 · 답변 대기 문의 숫자 + 관리 화면 바로가기
--%>
<%
    String ctx = request.getContextPath();
    Member admin = (Member) session.getAttribute("loginUser");

    int todayOrders = 0, making = 0, todayPickup = 0, waiting = 0, received = 0;
    try {
        List<Order> orders = new OrderDAO().findAll();
        LocalDate today = LocalDate.now();
        for (Order o : orders) {
            if (o.getOrderedAt() != null && o.getOrderedAt().toLocalDate().equals(today)) todayOrders++;
            if (Order.RECEIVED.equals(o.getStatus())) received++;
            if (Order.MAKING.equals(o.getStatus())) making++;
            if (today.equals(o.getPickupDate()) && !Order.PICKED_UP.equals(o.getStatus())) todayPickup++;
        }
        waiting = new SupportDAO().countWaitingInquiries();
    } catch (Exception e) {
        e.printStackTrace();   // 숫자를 못 불러와도 메뉴는 보이게
    }
%>
<!DOCTYPE html>
<html lang="ko">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>관리자 홈 | Mine Cake</title>
  <link rel="stylesheet" href="<%= ctx %>/css/common.css">
  <link rel="stylesheet" href="<%= ctx %>/css/header.css">
  <link rel="stylesheet" href="<%= ctx %>/css/footer.css">
  <link rel="stylesheet" href="<%= ctx %>/css/support.css">
</head>
<body>
  <jsp:include page="/common/header.jsp" />

  <main class="container support-page">
    <h1 class="section-title">관리자 홈</h1>
    <p class="section-sub"><%= admin == null ? "" : HtmlUtil.escape(admin.getName()) + "님, " %>오늘도 맛있는 케이크 부탁드려요</p>

    <div class="admin-home">
      <!-- 오늘 현황 -->
      <section class="stat-row" aria-label="오늘 현황">
        <div class="stat"><p class="stat-label">오늘 들어온 주문</p><p class="stat-value"><%= todayOrders %></p></div>
        <div class="stat"><p class="stat-label">새 주문 (접수)</p><p class="stat-value accent"><%= received %></p></div>
        <div class="stat"><p class="stat-label">제작 중</p><p class="stat-value"><%= making %></p></div>
        <div class="stat"><p class="stat-label">오늘 픽업 예정</p><p class="stat-value"><%= todayPickup %></p></div>
      </section>

      <!-- 관리 메뉴 -->
      <section class="menu-grid" aria-label="관리 메뉴">
        <a class="menu-card" href="<%= ctx %>/admin/orderList.jsp">
          <% if (received > 0) { %><span class="menu-card-badge"><%= received %></span><% } %>
          <p class="menu-card-title">주문 관리</p>
          <p class="menu-card-desc">주문 확인 · 제작 상태 변경 (접수 → 제작 중 → 픽업 대기 → 픽업 완료)</p>
        </a>
        <a class="menu-card" href="<%= ctx %>/admin/product">
          <p class="menu-card-title">상품 관리</p>
          <p class="menu-card-desc">케이크·추가 상품 등록 · 수정 · 삭제</p>
        </a>
        <a class="menu-card" href="<%= ctx %>/admin/inquiry">
          <% if (waiting > 0) { %><span class="menu-card-badge"><%= waiting %></span><% } %>
          <p class="menu-card-title">문의 관리</p>
          <p class="menu-card-desc">고객 1:1 문의 확인 · 답변</p>
        </a>
        <a class="menu-card" href="<%= ctx %>/admin/review">
          <p class="menu-card-title">후기 관리</p>
          <p class="menu-card-desc">고객 후기 확인 · 숨김 · 삭제 · 별점별 보기</p>
        </a>
        <a class="menu-card" href="<%= ctx %>/admin/memberList.jsp">
          <p class="menu-card-title">회원 관리</p>
          <p class="menu-card-desc">전체 회원 목록 · 회원별 주문 이력</p>
        </a>
        <a class="menu-card" href="<%= ctx %>/support/notice.jsp">
          <p class="menu-card-title">공지사항 관리</p>
          <p class="menu-card-desc">공지 작성 · 수정 · 삭제 (고객센터 공지 화면에서 바로 관리)</p>
        </a>
      </section>
    </div>
  </main>

  <jsp:include page="/common/footer.jsp" />
</body>
</html>

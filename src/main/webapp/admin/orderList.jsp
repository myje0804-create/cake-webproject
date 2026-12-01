<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.io.*,java.sql.*,com.minecake.util.*,com.minecake.dao.*,com.minecake.dto.*,java.util.*" %>
<%--
  admin/orderList.jsp — 주문 관리
  할 일: 주문 상태 변경: 접수 → 제작 중 → 픽업 준비 완료 → 픽업 완료
  담당: 역할 C (README.md 역할 분담 참고)
--%>
<% String ctx = request.getContextPath(); %>
<!DOCTYPE html>
<html lang="ko">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>주문 관리 | Mine Cake</title>
  <link rel="stylesheet" href="<%= ctx %>/css/common.css">
  <link rel="stylesheet" href="<%= ctx %>/css/header.css">
  <link rel="stylesheet" href="<%= ctx %>/css/footer.css">
  <link rel="stylesheet" href="<%= ctx %>/css/admin.css">
  <link rel="stylesheet" href="<%= ctx %>/css/admin-table.css?v=2">
</head>
<body>
  <jsp:include page="/common/header.jsp" />

  <main class="container at-page">
    <h1 class="section-title">주문 관리</h1>
  <%
    request.setCharacterEncoding("UTF-8");
    OrderDAO dao = new OrderDAO();
       // [추가] 상태 변경 폼 제출(POST) 처리
  if ("POST".equalsIgnoreCase(request.getMethod())) {
    String orderIdParam = request.getParameter("orderId");
    String nextStatus = request.getParameter("status");

    if (orderIdParam != null && nextStatus != null) {
      try {
        int targetOrderId = Integer.parseInt(orderIdParam);
        dao.updateStatus(targetOrderId, nextStatus);
        response.sendRedirect(ctx + "/admin/orderList.jsp");
        return;
      } catch (NumberFormatException | SQLException e) {
        e.printStackTrace();
      }
    }
  }
       List<Order> list = null;
       List<OrderItem> orderItemList = new ArrayList<>();
       Connection conn = null;
       try {
       conn = DBUtil.getConnection();
       
       list = dao.findAll();
       if (list != null) {
          for (Order order : list) {
            if (order.getItems() != null) {
              orderItemList.addAll(order.getItems());
            }
          }
        }
      } catch (SQLException e) {
        e.printStackTrace();
      }
    %>
           
    <%
      java.time.format.DateTimeFormatter dtFmt = java.time.format.DateTimeFormatter.ofPattern("yyyy-MM-dd HH:mm");
      java.time.format.DateTimeFormatter tFmt = java.time.format.DateTimeFormatter.ofPattern("HH:mm");
      int orderCount = (list == null) ? 0 : list.size();
    %>
    <div class="at-wrap">
      <div class="at-head">
        <p>전체 주문 <strong><%= orderCount %></strong>건 · 상태를 고르고 [변경]을 누르면 고객 마이페이지에 바로 반영돼요</p>
        <a href="<%= ctx %>/admin/dashboard.jsp" class="at-back">← 관리자 홈</a>
      </div>

      <section class="at-section">
        <h2>주문 목록</h2>
        <div class="at-box">
           <table class="at-table">
                  <thead>
                    <tr>
                      <th scope="col">주문 번호</th>
                      <th scope="col">고객 번호</th>
                      <th scope="col">총 가격</th>
                      <th scope="col">픽업 날짜</th>
                      <th scope="col">픽업 시간</th>
                      <th scope="col">상태</th>
                      <th scope="col">주문일</th>
                    </tr>
                  </thead>
                  <tbody>
                   <%
                      if (list != null && !list.isEmpty()) {
                        for (Order order : list) {
                    %>
                    <tr>
                      <td class="strong nowrap">#<%= order.getOrderId() %></td>
                      <td class="num"><%= order.getMemberId() %></td>
                      <td class="price"><%= HtmlUtil.won(order.getTotalPrice()) %>원</td>
                      <td class="num"><%= order.getPickupDate() == null ? "-" : order.getPickupDate() %></td>
                      <td class="num"><%= order.getPickupTime() == null ? "-" : order.getPickupTime().format(tFmt) %></td>
                      <td>
                        <form action="<%= ctx %>/admin/orderList.jsp" method="post" class="at-status">
                          <input type="hidden" name="orderId" value="<%= order.getOrderId() %>">
                            <select name="status" aria-label="주문 #<%= order.getOrderId() %> 상태">
                              <% for (String st : Order.STATUS_FLOW) { %>
                              <option value="<%= st %>" <%= st.equals(order.getStatus()) ? "selected" : "" %>><%= Order.statusLabel(st) %></option>
                               <% } %>
                            </select>
                            <button type="submit" class="at-btn">변경</button>
                        </form>
                      </td>
                      <td class="num"><%= order.getOrderedAt() == null ? "" : order.getOrderedAt().format(dtFmt) %></td>
                    </tr>
               <%
                     }
                   } else {
               %>
                    <tr><td colspan="7" class="empty">아직 들어온 주문이 없어요.</td></tr>
               <% } %>
                  </tbody>
            </table>
        </div>
      </section>

      <section class="at-section">
        <h2>주문 상품 상세 <small><%= orderItemList.size() %>개</small></h2>
        <div class="at-box">
            <table class="at-table">
                  <thead>
                    <tr>
                      <th scope="col">주문 상품</th>
                      <th scope="col">주문 번호</th>
                      <th scope="col">사진</th>
                      <th scope="col">상품 이름</th>
                      <th scope="col">옵션</th>
                      <th scope="col">레터링</th>
                      <th scope="col">요청사항</th>
                      <th scope="col">수량</th>
                      <th scope="col">가격</th>
                    </tr>
                  </thead>
                  <tbody>
                   <%
                      for (OrderItem item : orderItemList) {
                    %>
                    <tr>
                      <td class="num"><%= item.getOrderItemId() %></td>
                      <td class="strong nowrap">#<%= item.getOrderId() %></td>
                      <td><% if (item.getImageUrl() != null) { %><img class="at-thumb" src="<%= ctx + item.getImageUrl() %>" alt="" loading="lazy" onerror="this.style.visibility='hidden'"><% } %></td>
                      <td><span class="at-name"><%= HtmlUtil.escape(item.getProductName()) %> <span class="muted">#<%= item.getProductId() %></span></span></td>
                      <td class="desc"><%= item.getOptions() == null || item.getOptions().isEmpty() ? "-" : HtmlUtil.escape(item.getOptions()) %></td>
                      <td><% if (item.getLettering() != null && !item.getLettering().isEmpty()) { %><span class="lettering">"<%= HtmlUtil.escape(item.getLettering()) %>"</span><% } else { %><span class="muted">-</span><% } %></td>
                      <td class="desc"><%= item.getRequest() == null || item.getRequest().isEmpty() ? "-" : HtmlUtil.escape(item.getRequest()) %></td>
                      <td class="num center"><%= item.getQuantity() %></td>
                      <td class="price"><%= HtmlUtil.won(item.getPrice()) %>원</td>
                    </tr>
               <%
                     }
                     if (orderItemList.isEmpty()) {
               %>
                    <tr><td colspan="9" class="empty">주문 상품이 없어요.</td></tr>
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

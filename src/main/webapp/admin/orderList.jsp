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
</head>
<body>
  <jsp:include page="/common/header.jsp" />

  <main class="container" style="padding-block: 56px;">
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
           
           <table id="orderList">
                    <tr>
                      <th scope="col">주문 아이디</th> 
                      <th scope="col">고객 아이디</th>
                      <th scope="col">총 가격</th>
                      <th scope="col">픽업 일</th>
                      <th scope="col">픽업 시간</th>
                      <th scope="col">상태</th>
                      <th scope="col">주문일</th>
                    </tr>
                   <%
                      if (list != null) {
                        for (Order order : list) {
                    %>
                    <tr>
                      <td><%= order.getOrderId() %></td>
                      <td><%= order.getMemberId() %></td>
                      <td><%= order.getTotalPrice() %></td>
                      <td><%= order.getPickupDate() %></td>
                      <td><%= order.getPickupTime() %></td>
                      <td>
                        <form action="<%= ctx %>/admin/orderList.jsp" method="post" style="display:inline-flex; gap:6px; align-items:center;">
                          <input type="hidden" name="orderId" value="<%= order.getOrderId() %>">
                            <select name="status" id="selectStatus">
                              <% for (String st : Order.STATUS_FLOW) { %>
                              <option value="<%= st %>" <%= st.equals(order.getStatus()) ? "selected" : "" %>>
                              <%= Order.statusLabel(st) %>
                              </option>
                               <% } %>
                            </select>
                                <button id="statusbtn" type="submit">변경</button>
                        </form>
                      </td>
                      <td><%= order.getOrderedAt() %></td>
                      
                    </tr>
               <%
                     }
                   }
               %> 
               
            </table>
            <table id="orderItemList">
                    <tr>
                      <th scope="col">주문 상품 아이디</th> 
                      <th scope="col">주문 아이디</th>
                      <th scope="col">상품 아이디</th>
                      <th scope="col">상품 이름</th>
                      <th scope="col">상품 이미지 주소</th>
                      <th scope="col">옵션</th>
                      <th scope="col">레터링</th>
                      <th scope="col">요구사항</th>
                      <th scope="col">수량</th>
                      <th scope="col">가격</th>
                    </tr>
                   <%
                      for (OrderItem item : orderItemList) {
                    %>
                    <tr>
                      <td><%= item.getOrderItemId() %></td>
                      <td><%= item.getOrderId() %></td>
                      <td><%= item.getProductId() %></td>
                      <td><%= item.getProductName()%></td>
                      <td><%= item.getImageUrl() %></td>
                      <td><%= item.getOptions() %></td>
                      <td><%= item.getLettering() %></td>
                      <td><%= item.getRequest() %></td>
                      <td><%= item.getQuantity() %></td>
                      <td><%= item.getPrice() %></td>
                    </tr>
               <%
                     }
                   
               %> 
            </table>


   
  </main>

  <jsp:include page="/common/footer.jsp" />
</body>
</html>

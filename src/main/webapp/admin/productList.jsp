<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.io.*,java.sql.*,com.minecake.util.*,com.minecake.dao.*,com.minecake.dto.*,java.util.*" %>
<%--
  admin/productList.jsp — 상품 관리
  할 일: 상품 목록, Best 지정, 수정·삭제
  담당: 역할 C (README.md 역할 분담 참고)
--%>
<% String ctx = request.getContextPath(); %>
<!DOCTYPE html>
<html lang="ko">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>상품 관리 | Mine Cake</title>
  <link rel="stylesheet" href="<%= ctx %>/css/common.css">
  <link rel="stylesheet" href="<%= ctx %>/css/header.css">
  <link rel="stylesheet" href="<%= ctx %>/css/footer.css">
  <link rel="stylesheet" href="<%= ctx %>/css/admin.css">
  <link rel="stylesheet" href="<%= ctx %>/css/admin-table.css?v=2">
</head>
<body>
  <jsp:include page="/common/header.jsp" />

  <main class="container at-page">
    <h1 class="section-title">상품 관리</h1>

        <div class="at-wrap">
        <%
  request.setCharacterEncoding("UTF-8");
 // String ctx = request.getContextPath();

  // 1. 삭제 요청(POST + action=delete) 처리
  if ("POST".equalsIgnoreCase(request.getMethod()) && "delete".equals(request.getParameter("action"))) {
    boolean ok = false;
    Connection delConn = null;
    try {
      int delId = Integer.parseInt(request.getParameter("productId"));
      delConn = DBUtil.getConnection();
      ProductDAO delDao = new ProductDAO();
      delDao.deleteById(delConn, delId);
      ok = true;
    } catch (Exception e) {
      e.printStackTrace();
    } finally {
      if (delConn != null) {
        try { delConn.close(); } catch (SQLException e) {}
      }
    }
    out.clear();
    response.setContentType("text/plain; charset=UTF-8");
    out.print(ok ? "ok" : "fail");
    return;
  }
         List<Product> list = null;
  Connection conn = null;
  try {
    conn = DBUtil.getConnection();
    ProductDAO dao = new ProductDAO();
    list = dao.selectList(conn);
  } catch (SQLException e) {
    e.printStackTrace();
  } finally {
    if (conn != null) {
      try { conn.close(); } catch (SQLException e) {}
    }
  }
  %>
           
           <%
             java.time.format.DateTimeFormatter dayFmt = java.time.format.DateTimeFormatter.ofPattern("yyyy-MM-dd");
             int productCount = (list == null) ? 0 : list.size();
           %>
           <div class="at-head">
             <p>전체 상품 <strong><%= productCount %></strong>개 · 케이크와 추가 상품을 등록하고 수정·삭제할 수 있어요</p>
             <div class="at-head-actions">
               <a href="<%= ctx %>/admin/dashboard.jsp" class="at-back">← 관리자 홈</a>
               <button type="button" class="at-btn primary" onclick="location.href='<%= ctx %>/admin/product?action=form'">+ 상품 추가</button>
             </div>
           </div>

           <div class="at-box">
           <table class="at-table">
                  <thead>
                    <tr>
                      <th scope="col">아이디</th>
                      <th scope="col">사진</th>
                      <th scope="col">이름</th>
                      <th scope="col">유형</th>
                      <th scope="col">카테고리</th>
                      <th scope="col">가격</th>
                      <th scope="col">설명</th>
                      <th scope="col">등록일</th>
                      <th scope="col">관리</th>
                    </tr>
                  </thead>
                  <tbody>
                   <%
                      if (list != null && !list.isEmpty()) {
                        for (Product product : list) {
                          String rawImg = product.getImageUrl();
                          String imgPath = (rawImg != null) ? rawImg.trim() : "";
                          if (imgPath.startsWith("/")) imgPath = imgPath.substring(1);
                    %>
                    <tr>
                      <td class="num"><%= product.getProductId() %></td>
                      <td>
                          <% if (!imgPath.isEmpty()) { %>
                            <img class="at-thumb" src="<%= ctx %>/<%= imgPath %>" alt="<%= HtmlUtil.escape(product.getName()) %>" loading="lazy" onerror="this.style.visibility='hidden'">
                          <% } else { %>
                            <span class="muted">없음</span>
                          <% } %>
                      </td>
                      <td><span class="at-name"><%= HtmlUtil.escape(product.getName()) %><% if (product.getBest()) { %><span class="at-badge best">Best</span><% } %></span></td>
                      <td><span class="at-badge <%= "CAKE".equals(product.getType()) ? "dark" : "" %>"><%= product.getType() %></span></td>
                      <td class="muted nowrap"><%= product.getCategory() == null ? "-" : product.getCategory() %></td>
                      <td class="price"><%= HtmlUtil.won(product.getPrice()) %>원</td>
                      <td class="desc"><%= product.getDescription() == null ? "" : HtmlUtil.escape(product.getDescription()) %></td>
                      <td class="num"><%= product.getCreatedAt() == null ? "" : product.getCreatedAt().format(dayFmt) %></td>
                      <td>
                        <div class="at-actions">
                          <button type="button" class="at-btn" onclick="location.href='<%= ctx %>/admin/product?action=updateForm&productId=<%= product.getProductId() %>'">수정</button>
                          <button type="button" class="at-btn danger" onclick="cakeDelete( '<%=product.getProductId() %>', this)">삭제</button>
                        </div>
                      </td>
                    </tr>
               <%
                     }
                   } else {
               %>
                    <tr><td colspan="9" class="empty">등록된 상품이 없어요.</td></tr>
               <% } %>
                  </tbody>
            </table>
            </div>          
               

    </div>
    
  </main>
    <script>
  function cakeDelete(productId, btn) {
    if (!confirm("정말 삭제하시겠습니까?")) return;   // 취소 → 여기서 끝

    fetch(location.pathname, {                          // 같은 페이지로 요청
      method: "POST",
      headers: { "Content-Type": "application/x-www-form-urlencoded; charset=UTF-8" },
      body: "action=delete&productId=" + encodeURIComponent(productId)
    })
    .then(res => res.text())
    .then(text => {
      if (text.trim() === "ok") {
        btn.closest("tr").remove();                     // 해당 행만 화면에서 제거
        alert("삭제되었습니다.");
      } else {
        alert("삭제에 실패했습니다.");
      }
    })
    .catch(() => alert("오류가 발생했습니다."));
  }
</script>
  <jsp:include page="/common/footer.jsp" />
</body>
</html>

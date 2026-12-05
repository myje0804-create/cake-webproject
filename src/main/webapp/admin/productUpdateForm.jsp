<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.sql.*,java.util.*,com.minecake.util.*,com.minecake.dao.*,com.minecake.dto.*,com.minecake.controller.CakeServlet" %>
<%--
  admin/productUpdateForm.jsp — 상품 수정
  처리: POST /admin/product (AdminProductServlet) · 화면 디자인: 예지 (css/admin-form.css)
--%>
<%
  String ctx = request.getContextPath();
  request.setCharacterEncoding("UTF-8");

  // 수정할 상품 꺼내기 (?productId=번호)
  Product product = (Product) request.getAttribute("product");
  String idParam = request.getParameter("productId");
  if (product == null && idParam != null && !idParam.trim().isEmpty()) {
    try (Connection conn = DBUtil.getConnection()) {
      product = new ProductDAO().selectById(conn, Integer.parseInt(idParam.trim()));
    } catch (SQLException | NumberFormatException e) {
      e.printStackTrace();
    }
  }
  if (product == null) {
    response.sendRedirect(ctx + "/admin/product");
    return;
  }
  String curType = product.getType() == null ? "CAKE" : product.getType();
  String curCategory = product.getCategory() == null ? "" : product.getCategory();
  String curImage = product.getImageUrl() == null ? "" : product.getImageUrl();
  String curFolder = curImage.contains("/addons/") ? "addons" : "cakes";
  boolean curBest = product.getBest();

  // 카테고리 선택지 (메인 + 시즌)
  Map<String, String> cats = new LinkedHashMap<>();
  cats.put("", "없음 (추가 상품)");
  cats.putAll(CakeServlet.CATEGORIES);
  for (Map.Entry<String, String> e : CakeServlet.SEASON_CATEGORIES.entrySet()) cats.put(e.getKey(), "시즌 · " + e.getValue());
  if (!cats.containsKey(curCategory)) cats.put(curCategory, curCategory);
%>
<!DOCTYPE html>
<html lang="ko">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>상품 수정 | Mine Cake</title>
  <link rel="stylesheet" href="<%= ctx %>/css/common.css">
  <link rel="stylesheet" href="<%= ctx %>/css/header.css">
  <link rel="stylesheet" href="<%= ctx %>/css/footer.css">
  <link rel="stylesheet" href="<%= ctx %>/css/admin.css">
  <link rel="stylesheet" href="<%= ctx %>/css/admin-form.css?v=1">
</head>
<body>
  <jsp:include page="/common/header.jsp" />

  <main class="container af-page">
    <div class="af-head">
      <h1 class="section-title">상품 수정</h1>
      <a href="<%= ctx %>/admin/product" class="af-back">← 상품 목록</a>
    </div>

    <form action="<%= ctx %>/admin/product" method="post" enctype="multipart/form-data" class="af-card">
      <h2>상품 정보 <small class="af-hint">상품번호 <%= product.getProductId() %></small></h2>
      <p class="af-sub">바꿀 내용만 고치고 저장하세요. 사진을 새로 고르지 않으면 지금 사진이 그대로 유지돼요.</p>
      <input type="hidden" name="productId" value="<%= product.getProductId() %>">
      <input type="hidden" name="oldImageUrl" value="<%= HtmlUtil.escape(curImage) %>">

      <div class="af-grid">
        <div class="af-field">
          <label for="type">유형<span class="af-req">*</span></label>
          <select name="type" id="type" required>
            <option value="CAKE" <%= "CAKE".equals(curType) ? "selected" : "" %>>케이크 (CAKE)</option>
            <option value="ADDON" <%= "ADDON".equals(curType) ? "selected" : "" %>>추가 상품 (ADDON)</option>
          </select>
        </div>

        <div class="af-field">
          <label for="category">카테고리</label>
          <select name="category" id="category">
            <% for (Map.Entry<String, String> c : cats.entrySet()) { %>
              <option value="<%= HtmlUtil.escape(c.getKey()) %>" <%= c.getKey().equals(curCategory) ? "selected" : "" %>><%= HtmlUtil.escape(c.getValue()) %></option>
            <% } %>
          </select>
        </div>

        <div class="af-field">
          <label for="name">상품 이름<span class="af-req">*</span></label>
          <input type="text" name="name" id="name" value="<%= HtmlUtil.escape(product.getName()) %>" maxlength="100" required>
        </div>

        <div class="af-field">
          <label for="price">가격 (원)<span class="af-req">*</span></label>
          <input type="number" name="price" id="price" value="<%= product.getPrice() %>" min="0" step="100" required>
        </div>

        <div class="af-field full">
          <label for="description">설명</label>
          <textarea name="description" id="description" maxlength="500"><%= HtmlUtil.escape(product.getDescription()) %></textarea>
        </div>

        <div class="af-field full">
          <span class="af-label">상품 사진</span>
          <div class="af-photo">
            <% if (!curImage.isEmpty()) { %>
              <img id="photoPreview" src="<%= ctx %><%= HtmlUtil.escape(curImage) %>" alt="현재 상품 사진">
            <% } else { %>
              <div class="af-noimg" id="photoEmpty">사진 없음</div>
              <img id="photoPreview" alt="" hidden>
            <% } %>
            <div class="af-photo-info">
              <code>현재: <%= curImage.isEmpty() ? "없음" : HtmlUtil.escape(curImage) %></code>
              <input type="file" name="imageFile" id="imageFile" class="af-file" accept="image/*">
              <p class="af-hint">새 사진을 고르면 바로 미리보기로 바뀌어요.</p>
            </div>
          </div>
        </div>

        <div class="af-field">
          <label for="folder">사진 저장 폴더</label>
          <select name="folder" id="folder">
            <option value="cakes" <%= "cakes".equals(curFolder) ? "selected" : "" %>>cakes (케이크)</option>
            <option value="addons" <%= "addons".equals(curFolder) ? "selected" : "" %>>addons (추가 상품)</option>
          </select>
        </div>

        <div class="af-field">
          <span class="af-label">Best 상품</span>
          <div class="af-toggle">
            <label><input type="radio" name="best" value="true" <%= curBest ? "checked" : "" %>><span>예</span></label>
            <label><input type="radio" name="best" value="false" <%= curBest ? "" : "checked" %>><span>아니오</span></label>
          </div>
        </div>

        <div class="af-actions">
          <a href="<%= ctx %>/admin/product" class="af-btn">취소</a>
          <button type="submit" class="af-btn primary">수정 저장</button>
        </div>
      </div>
    </form>
  </main>

  <jsp:include page="/common/footer.jsp" />

  <script>
    // 화면 전용: 유형을 바꾸면 사진 폴더도 맞춰 주고, 새 사진을 고르면 미리보기로 보여 줌
    (function () {
      var type = document.getElementById('type');
      var folder = document.getElementById('folder');
      type.addEventListener('change', function () {
        folder.value = type.value === 'ADDON' ? 'addons' : 'cakes';
      });

      var file = document.getElementById('imageFile');
      var preview = document.getElementById('photoPreview');
      var empty = document.getElementById('photoEmpty');
      file.addEventListener('change', function () {
        if (!file.files || !file.files[0]) return;
        preview.src = URL.createObjectURL(file.files[0]);
        preview.hidden = false;
        if (empty) empty.hidden = true;
      });
    })();
  </script>
</body>
</html>

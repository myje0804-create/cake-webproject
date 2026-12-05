<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.sql.*,java.util.*,com.minecake.util.*,com.minecake.dao.*,com.minecake.dto.*,com.minecake.controller.CakeServlet" %>
<%--
  admin/productForm.jsp — 상품 등록
  처리: POST /admin/product (AdminProductServlet) · 화면 디자인: 예지 (css/admin-form.css)
--%>
<%
  String ctx = request.getContextPath();
  request.setCharacterEncoding("UTF-8");

  String curType = "CAKE";
  String curCategory = "";
  String curFolder = "cakes";
  boolean curBest = false;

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
  <title>상품 등록 | Mine Cake</title>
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
      <h1 class="section-title">상품 등록</h1>
      <a href="<%= ctx %>/admin/product" class="af-back">← 상품 목록</a>
    </div>

    <form action="<%= ctx %>/admin/product" method="post" enctype="multipart/form-data" class="af-card">
      <h2>새 상품 정보</h2>
      <p class="af-sub"><span class="af-req">*</span> 표시는 꼭 입력해야 해요.</p>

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
          <input type="text" name="name" id="name" value="" maxlength="100" required>
        </div>

        <div class="af-field">
          <label for="price">가격 (원)<span class="af-req">*</span></label>
          <input type="number" name="price" id="price" value="" min="0" step="100" required>
        </div>

        <div class="af-field full">
          <label for="description">설명</label>
          <textarea name="description" id="description" maxlength="500"></textarea>
        </div>

        <div class="af-field full">
          <span class="af-label">상품 사진<span class="af-req">*</span></span>
          <div class="af-photo">
            <div class="af-noimg" id="photoEmpty">미리보기</div>
            <img id="photoPreview" alt="" hidden>
            <div class="af-photo-info">
              <input type="file" name="imageFile" id="imageFile" class="af-file" accept="image/*" required>
              <p class="af-hint">jpg · png · webp 사진을 골라 주세요.</p>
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
          <button type="submit" class="af-btn primary">상품 등록</button>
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

<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.time.format.DateTimeFormatter, java.util.Locale, com.minecake.dto.Order, com.minecake.dto.OrderItem, com.minecake.util.HtmlUtil" %>
<%--
  review/write.jsp — 후기 작성 (픽업 완료한 케이크만)
  담당: 예지 · 데이터: ReviewServlet(GET /review?action=write)이 넣어 줌
--%>
<%
    String ctx = request.getContextPath();
    Order order = (Order) request.getAttribute("order");
    OrderItem item = (OrderItem) request.getAttribute("item");
    if (order == null || item == null) {   // 주소로 바로 들어오면 마이페이지로
        response.sendRedirect(ctx + "/order?action=mypage");
        return;
    }
    String error = (String) request.getAttribute("error");
    String errorText = null;
    if ("rating".equals(error)) errorText = "별점을 골라 주세요.";
    else if ("short".equals(error)) errorText = "후기는 10자 이상 적어 주세요.";
    else if ("big".equals(error)) errorText = "사진은 5MB 이하만 올릴 수 있어요.";
    else if ("type".equals(error)) errorText = "사진은 JPG · PNG · WEBP 파일만 올릴 수 있어요.";
    DateTimeFormatter dayFmt = DateTimeFormatter.ofPattern("yyyy.MM.dd (E)", Locale.KOREAN);
    String[] starWords = { "", "별로예요", "아쉬워요", "보통이에요", "좋아요", "최고예요" };
%>
<!DOCTYPE html>
<html lang="ko">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>후기 작성 | Mine Cake</title>
  <link rel="stylesheet" href="<%= ctx %>/css/common.css">
  <link rel="stylesheet" href="<%= ctx %>/css/header.css">
  <link rel="stylesheet" href="<%= ctx %>/css/footer.css">
  <link rel="stylesheet" href="<%= ctx %>/css/review.css">
</head>
<body>
  <jsp:include page="/common/header.jsp" />

  <main class="container review-page">
    <h1 class="section-title">후기 작성</h1>
    <p class="section-sub">받아 보신 케이크는 어떠셨나요? 다른 고객님들께 큰 도움이 돼요</p>

    <form class="review-form" method="post" action="<%= ctx %>/review" enctype="multipart/form-data">
      <input type="hidden" name="orderId" value="<%= order.getOrderId() %>">
      <input type="hidden" name="productId" value="<%= item.getProductId() %>">

      <% if (errorText != null) { %><p class="review-error"><%= errorText %></p><% } %>

      <!-- 어떤 케이크인지 -->
      <div class="review-product">
        <div class="review-thumb">
          <% if (item.getImageUrl() != null) { %><img src="<%= ctx + item.getImageUrl() %>" alt="" onerror="this.remove()"><% } %>
        </div>
        <div>
          <p class="review-product-name"><%= HtmlUtil.escape(item.getProductName()) %></p>
          <% if (item.getOptions() != null) { %><p class="review-product-sub"><%= HtmlUtil.escape(item.getOptions()) %></p><% } %>
          <% if (item.getLettering() != null) { %><p class="review-product-lettering">"<%= HtmlUtil.escape(item.getLettering()) %>"</p><% } %>
          <p class="review-product-sub">주문 #<%= order.getOrderId() %><%= order.getPickupDate() == null ? "" : " · " + order.getPickupDate().format(dayFmt) + " 픽업" %></p>
        </div>
      </div>

      <!-- 별점 -->
      <fieldset class="review-field">
        <legend class="review-label">별점 <span class="req">필수</span></legend>
        <div class="star-picker">
          <% for (int s = 5; s >= 1; s--) { %>
            <input type="radio" name="rating" id="star<%= s %>" value="<%= s %>" <%= s == 5 ? "checked" : "" %>>
            <label for="star<%= s %>" title="<%= starWords[s] %>" aria-label="<%= s %>점 <%= starWords[s] %>">&#9733;</label>
          <% } %>
        </div>
        <p class="star-word" id="starWord">최고예요</p>
      </fieldset>

      <!-- 내용 -->
      <div class="review-field">
        <label class="review-label" for="content">후기 <span class="req">필수</span>
          <span class="review-count" id="contentCount">0 / 500</span>
        </label>
        <textarea id="content" name="content" minlength="10" maxlength="500" required
                  placeholder="맛, 디자인, 레터링, 픽업 경험을 자유롭게 적어 주세요 (10자 이상)"></textarea>
      </div>

      <!-- 사진 -->
      <div class="review-field">
        <span class="review-label">사진 <span class="opt">선택</span></span>
        <label class="photo-drop" id="photoDrop">
          <input type="file" name="photo" id="photo" accept="image/jpeg,image/png,image/webp">
          <span class="photo-empty" id="photoEmpty">
            <strong>케이크 사진 올리기</strong>
            <small>JPG · PNG · WEBP, 5MB 이하 · 사진이 없으면 상품 사진으로 보여요</small>
          </span>
          <img id="photoPreview" alt="올린 사진 미리보기" hidden>
        </label>
        <button type="button" class="photo-remove" id="photoRemove" hidden>사진 빼기</button>
      </div>

      <div class="review-actions">
        <a href="<%= ctx %>/order?action=mypage#o<%= order.getOrderId() %>" class="btn">취소</a>
        <button type="submit" class="btn btn-orange">후기 등록</button>
      </div>
    </form>
  </main>

  <jsp:include page="/common/footer.jsp" />

  <script>
    (function () {
      // 별점 문구
      var words = ['', '별로예요', '아쉬워요', '보통이에요', '좋아요', '최고예요'];
      var starWord = document.getElementById('starWord');
      document.querySelectorAll('.star-picker input').forEach(function (r) {
        r.addEventListener('change', function () { starWord.textContent = words[r.value]; });
      });

      // 글자 수
      var content = document.getElementById('content');
      var count = document.getElementById('contentCount');
      function updateCount() {
        count.textContent = content.value.length + ' / 500';
        count.classList.toggle('ok', content.value.trim().length >= 10);
      }
      content.addEventListener('input', updateCount);
      updateCount();

      // 사진 미리보기
      var photo = document.getElementById('photo');
      var preview = document.getElementById('photoPreview');
      var empty = document.getElementById('photoEmpty');
      var removeBtn = document.getElementById('photoRemove');
      photo.addEventListener('change', function () {
        var f = photo.files[0];
        if (!f) return clearPhoto();
        if (f.size > 5 * 1024 * 1024) {
          alertBox('사진은 5MB 이하만 올릴 수 있어요.');
          return clearPhoto();
        }
        preview.src = URL.createObjectURL(f);
        preview.hidden = false;
        empty.hidden = true;
        removeBtn.hidden = false;
      });
      removeBtn.addEventListener('click', clearPhoto);
      function clearPhoto() {
        photo.value = '';
        preview.hidden = true;
        preview.removeAttribute('src');
        empty.hidden = false;
        removeBtn.hidden = true;
      }
      function alertBox(msg) {
        var p = document.querySelector('.review-error');
        if (!p) {
          p = document.createElement('p');
          p.className = 'review-error';
          document.querySelector('.review-form').prepend(p);
        }
        p.textContent = msg;
      }
    })();
  </script>
</body>
</html>

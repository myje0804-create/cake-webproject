<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.List, java.time.format.DateTimeFormatter, com.minecake.dto.Review, com.minecake.util.HtmlUtil" %>
<%--
  admin/reviewList.jsp — 관리자 후기 관리 (목록 · 숨김 · 삭제 · 필터 · 요약)
  담당: 예지 · 데이터: AdminReviewServlet(GET /admin/review)이 넣어 줌
--%>
<%
    String ctx = request.getContextPath();
    @SuppressWarnings("unchecked")
    List<Review> list = (List<Review>) request.getAttribute("reviews");
    if (list == null) {   // 주소로 바로 들어오면 서블릿을 거쳐서 다시 오기
        response.sendRedirect(ctx + "/admin/review");
        return;
    }
    String status = (String) request.getAttribute("status");
    String star = (String) request.getAttribute("star");
    int pageNo = (Integer) request.getAttribute("page");
    int totalPages = (Integer) request.getAttribute("totalPages");
    int filteredCount = (Integer) request.getAttribute("filteredCount");
    int[] summary = (int[]) request.getAttribute("summary");   // 전체, 숨김, 낮은 별점
    double avg = (Double) request.getAttribute("avgRating");
    String msg = (String) request.getAttribute("msg");
    DateTimeFormatter fmt = DateTimeFormatter.ofPattern("yyyy.MM.dd");

    String base = ctx + "/admin/review";
    String statusQ = "status=" + status;   // 별점 필터를 바꿀 때 상태는 유지
    String starQ = "star=" + star;         // 상태 탭을 바꿀 때 별점은 유지
    String listQ = statusQ + "&" + starQ;  // 페이지 이동용

    String[][] statusTabs = { {"all", "전체"}, {"visible", "공개 중"}, {"hidden", "숨김"} };
    String[][] starTabs = { {"all", "모든 별점"}, {"5", "★5"}, {"4", "★4"}, {"3", "★3"}, {"low", "★1~2 (낮은 별점)"} };
%>
<!DOCTYPE html>
<html lang="ko">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>후기 관리 | Mine Cake 관리자</title>
  <link rel="stylesheet" href="<%= ctx %>/css/common.css">
  <link rel="stylesheet" href="<%= ctx %>/css/header.css">
  <link rel="stylesheet" href="<%= ctx %>/css/footer.css">
  <link rel="stylesheet" href="<%= ctx %>/css/support.css">
  <link rel="stylesheet" href="<%= ctx %>/css/admin-review.css?v=2">
</head>
<body>
  <jsp:include page="/common/header.jsp" />

  <main class="container support-page">
    <h1 class="section-title">후기 관리</h1>
    <p class="section-sub">숨긴 후기는 고객 화면(상품 상세·후기 수)에서 빠지고, 언제든 다시 보이게 할 수 있어요</p>

    <div class="review-admin">
      <% if ("hidden".equals(msg)) { %>
        <p class="notice-box">후기를 숨겼어요. 고객 화면에서 더 이상 보이지 않아요.</p>
      <% } else if ("shown".equals(msg)) { %>
        <p class="notice-box">후기를 다시 공개했어요.</p>
      <% } else if ("deleted".equals(msg)) { %>
        <p class="notice-box">후기를 삭제했어요.</p>
      <% } %>

      <!-- 요약 숫자 (누르면 그 조건으로 바로 보기) -->
      <section class="stat-row" aria-label="후기 요약">
        <a class="stat stat-link" href="<%= base %>">
          <p class="stat-label">전체 후기</p>
          <p class="stat-value"><%= summary[0] %></p>
        </a>
        <div class="stat">
          <p class="stat-label">평균 별점 (공개 후기)</p>
          <p class="stat-value"><span class="avg-star">&#9733;</span> <%= String.format("%.1f", avg) %></p>
        </div>
        <a class="stat stat-link" href="<%= base %>?status=hidden">
          <p class="stat-label">숨긴 후기</p>
          <p class="stat-value"><%= summary[1] %></p>
        </a>
        <a class="stat stat-link" href="<%= base %>?star=low">
          <p class="stat-label">낮은 별점 (1~2점)</p>
          <p class="stat-value <%= summary[2] > 0 ? "accent" : "" %>"><%= summary[2] %></p>
        </a>
      </section>

      <!-- 필터: 공개 상태 + 별점 -->
      <div class="review-filters">
        <nav class="filter-tabs" aria-label="공개 상태">
          <% for (String[] t : statusTabs) { %>
            <a href="<%= base %>?status=<%= t[0] %>&<%= starQ %>" class="<%= t[0].equals(status) ? "active" : "" %>"><%= t[1] %></a>
          <% } %>
          <a href="<%= ctx %>/admin/dashboard.jsp" class="back-link">← 관리자 홈</a>
        </nav>
        <nav class="star-tabs" aria-label="별점">
          <% for (String[] t : starTabs) { %>
            <a href="<%= base %>?<%= statusQ %>&star=<%= t[0] %>" class="<%= t[0].equals(star) ? "active" : "" %>"><%= t[1] %></a>
          <% } %>
        </nav>
        <p class="result-count">후기 <strong><%= filteredCount %></strong>개</p>
      </div>

      <% if (list.isEmpty()) { %>
        <div class="empty-box">해당하는 후기가 없어요.</div>
      <% } else { %>
        <ul class="ra-list">
          <% for (Review r : list) {
               String img = r.getImageUrl();
               String imgSrc = (img == null || img.isEmpty()) ? null
                             : (img.startsWith("http") ? img : ctx + img);
          %>
            <li class="ra-item <%= r.isHidden() ? "is-hidden" : "" %>" id="r<%= r.getReviewId() %>">
              <a class="ra-thumb" href="<%= ctx %>/cake?id=<%= r.getProductId() %>" title="상품 상세 보기">
                <% if (imgSrc != null) { %>
                  <img src="<%= HtmlUtil.escape(imgSrc) %>" alt="후기 사진" loading="lazy" onerror="this.remove()">
                <% } else { %>
                  <span class="ra-nophoto">사진 없음</span>
                <% } %>
              </a>

              <div class="ra-body">
                <div class="ra-top">
                  <span class="ra-stars" aria-label="별점 <%= r.getRating() %>점">
                    <% for (int s = 1; s <= 5; s++) { %><span class="<%= s <= r.getRating() ? "on" : "" %>">&#9733;</span><% } %>
                  </span>
                  <% if (r.isHidden()) { %><span class="ra-badge">숨김</span><% } %>
                  <% if (r.getRating() <= 2) { %><span class="ra-badge low">낮은 별점</span><% } %>
                </div>
                <a class="ra-product" href="<%= ctx %>/cake?id=<%= r.getProductId() %>"><%= HtmlUtil.escape(r.getProductName()) %></a>
                <p class="ra-content"><%= r.getContent() == null || r.getContent().isEmpty() ? "(내용 없음)" : HtmlUtil.escape(r.getContent()) %></p>
                <p class="ra-meta">
                  #<%= r.getReviewId() %> · <%= HtmlUtil.escape(r.getWriterName()) %> (@<%= HtmlUtil.escape(r.getWriterLoginId()) %>)
                  · 주문 #<%= r.getOrderId() %>
                  · <%= r.getCreatedAt() == null ? "" : r.getCreatedAt().format(fmt) %>
                </p>
              </div>

              <div class="ra-actions">
                <form method="post" action="<%= base %>">
                  <input type="hidden" name="reviewId" value="<%= r.getReviewId() %>">
                  <input type="hidden" name="action" value="<%= r.isHidden() ? "show" : "hide" %>">
                  <input type="hidden" name="status" value="<%= status %>">
                  <input type="hidden" name="star" value="<%= star %>">
                  <input type="hidden" name="page" value="<%= pageNo %>">
                  <button type="submit" class="btn ra-btn"><%= r.isHidden() ? "다시 보이기" : "숨기기" %></button>
                </form>

                <!-- 삭제: 한 번 더 확인하는 칸이 펼쳐짐 -->
                <button type="button" class="btn ra-btn ra-del-open" data-target="del<%= r.getReviewId() %>">삭제</button>
                <form method="post" action="<%= base %>" class="ra-del-confirm" id="del<%= r.getReviewId() %>" hidden>
                  <input type="hidden" name="reviewId" value="<%= r.getReviewId() %>">
                  <input type="hidden" name="action" value="delete">
                  <input type="hidden" name="status" value="<%= status %>">
                  <input type="hidden" name="star" value="<%= star %>">
                  <input type="hidden" name="page" value="<%= pageNo %>">
                  <p>완전히 삭제할까요?<br>되돌릴 수 없어요.</p>
                  <div class="ra-del-row">
                    <button type="submit" class="btn ra-btn danger">삭제</button>
                    <button type="button" class="btn ra-btn ra-del-cancel">취소</button>
                  </div>
                </form>
              </div>
            </li>
          <% } %>
        </ul>

        <!-- 페이지 번호 -->
        <% if (totalPages > 1) {
             int from = Math.max(1, pageNo - 2), to = Math.min(totalPages, pageNo + 2);
        %>
          <nav class="pager" aria-label="페이지">
            <% if (pageNo > 1) { %><a href="<%= base %>?<%= listQ %>&page=<%= pageNo - 1 %>">‹ 이전</a><% } %>
            <% if (from > 1) { %><a href="<%= base %>?<%= listQ %>&page=1">1</a><% if (from > 2) { %><span>…</span><% } %><% } %>
            <% for (int p = from; p <= to; p++) { %>
              <a href="<%= base %>?<%= listQ %>&page=<%= p %>" class="<%= p == pageNo ? "active" : "" %>"><%= p %></a>
            <% } %>
            <% if (to < totalPages) { %><% if (to < totalPages - 1) { %><span>…</span><% } %><a href="<%= base %>?<%= listQ %>&page=<%= totalPages %>"><%= totalPages %></a><% } %>
            <% if (pageNo < totalPages) { %><a href="<%= base %>?<%= listQ %>&page=<%= pageNo + 1 %>">다음 ›</a><% } %>
          </nav>
        <% } %>
      <% } %>
    </div>
  </main>

  <jsp:include page="/common/footer.jsp" />

  <script>
    // 삭제 버튼 → 확인 칸 열기 / 취소 → 닫기
    document.querySelectorAll('.ra-del-open').forEach(function (btn) {
      btn.addEventListener('click', function () {
        var box = document.getElementById(btn.dataset.target);
        box.hidden = false;
        btn.hidden = true;
      });
    });
    document.querySelectorAll('.ra-del-cancel').forEach(function (btn) {
      btn.addEventListener('click', function () {
        var box = btn.closest('.ra-del-confirm');
        box.hidden = true;
        box.parentElement.querySelector('.ra-del-open').hidden = false;
      });
    });
  </script>
</body>
</html>

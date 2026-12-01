<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.List, java.time.format.DateTimeFormatter, com.minecake.dto.Review, com.minecake.util.HtmlUtil" %>
<%--
  review/list.jsp — 고객 후기 목록 (메인 "후기 더보기")
  담당: 예지 · 데이터: ReviewServlet(GET /review?action=list)이 넣어 줌
--%>
<%
    String ctx = request.getContextPath();
    @SuppressWarnings("unchecked")
    List<Review> list = (List<Review>) request.getAttribute("reviews");
    if (list == null) {   // 주소로 바로 들어오면 서블릿을 거쳐서 다시 오기
        response.sendRedirect(ctx + "/review?action=list");
        return;
    }
    String sort = (String) request.getAttribute("sort");
    boolean photoOnly = (Boolean) request.getAttribute("photoOnly");
    int pageNo = (Integer) request.getAttribute("page");
    int totalPages = (Integer) request.getAttribute("totalPages");
    int filteredCount = (Integer) request.getAttribute("filteredCount");
    int[] ratingCounts = (int[]) request.getAttribute("ratingCounts");
    double avg = (Double) request.getAttribute("avgRating");
    int totalAll = 0;
    for (int i = 1; i <= 5; i++) totalAll += ratingCounts[i];
    DateTimeFormatter fmt = DateTimeFormatter.ofPattern("yyyy.MM.dd");

    String base = ctx + "/review?action=list";
    String photoQ = photoOnly ? "&photo=1" : "";
    String sortQ = "&sort=" + sort;
    String[][] sorts = { {"latest", "최신순"}, {"high", "별점 높은순"}, {"low", "별점 낮은순"} };
%>
<!DOCTYPE html>
<html lang="ko">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>고객 후기 | Mine Cake</title>
  <link rel="stylesheet" href="<%= ctx %>/css/common.css">
  <link rel="stylesheet" href="<%= ctx %>/css/header.css">
  <link rel="stylesheet" href="<%= ctx %>/css/footer.css">
  <link rel="stylesheet" href="<%= ctx %>/css/review.css?v=2">
</head>
<body>
  <jsp:include page="/common/header.jsp" />

  <main class="container review-page">
    <h1 class="section-title">고객 후기</h1>
    <p class="section-sub">픽업을 마친 고객님들이 직접 남겨 주신 후기예요</p>

    <div class="rv-wrap">
      <!-- 요약: 평균 별점 + 별점별 막대 -->
      <section class="rv-summary" aria-label="후기 요약">
        <div class="rv-avg">
          <p class="rv-avg-num"><%= String.format("%.1f", avg) %></p>
          <p class="rv-avg-stars" aria-label="평균 별점 <%= String.format("%.1f", avg) %>점">
            <% for (int s = 1; s <= 5; s++) { %><span class="<%= s <= Math.round(avg) ? "on" : "" %>">&#9733;</span><% } %>
          </p>
          <p class="rv-avg-count">후기 <strong><%= totalAll %></strong>개</p>
        </div>
        <ul class="rv-bars">
          <% for (int s = 5; s >= 1; s--) {
               int pct = totalAll == 0 ? 0 : (int) Math.round(ratingCounts[s] * 100.0 / totalAll); %>
            <li>
              <span class="rv-bar-label"><%= s %>점</span>
              <span class="rv-bar"><span style="width: <%= pct %>%"></span></span>
              <span class="rv-bar-count"><%= ratingCounts[s] %></span>
            </li>
          <% } %>
        </ul>
      </section>

      <!-- 보기 설정 -->
      <div class="rv-toolbar">
        <nav class="rv-tabs" aria-label="후기 종류">
          <a href="<%= base + sortQ %>" class="<%= photoOnly ? "" : "active" %>">전체 후기</a>
          <a href="<%= base + sortQ %>&photo=1" class="<%= photoOnly ? "active" : "" %>">사진 후기만</a>
        </nav>
        <nav class="rv-sorts" aria-label="정렬">
          <% for (String[] st : sorts) { %>
            <a href="<%= base %>&sort=<%= st[0] %><%= photoQ %>" class="<%= st[0].equals(sort) ? "active" : "" %>"><%= st[1] %></a>
          <% } %>
        </nav>
      </div>
      <p class="rv-result">후기 <strong><%= filteredCount %></strong>개</p>

      <% if (list.isEmpty()) { %>
        <div class="rv-empty">
          <p>아직 후기가 없어요.</p>
          <a href="<%= ctx %>/cake" class="btn btn-orange">케이크 보러 가기</a>
        </div>
      <% } else { %>
        <ul class="rv-grid">
          <% for (Review r : list) { %>
            <li class="rv-card">
              <button type="button" class="rv-photo"
                      data-src="<%= r.getImageUrl() == null ? "" : ctx + r.getImageUrl() %>"
                      data-product="<%= HtmlUtil.escape(r.getProductName()) %>"
                      data-content="<%= HtmlUtil.escape(r.getContent()) %>"
                      data-lettering="<%= HtmlUtil.escape(r.getLettering()) %>"
                      data-writer="<%= HtmlUtil.escape(r.getMaskedWriter()) %>"
                      data-date="<%= r.getCreatedAt() == null ? "" : r.getCreatedAt().format(fmt) %>"
                      data-rating="<%= r.getRating() %>"
                      aria-label="<%= HtmlUtil.escape(r.getMaskedWriter()) %> 님 후기 크게 보기">
                <% if (r.getImageUrl() != null) { %>
                  <img src="<%= ctx + r.getImageUrl() %>" alt="" loading="lazy" onerror="this.remove()">
                <% } %>
              </button>
              <div class="rv-body">
                <p class="rv-stars" aria-label="별점 <%= r.getRating() %>점">
                  <% for (int s = 1; s <= 5; s++) { %><span class="<%= s <= r.getRating() ? "on" : "" %>">&#9733;</span><% } %>
                </p>
                <a class="rv-product" href="<%= ctx %>/cake?id=<%= r.getProductId() %>"><%= HtmlUtil.escape(r.getProductName()) %></a>
                <% if (r.getLettering() != null && !r.getLettering().isEmpty()) { %>
                  <p class="rv-lettering">"<%= HtmlUtil.escape(r.getLettering()) %>"</p>
                <% } %>
                <p class="rv-content"><%= HtmlUtil.escape(r.getContent()) %></p>
                <p class="rv-meta"><span><%= HtmlUtil.escape(r.getMaskedWriter()) %></span><span><%= r.getCreatedAt() == null ? "" : r.getCreatedAt().format(fmt) %></span></p>
              </div>
            </li>
          <% } %>
        </ul>

        <!-- 페이지 번호 -->
        <% if (totalPages > 1) {
             int from = Math.max(1, pageNo - 2), to = Math.min(totalPages, pageNo + 2);
             String listQ = base + sortQ + photoQ;
        %>
          <nav class="rv-pager" aria-label="페이지">
            <% if (pageNo > 1) { %><a href="<%= listQ %>&page=<%= pageNo - 1 %>">‹ 이전</a><% } %>
            <% if (from > 1) { %><a href="<%= listQ %>&page=1">1</a><% if (from > 2) { %><span>…</span><% } %><% } %>
            <% for (int p = from; p <= to; p++) { %>
              <a href="<%= listQ %>&page=<%= p %>" class="<%= p == pageNo ? "active" : "" %>"><%= p %></a>
            <% } %>
            <% if (to < totalPages) { %><% if (to < totalPages - 1) { %><span>…</span><% } %><a href="<%= listQ %>&page=<%= totalPages %>"><%= totalPages %></a><% } %>
            <% if (pageNo < totalPages) { %><a href="<%= listQ %>&page=<%= pageNo + 1 %>">다음 ›</a><% } %>
          </nav>
        <% } %>
      <% } %>
    </div>

    <!-- 후기 크게 보기 -->
    <dialog class="rv-dialog" id="rvDialog" aria-label="후기 크게 보기">
      <button type="button" class="rv-dialog-close" id="rvClose" aria-label="닫기">&times;</button>
      <div class="rv-dialog-photo"><img id="rvImg" src="" alt=""></div>
      <div class="rv-dialog-body">
        <p class="rv-stars" id="rvStars"></p>
        <p class="rv-product" id="rvProduct"></p>
        <p class="rv-lettering" id="rvLettering"></p>
        <p class="rv-dialog-content" id="rvContent"></p>
        <p class="rv-meta"><span id="rvWriter"></span><span id="rvDate"></span></p>
      </div>
    </dialog>
  </main>

  <jsp:include page="/common/footer.jsp" />

  <script>
    (function () {
      var dialog = document.getElementById('rvDialog');
      if (!dialog || !dialog.showModal) return;
      function set(id, text) {
        var el = document.getElementById(id);
        el.textContent = text || '';
        el.hidden = !text;
      }
      document.querySelectorAll('.rv-photo').forEach(function (btn) {
        btn.addEventListener('click', function () {
          var d = btn.dataset;
          var img = document.getElementById('rvImg');
          img.src = d.src;
          img.alt = d.product + ' 후기 사진';
          var stars = '';
          for (var s = 1; s <= 5; s++) stars += '<span class="' + (s <= d.rating ? 'on' : '') + '">&#9733;</span>';
          document.getElementById('rvStars').innerHTML = stars;
          set('rvProduct', d.product);
          set('rvLettering', d.lettering ? '"' + d.lettering + '"' : '');
          set('rvContent', d.content);
          set('rvWriter', d.writer);
          set('rvDate', d.date);
          dialog.showModal();
        });
      });
      document.getElementById('rvClose').addEventListener('click', function () { dialog.close(); });
      dialog.addEventListener('click', function (e) { if (e.target === dialog) dialog.close(); });
    })();
  </script>
</body>
</html>

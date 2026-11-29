<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.List, java.time.format.DateTimeFormatter, com.minecake.dto.Inquiry, com.minecake.util.HtmlUtil" %>
<%--
  support/inquiry.jsp — 고객센터 1:1 문의 (② 고객센터)
  담당: 예지 · 데이터: SupportServlet(GET /support)이 inquiries를 넣어 줌
  ※ 주소창에서 바로 열면 데이터가 없으므로 /support 로 다시 보냄
--%>
<%
    String ctx = request.getContextPath();
    @SuppressWarnings("unchecked")
    List<Inquiry> list = (List<Inquiry>) request.getAttribute("inquiries");
    if (list == null) {
        response.sendRedirect(ctx + "/support?action=inquiry");
        return;
    }
    String msg = (String) request.getAttribute("msg");
    DateTimeFormatter fmt = DateTimeFormatter.ofPattern("yyyy.MM.dd HH:mm");
%>
<!DOCTYPE html>
<html lang="ko">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>1:1 문의 | Mine Cake</title>
  <link rel="stylesheet" href="<%= ctx %>/css/common.css">
  <link rel="stylesheet" href="<%= ctx %>/css/header.css">
  <link rel="stylesheet" href="<%= ctx %>/css/footer.css">
  <link rel="stylesheet" href="<%= ctx %>/css/support.css">
</head>
<body>
  <jsp:include page="/common/header.jsp" />

  <main class="container support-page">
    <h1 class="section-title">고객센터</h1>
    <p class="section-sub">궁금한 점을 남겨 주시면 확인 후 답변 드릴게요</p>
    <nav class="support-tabs" aria-label="고객센터 메뉴">
      <a href="<%= ctx %>/support">공지사항</a>
      <a href="<%= ctx %>/support?action=inquiry" class="active" aria-current="page">1:1 문의</a>
    </nav>

    <% if ("written".equals(msg)) { %>
      <p class="notice-box">문의가 접수됐어요. 답변이 달리면 아래 목록에서 확인할 수 있어요.</p>
    <% } else if ("empty".equals(msg)) { %>
      <p class="notice-box error">제목과 내용을 모두 적어 주세요.</p>
    <% } %>

    <div class="support-layout">
      <!-- 문의 쓰기 -->
      <section class="box">
        <h2 class="box-title">1:1 문의하기</h2>
        <form method="post" action="<%= ctx %>/support" id="inquiryForm">
          <input type="hidden" name="action" value="write">
          <div class="form-field">
            <label for="qTitle">제목</label>
            <input type="text" id="qTitle" name="title" maxlength="100" required
                   placeholder="예) 픽업 시간 변경이 가능한가요?">
          </div>
          <div class="form-field">
            <label for="qContent">내용</label>
            <textarea id="qContent" name="content" maxlength="2000" required
                      placeholder="주문번호가 있다면 같이 적어 주시면 더 빨리 확인할 수 있어요."></textarea>
            <p class="form-hint"><span id="qCount">0</span> / 2000</p>
          </div>
          <div class="form-actions">
            <button type="submit" class="btn btn-orange" id="qSend">문의 남기기</button>
          </div>
        </form>
      </section>

      <!-- 내 문의 -->
      <section>
        <h2 class="box-title">내 문의 <small><%= list.size() %>건</small></h2>
        <% if (list.isEmpty()) { %>
          <div class="empty-box">아직 남긴 문의가 없어요.</div>
        <% } else { %>
          <ul class="q-list">
            <% for (int i = 0; i < list.size(); i++) { Inquiry q = list.get(i); %>
              <li class="q-item">
                <details <%= i == 0 ? "open" : "" %>>
                  <summary>
                    <span class="q-badge <%= q.isAnswered() ? "done" : "waiting" %>"><%= q.isAnswered() ? "답변 완료" : "답변 대기" %></span>
                    <span class="q-title"><%= HtmlUtil.escape(q.getTitle()) %></span>
                    <span class="q-meta"><%= q.getCreatedAt() == null ? "" : q.getCreatedAt().format(fmt) %></span>
                  </summary>
                  <div class="q-body">
                    <p class="q-content"><%= HtmlUtil.escape(q.getContent()) %></p>
                    <% if (q.isAnswered()) { %>
                      <p class="q-answer"><span class="q-answer-label">Mine Cake 답변</span><%= HtmlUtil.escape(q.getAnswer()) %></p>
                    <% } else { %>
                      <p class="q-wait">확인 중이에요. 답변이 달리면 여기에 보여요.</p>
                    <% } %>
                  </div>
                </details>
              </li>
            <% } %>
          </ul>
        <% } %>
      </section>
    </div>
  </main>

  <jsp:include page="/common/footer.jsp" />
  <script>
    (function () {
      var c = document.getElementById('qContent'), n = document.getElementById('qCount');
      c.addEventListener('input', function () { n.textContent = c.value.length; });
      document.getElementById('inquiryForm').addEventListener('submit', function () {
        var b = document.getElementById('qSend'); b.disabled = true; b.textContent = '보내는 중…';
      });
    })();
  </script>
</body>
</html>

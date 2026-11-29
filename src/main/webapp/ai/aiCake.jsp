<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%--
  ai/aiCake.jsp — AI 케이크 추천
  할 일: ① 상황·받는 사람·분위기 입력 → AI 디자인·문구 추천 → 커스텀 화면에 적용
  담당: 역할 C (선우) · 디자인 정리: 예지 (css/ai.css)
  데이터: AiServlet(POST /ai/recommend)이 product, answer, error, id 를 넣어 줌
--%>
<% String ctx = request.getContextPath(); %>
<%
    String product = (String) request.getAttribute("product");
    String answer = (String) request.getAttribute("answer");
    String error = (String) request.getAttribute("error");

    String cakeId = request.getParameter("id");
    if (cakeId == null || cakeId.isBlank()) {
        cakeId = (String) request.getAttribute("product_id");
    }
    if (cakeId == null || cakeId.isBlank()) {
        cakeId = (String) request.getAttribute("id");
    }

    if (product == null) product = "";
    if (answer == null) answer = "";
    if (error == null) error = "";
    if (cakeId == null) cakeId = "";

    // 예시 질문 (누르면 입력칸에 채워짐)
    String[] examples = {
        "생일 케이크에 들어갈 문구를 3개만 추천해줘",
        "크리스마스에 어울리는 케이크 디자인 1가지만 추천해줘",
        "감사를 전하는 케이크에 들어갈 문구 추천해줘",
        "부모님 생신 케이크 문구 3개 추천해줘"
    };
%>
<%!
    // 입력과 답변을 HTML에 안전하게 출력
    private String escapeHtml(String text) {
        if (text == null) return "";
        return text.replace("&", "&amp;")
                   .replace("<", "&lt;")
                   .replace(">", "&gt;")
                   .replace("\"", "&quot;")
                   .replace("'", "&#39;");
    }
%>
<!DOCTYPE html>
<html lang="ko">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>AI 케이크 추천 | Mine Cake</title>
  <link rel="stylesheet" href="<%= ctx %>/css/common.css">
  <link rel="stylesheet" href="<%= ctx %>/css/header.css">
  <link rel="stylesheet" href="<%= ctx %>/css/footer.css">
  <link rel="stylesheet" href="<%= ctx %>/css/ai.css">
</head>
<body>
  <jsp:include page="/common/header.jsp" />

  <main class="container ai-page">
    <h1 class="section-title">AI 케이크 추천</h1>
    <p class="section-sub">상황과 받는 사람을 알려 주면 AI가 레터링 문구와 디자인을 추천해 드려요</p>

    <form method="post" action="<%= ctx %>/ai/recommend" class="ai-card" id="aiForm">
      <input type="hidden" name="id" value="<%= escapeHtml(cakeId) %>">

      <div>
        <p class="ai-label">이렇게 물어보세요</p>
        <div class="ai-examples">
          <% for (String ex : examples) { %>
            <button type="button" class="ai-example" data-text="<%= escapeHtml(ex) %>"><%= escapeHtml(ex) %></button>
          <% } %>
        </div>
      </div>

      <div>
        <label class="ai-label" for="aiQuestion">질문</label>
        <div class="ai-input-wrap">
          <textarea id="aiQuestion" name="product" class="ai-textarea" maxlength="300"
                    placeholder="예) 엄마 50번째 생신이에요. 따뜻한 분위기의 문구를 추천해 주세요."
                    required><%= escapeHtml(product) %></textarea>
          <span class="ai-count" id="aiCount">0 / 300</span>
        </div>
      </div>

      <button id="aiSend" type="submit" class="btn btn-orange ai-submit">추천받기</button>
      <p class="ai-note" id="aiNote">답변을 만드는 데 10~30초 정도 걸릴 수 있어요</p>
      <div class="ai-loading" id="aiLoading" role="status" aria-live="polite" hidden>
        <span class="ai-dots" aria-hidden="true"><i></i><i></i><i></i></span>
        <span>답변 생성 중이에요. 잠시만 기다려 주세요…</span>
      </div>
    </form>

    <% if (!answer.isEmpty()) {
         String[] lines = answer.split("\\r?\\n");
    %>
      <section class="ai-result" aria-live="polite">
        <h2 class="ai-result-title">Mine Cake의 추천 <small>마음에 드는 문구를 골라 보세요</small></h2>
        <p class="ai-question">Q. <%= escapeHtml(product) %></p>
        <ul class="ai-answers">
          <% for (String rawLine : lines) {
               String cleanLine = rawLine.trim()
                       .replaceFirst("^([0-9]+[.)]|[-*•])\\s*", "")
                       .replaceAll("^[\"']|[\"']$", "")
                       .trim();
               if (cleanLine.isEmpty()) continue;
          %>
            <li class="ai-answer">
              <span class="ai-answer-text"><%= escapeHtml(cleanLine) %></span>
              <div class="ai-answer-actions">
                <button type="button" class="btn btn-copy" data-text="<%= escapeHtml(cleanLine) %>">복사</button>
                <button type="button" class="btn btn-orange btn-apply" data-text="<%= escapeHtml(cleanLine) %>">이 문구로 커스텀하기</button>
              </div>
            </li>
          <% } %>
        </ul>
      </section>
    <% } %>

    <% if (!error.isEmpty()) { %>
      <p class="ai-error"><%= escapeHtml(error) %></p>
    <% } %>
  </main>

  <jsp:include page="/common/footer.jsp" />
  <script>
    (function () {
      var CUSTOM_PAGE_URL = "<%= ctx %>/cake/custom.jsp";
      var CAKE_ID = "<%= escapeHtml(cakeId) %>";
      var form = document.getElementById('aiForm');
      var input = document.getElementById('aiQuestion');
      var count = document.getElementById('aiCount');
      var send = document.getElementById('aiSend');

      function updateCount() { count.textContent = input.value.length + ' / 300'; }
      input.addEventListener('input', updateCount);
      updateCount();

      // 예시 질문 누르면 입력칸에 채우기
      document.querySelectorAll('.ai-example').forEach(function (b) {
        b.addEventListener('click', function () {
          input.value = b.getAttribute('data-text');
          updateCount();
          input.focus();
        });
      });

      // 보내는 동안 버튼 잠그기 (두 번 누르기 방지)
      form.addEventListener('submit', function () {
        send.disabled = true;
        send.textContent = '답변 생성 중…';
        document.getElementById('aiNote').hidden = true;
        document.getElementById('aiLoading').hidden = false;
        var old = document.querySelector('.ai-result');
        if (old) old.style.opacity = '.4';   // 이전 답변은 흐리게
      });

      // 복사
      document.querySelectorAll('.btn-copy').forEach(function (btn) {
        btn.addEventListener('click', function () {
          var text = btn.getAttribute('data-text');
          var done = function () {
            btn.textContent = '복사됨!';
            setTimeout(function () { btn.textContent = '복사'; }, 1500);
          };
          if (navigator.clipboard) {
            navigator.clipboard.writeText(text).then(done, function () { fallbackCopy(text); done(); });
          } else { fallbackCopy(text); done(); }
        });
      });
      function fallbackCopy(text) {
        var temp = document.createElement('textarea');
        temp.value = text;
        document.body.appendChild(temp);
        temp.select();
        document.execCommand('copy');
        document.body.removeChild(temp);
      }

      // 커스텀 화면으로 (케이크 번호 + 문구 전달)
      document.querySelectorAll('.btn-apply').forEach(function (btn) {
        btn.addEventListener('click', function () {
          var params = new URLSearchParams();
          if (CAKE_ID) params.append('id', CAKE_ID);
          params.append('lettering', btn.getAttribute('data-text'));
          location.href = CUSTOM_PAGE_URL + '?' + params.toString();
        });
      });
    })();
  </script>
</body>
</html>

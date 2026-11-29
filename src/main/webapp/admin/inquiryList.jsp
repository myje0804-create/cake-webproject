<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.List, java.time.format.DateTimeFormatter, com.minecake.dto.Inquiry, com.minecake.util.HtmlUtil" %>
<%--
  admin/inquiryList.jsp — 관리자 1:1 문의 답변
  담당: 예지 · 데이터: AdminInquiryServlet(GET /admin/inquiry)이 넣어 줌
--%>
<%
    String ctx = request.getContextPath();
    @SuppressWarnings("unchecked")
    List<Inquiry> list = (List<Inquiry>) request.getAttribute("inquiries");
    if (list == null) {
        response.sendRedirect(ctx + "/admin/inquiry");
        return;
    }
    String filter = (String) request.getAttribute("filter");
    int waiting = (Integer) request.getAttribute("waitingCount");
    String msg = (String) request.getAttribute("msg");
    DateTimeFormatter fmt = DateTimeFormatter.ofPattern("yyyy.MM.dd HH:mm");
%>
<!DOCTYPE html>
<html lang="ko">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>문의 관리 | Mine Cake 관리자</title>
  <link rel="stylesheet" href="<%= ctx %>/css/common.css">
  <link rel="stylesheet" href="<%= ctx %>/css/header.css">
  <link rel="stylesheet" href="<%= ctx %>/css/footer.css">
  <link rel="stylesheet" href="<%= ctx %>/css/support.css">
</head>
<body>
  <jsp:include page="/common/header.jsp" />

  <main class="container support-page">
    <h1 class="section-title">문의 관리</h1>
    <p class="section-sub">답변 대기 <strong><%= waiting %></strong>건 · 답변을 저장하면 고객 문의 화면에 바로 보여요</p>

    <% if ("answered".equals(msg)) { %>
      <p class="notice-box">답변을 저장했어요.</p>
    <% } else if ("empty".equals(msg)) { %>
      <p class="notice-box error">답변 내용을 적어 주세요.</p>
    <% } %>

    <div class="support-layout">
      <nav class="filter-tabs" aria-label="문의 보기">
        <a href="<%= ctx %>/admin/inquiry" class="<%= "all".equals(filter) ? "active" : "" %>">전체</a>
        <a href="<%= ctx %>/admin/inquiry?filter=waiting" class="<%= "waiting".equals(filter) ? "active" : "" %>">답변 대기 (<%= waiting %>)</a>
        <a href="<%= ctx %>/admin/inquiry?filter=done" class="<%= "done".equals(filter) ? "active" : "" %>">답변 완료</a>
        <a href="<%= ctx %>/admin/dashboard.jsp" style="margin-left:auto">← 관리자 홈</a>
      </nav>

      <% if (list.isEmpty()) { %>
        <div class="empty-box">해당하는 문의가 없어요.</div>
      <% } else { %>
        <ul class="q-list">
          <% for (Inquiry q : list) { %>
            <li class="q-item" id="q<%= q.getInquiryId() %>">
              <details <%= q.isAnswered() ? "" : "open" %>>
                <summary>
                  <span class="q-badge <%= q.isAnswered() ? "done" : "waiting" %>"><%= q.isAnswered() ? "답변 완료" : "답변 대기" %></span>
                  <span class="q-title">#<%= q.getInquiryId() %> <%= HtmlUtil.escape(q.getTitle()) %></span>
                  <span class="writer"><%= HtmlUtil.escape(q.getWriterName()) %> (@<%= HtmlUtil.escape(q.getWriterLoginId()) %>)</span>
                  <span class="q-meta"><%= q.getCreatedAt() == null ? "" : q.getCreatedAt().format(fmt) %></span>
                </summary>
                <div class="q-body">
                  <p class="q-content"><%= HtmlUtil.escape(q.getContent()) %></p>
                  <form method="post" action="<%= ctx %>/admin/inquiry" class="answer-form">
                    <input type="hidden" name="inquiryId" value="<%= q.getInquiryId() %>">
                    <input type="hidden" name="filter" value="<%= HtmlUtil.escape(filter) %>">
                    <label class="q-answer-label" for="a<%= q.getInquiryId() %>"><%= q.isAnswered() ? "답변 (고치기)" : "답변 쓰기" %></label>
                    <textarea id="a<%= q.getInquiryId() %>" name="answer" maxlength="2000" required
                              placeholder="고객에게 보여질 답변을 적어 주세요."><%= q.getAnswer() == null ? "" : HtmlUtil.escape(q.getAnswer()) %></textarea>
                    <div class="form-actions">
                      <button type="submit" class="btn btn-orange"><%= q.isAnswered() ? "답변 수정" : "답변 저장" %></button>
                    </div>
                  </form>
                </div>
              </details>
            </li>
          <% } %>
        </ul>
      <% } %>
    </div>
  </main>

  <jsp:include page="/common/footer.jsp" />
</body>
</html>

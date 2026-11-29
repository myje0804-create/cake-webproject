<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.io.*,java.sql.*,java.util.*,java.time.format.*,com.minecake.util.*,com.minecake.dao.*,com.minecake.dto.*" %>
<%--
  support/notice.jsp — 공지사항
  할 일: ② 공지 목록 / 상세
  담당: 역할 C (README.md 역할 분담 참고)
--%>
<%
  String ctx = request.getContextPath();
  @SuppressWarnings("unchecked")
  List<Notice> noticeList = (List<Notice>) request.getAttribute("noticeList");

  if (noticeList == null) {
    try {
      SupportDAO dao = new SupportDAO();
      noticeList = dao.findAll();
    } catch (SQLException e) {
      e.printStackTrace();
    }
  }

  DateTimeFormatter dateFmt = DateTimeFormatter.ofPattern("yyyy-MM-dd HH:mm");
  boolean isAdminView = false;
  Object loginUserObj = session.getAttribute("loginUser");
  if (loginUserObj instanceof com.minecake.dto.Member) {
    com.minecake.dto.Member loginMember = (com.minecake.dto.Member) loginUserObj;
    if ("ADMIN".equalsIgnoreCase(loginMember.getRole())) {
      isAdminView = true;
    }
  }
%>
<!DOCTYPE html>
<html lang="ko">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>공지사항 | Mine Cake</title>
  <link rel="stylesheet" href="<%= ctx %>/css/common.css">
  <link rel="stylesheet" href="<%= ctx %>/css/header.css">
  <link rel="stylesheet" href="<%= ctx %>/css/footer.css">
  <link rel="stylesheet" href="<%= ctx %>/css/support.css">
</head>
<body>
  <jsp:include page="/common/header.jsp" />

  <main class="container notice-wrap">
    <h1 class="section-title">공지사항</h1>
    <p class="notice-sub">Mine Cake의 주요 소식과 안내를 확인해 보세요.</p>
    <nav class="support-tabs" aria-label="고객센터 메뉴">
      <a href="<%= ctx %>/support" class="active" aria-current="page">공지사항</a>
      <a href="<%= ctx %>/support?action=inquiry">1:1 문의</a>
    </nav>
    
    <% if (noticeList == null || noticeList.isEmpty()) { %>
      <div class="notice-empty">등록된 공지사항이 없습니다.</div>
    <% } else { %>
      <ul class="notice-feed">
        <% for (int i = 0; i < noticeList.size(); i++) {
             Notice notice = noticeList.get(i);
             String formattedDate = notice.getCreatedAt() != null
                 ? notice.getCreatedAt().format(dateFmt)
                 : "";
             boolean openByDefault = (i == 0);
        %>
          <li class="notice-row <%= openByDefault ? "is-open" : "" %>">
            <button type="button" class="notice-toggle" aria-expanded="<%= openByDefault %>">
              <span class="notice-left">
                <span class="notice-badge">공지</span>
                <span class="notice-title-text"><%= notice.getTitle() != null ? notice.getTitle() : "" %></span>
              </span>
              <span class="notice-right">
                <span class="notice-date"><%= formattedDate %></span>
                <span class="notice-arrow">▼</span>
              </span>
            </button>

            <div class="notice-panel">
              <div class="notice-body"><%= notice.getContent() != null ? notice.getContent() : "" %></div>

              <% if (isAdminView) { %>
                <div class="notice-admin-actions" style="margin-top: 14px; display: flex; flex-direction: column; gap: 10px;">
                  <form action="<%= ctx %>/support" method="post" style="display: flex; flex-direction: column; gap: 8px; width: 100%;">
                    <input type="hidden" name="action" value="update">
                    <input type="hidden" name="noticeId" value="<%= notice.getNoticeId() %>">
                    <input type="text" name="title" value="<%= notice.getTitle() != null ? notice.getTitle() : "" %>" required style="padding: 8px;">
                    <textarea name="content" rows="3" required style="padding: 8px;"><%= notice.getContent() != null ? notice.getContent() : "" %></textarea>
                    <div style="display: flex; gap: 8px;">
                      <button type="submit">수정 저장</button>
                    </div>
                  </form>

                  <form action="<%= ctx %>/support" method="post" onsubmit="return confirm('이 공지사항을 삭제할까요?');">
                    <input type="hidden" name="action" value="delete">
                    <input type="hidden" name="noticeId" value="<%= notice.getNoticeId() %>">
                    <button type="submit">삭제</button>
                  </form>
                </div>
              <% } %>
            </div>
          </li>
        <% } %>
      </ul>
    <% } %>

    <% if (isAdminView) { %>
      <form action="<%= ctx %>/support" method="post" class="notice-admin-form" style="margin-top: 24px;">
        <input type="hidden" name="action" value="create">
        <div style="margin-bottom: 10px;">
          <input type="text" name="title" placeholder="공지 제목을 입력하세요" required style="width: 100%; padding: 10px;">
        </div>
        <div style="margin-bottom: 10px;">
          <textarea name="content" rows="4" placeholder="공지 내용을 입력하세요" required style="width: 100%; padding: 10px;"></textarea>
        </div>
        <button type="submit">공지 등록</button>
      </form>
    <% } %>
  </main>

  <jsp:include page="/common/footer.jsp" />

  <script>
    document.querySelectorAll('.notice-toggle').forEach(function (btn) {
      btn.addEventListener('click', function () {
        var row = btn.closest('.notice-row');
        var isOpen = row.classList.toggle('is-open');
        btn.setAttribute('aria-expanded', isOpen ? 'true' : 'false');
      });
    });
  </script>
</body>
</html>
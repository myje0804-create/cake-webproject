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
  <link rel="stylesheet" href="<%= ctx %>/css/support.css?v=2">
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

    <% if (isAdminView) { %>
      <%-- 관리자 모드: 새 공지 쓰기 --%>
      <section class="na-card">
        <div class="na-head">
          <h2><span class="na-tag">관리자</span>새 공지 작성</h2>
          <p>등록하면 공지 목록 맨 위에 바로 보여요</p>
        </div>
        <form action="<%= ctx %>/support" method="post" class="na-form">
          <input type="hidden" name="action" value="create">
          <label for="newTitle">제목</label>
          <input type="text" id="newTitle" name="title" placeholder="예) 크리스마스 케이크 예약 마감 안내" maxlength="200" required>
          <label for="newContent">내용</label>
          <textarea id="newContent" name="content" placeholder="고객에게 보여질 공지 내용을 적어 주세요." required></textarea>
          <div class="na-actions"><button type="submit" class="na-btn primary">공지 등록</button></div>
        </form>
      </section>
    <% } %>
    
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
                <span class="notice-title-text"><%= HtmlUtil.escape(notice.getTitle()) %></span>
              </span>
              <span class="notice-right">
                <span class="notice-date"><%= formattedDate %></span>
                <span class="notice-arrow">▼</span>
              </span>
            </button>

            <div class="notice-panel">
              <div class="notice-body"><%= HtmlUtil.escape(notice.getContent()) %></div>

              <% if (isAdminView) { %>
                <%-- 관리자 모드: 이 공지 수정·삭제 --%>
                <div class="na-tools">
                  <button type="button" class="na-btn na-edit-open">수정</button>
                  <form action="<%= ctx %>/support" method="post" class="na-del-form">
                    <input type="hidden" name="action" value="delete">
                    <input type="hidden" name="noticeId" value="<%= notice.getNoticeId() %>">
                    <button type="submit" class="na-btn danger">삭제</button>
                  </form>
                </div>
                <form action="<%= ctx %>/support" method="post" class="na-form na-edit" hidden>
                  <input type="hidden" name="action" value="update">
                  <input type="hidden" name="noticeId" value="<%= notice.getNoticeId() %>">
                  <label for="t<%= notice.getNoticeId() %>">제목</label>
                  <input type="text" id="t<%= notice.getNoticeId() %>" name="title" value="<%= HtmlUtil.escape(notice.getTitle()) %>" maxlength="200" required>
                  <label for="c<%= notice.getNoticeId() %>">내용</label>
                  <textarea id="c<%= notice.getNoticeId() %>" name="content" required><%= HtmlUtil.escape(notice.getContent()) %></textarea>
                  <div class="na-actions">
                    <button type="button" class="na-btn na-edit-cancel">취소</button>
                    <button type="submit" class="na-btn primary">수정 저장</button>
                  </div>
                </form>
              <% } %>
            </div>
          </li>
        <% } %>
      </ul>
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

    // 관리자 모드: [수정] 누르면 수정 칸 열기 / [취소] 닫기 / [삭제] 한 번 더 확인
    document.querySelectorAll('.na-edit-open').forEach(function (btn) {
      btn.addEventListener('click', function () {
        var panel = btn.closest('.notice-panel');
        panel.querySelector('.na-edit').hidden = false;
        btn.closest('.na-tools').hidden = true;
      });
    });
    document.querySelectorAll('.na-edit-cancel').forEach(function (btn) {
      btn.addEventListener('click', function () {
        var panel = btn.closest('.notice-panel');
        panel.querySelector('.na-edit').hidden = true;
        panel.querySelector('.na-tools').hidden = false;
      });
    });
    document.querySelectorAll('.na-del-form').forEach(function (form) {
      form.addEventListener('submit', function (e) {
        if (!confirm('이 공지사항을 삭제할까요? 삭제하면 되돌릴 수 없어요.')) e.preventDefault();
      });
    });
  </script>
</body>
</html>
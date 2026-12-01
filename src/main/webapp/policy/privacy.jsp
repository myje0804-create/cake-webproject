<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<% String ctx = request.getContextPath(); %>
<!DOCTYPE html>
<html lang="ko">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>개인정보 처리방침 | Mine Cake</title>
  <link rel="stylesheet" href="<%= ctx %>/css/common.css">
  <link rel="stylesheet" href="<%= ctx %>/css/header.css">
  <link rel="stylesheet" href="<%= ctx %>/css/footer.css">
  <style>
    .policy-wrap { max-width: 820px; padding-block: 56px; }
    .policy-box { margin-top: 28px; display: flex; flex-direction: column; gap: 24px; line-height: 1.7; }
    .policy-box h2 { font-size: 1.15rem; margin-bottom: 8px; }
    .policy-box p, .policy-box li { color: #444; font-size: 0.96rem; }
    .policy-box ul { padding-left: 20px; display: flex; flex-direction: column; gap: 6px; }
  </style>
</head>
<body>
  <jsp:include page="/common/header.jsp" />

  <main class="container policy-wrap">
    <h1 class="section-title">개인정보 처리방침</h1>
    <p class="section-sub">Mine Cake는 이용자의 개인정보를 소중히 다루며 관련 법령을 준수합니다.</p>

    <div class="policy-box">
      <section>
        <h2>1. 수집하는 개인정보 항목</h2>
        <ul>
          <li>회원가입 및 이용 시: 아이디, 비밀번호, 이름, 연락처, 이메일</li>
          <li>주문 및 문의 시: 주문 내역, 픽업 정보, 1:1 문의 작성 내용</li>
        </ul>
      </section>

      <section>
        <h2>2. 개인정보의 수집 및 이용 목적</h2>
        <ul>
          <li>회원 식별, 계정 관리 및 본인 확인</li>
          <li>케이크·추가상품 주문 접수, 제작 및 픽업 안내</li>
          <li>고객 문의 응대 및 서비스 개선</li>
        </ul>
      </section>

      <section>
        <h2>3. 개인정보의 보유 및 이용 기간</h2>
        <p>회원 탈퇴 시 또는 수집·이용 목적이 달성된 후에는 지체 없이 파기합니다. 단, 관련 법령에 따라 보존이 필요한 경우 해당 기간 동안 보관합니다.</p>
      </section>

      <section>
        <h2>4. 이용자 권리 및 문의처</h2>
        <p>이용자는 언제든지 자신의 개인정보를 조회·수정하거나 회원 탈퇴를 요청할 수 있으며, 관련 문의는 고객센터(02-000-0000) 또는 1:1 문의를 이용해 주세요.</p>
      </section>
    </div>
  </main>

  <jsp:include page="/common/footer.jsp" />
</body>
</html>
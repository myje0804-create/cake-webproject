<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<% String ctx = request.getContextPath(); %>
<!DOCTYPE html>
<html lang="ko">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>이용약관 | Mine Cake</title>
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
    <h1 class="section-title">이용약관</h1>
    <p class="section-sub">Mine Cake 주문 제작 케이크 및 추가상품 서비스 이용약관입니다.</p>

    <div class="policy-box">
      <section>
        <h2>제1조 (목적)</h2>
        <p>본 약관은 Mine Cake(이하 "몰")가 제공하는 온라인 맞춤 케이크 및 추가상품 주문 서비스의 이용 조건과 절차를 규정함을 목적으로 합니다.</p>
      </section>

      <section>
        <h2>제2조 (주문 및 픽업 안내)</h2>
        <ul>
          <li>맞춤 제작 케이크는 원활한 준비를 위해 픽업일 기준 최소 2일 전까지 예약 주문을 권장합니다.</li>
          <li>레터링 문구 글자 수 초과, 사이즈/맛/데코/크림 컬러 옵션 변경에 따라 추가 금액이 발생할 수 있습니다.</li>
          <li>선택하신 픽업 일자와 시간에 맞춰 매장을 방문해 수령해 주시기 바랍니다.</li>
        </ul>
      </section>

      <section>
        <h2>제3조 (주문 변경 및 취소)</h2>
        <ul>
          <li>제작 시작 전(접수 상태)에는 1:1 문의 또는 고객센터를 통해 픽업 시간 및 주문 내용을 문의할 수 있습니다.</li>
          <li>수제 제작 및 신선 식품 특성상 제작이 시작된 이후에는 취소나 변경이 제한될 수 있습니다.</li>
        </ul>
      </section>

      <section>
        <h2>제4조 (보관 및 주의사항)</h2>
        <ul>
          <li>생크림·앙금·생과일 등이 포함된 제품은 수령 후 냉장(0~5℃) 보관하시고 가급적 당일 섭취해 주세요.</li>
          <li>제품별 알레르기 유발 성분 및 영양 정보는 상품 상세 안내를 확인해 주세요.</li>
        </ul>
      </section>
    </div>
  </main>

  <jsp:include page="/common/footer.jsp" />
</body>
</html>
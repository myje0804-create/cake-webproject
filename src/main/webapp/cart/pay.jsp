<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="com.minecake.dto.Member, com.minecake.util.HtmlUtil" %>
<%--
  cart/pay.jsp — 토스페이먼츠 결제창 띄우기 (예지)
  데이터: OrderServlet.place()가 넣어 줌 (clientKey, tossOrderId, amount, orderName)
  흐름: 이 화면 → 토스 결제창(JS SDK) → 성공: /order?action=paySuccess / 실패·닫기: /order?action=payFail
--%>
<%
    String ctx = request.getContextPath();
    String clientKey = (String) request.getAttribute("clientKey");
    if (clientKey == null) {
        response.sendRedirect(ctx + "/order?action=checkout");
        return;
    }
    String tossOrderId = (String) request.getAttribute("tossOrderId");
    int amount = (Integer) request.getAttribute("amount");
    String orderName = (String) request.getAttribute("orderName");
    Member buyer = (Member) request.getAttribute("buyer");
    // 토스가 결제 후 돌아올 주소 (http://localhost:8080/webapp/order?action=...)
    String base = request.getScheme() + "://" + request.getServerName() + ":" + request.getServerPort() + ctx;
%>
<!DOCTYPE html>
<html lang="ko">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>결제하기 | Mine Cake</title>
  <link rel="stylesheet" href="<%= ctx %>/css/common.css">
  <link rel="stylesheet" href="<%= ctx %>/css/header.css">
  <link rel="stylesheet" href="<%= ctx %>/css/footer.css">
  <link rel="stylesheet" href="<%= ctx %>/css/order.css">
  <!-- 토스페이먼츠 결제창 SDK (v2) -->
  <script src="https://js.tosspayments.com/v2/standard"></script>
</head>
<body>
  <jsp:include page="/common/header.jsp" />

  <main class="container order-page">
    <section class="complete-card pay-card">
      <div class="complete-check" aria-hidden="true">💳</div>
      <h1 class="complete-title">토스페이먼츠로 결제해요</h1>
      <p class="complete-sub">결제창이 뜨지 않으면 아래 버튼을 눌러 주세요.</p>

      <dl class="complete-info">
        <dt>주문 상품</dt><dd><%= HtmlUtil.escape(orderName) %></dd>
        <dt>결제 금액</dt><dd class="big"><%= HtmlUtil.won(amount) %>원</dd>
      </dl>

      <button type="button" class="btn btn-orange btn-block" id="tossPayBtn"
              data-key="<%= HtmlUtil.escape(clientKey) %>"
              data-order="<%= HtmlUtil.escape(tossOrderId) %>"
              data-amount="<%= amount %>"
              data-name="<%= HtmlUtil.escape(orderName) %>"
              data-buyer="<%= HtmlUtil.escape(buyer.getName()) %>"
              data-success="<%= HtmlUtil.escape(base + "/order?action=paySuccess") %>"
              data-fail="<%= HtmlUtil.escape(base + "/order?action=payFail") %>">
        <%= HtmlUtil.won(amount) %>원 결제창 열기
      </button>
      <a href="<%= ctx %>/order?action=payFail" class="btn btn-block">결제 취소하고 주문서로</a>
    </section>
  </main>

  <jsp:include page="/common/footer.jsp" />
  <script>
    (function () {
      var btn = document.getElementById('tossPayBtn');
      var d = btn.dataset;

      // 1) 클라이언트 키로 토스 SDK 준비 (비회원 결제 → ANONYMOUS)
      var payment = TossPayments(d.key).payment({ customerKey: TossPayments.ANONYMOUS });

      // 2) 결제창 열기 — 금액·주문번호는 서버가 정해 준 값 그대로 사용
      function openPay() {
        payment.requestPayment({
          method: 'CARD',
          amount: { currency: 'KRW', value: Number(d.amount) },
          orderId: d.order,
          orderName: d.name,
          customerName: d.buyer,
          successUrl: d.success,   // 인증 성공 → 서버가 승인 API 호출
          failUrl: d.fail          // 실패·창 닫기 → 주문서로
        }).catch(function (err) {
          // 사용자가 결제창을 닫은 경우 등
          if (err && err.code === 'USER_CANCEL') return;
          alert((err && err.message) || '결제창을 열지 못했어요.');
        });
      }

      btn.addEventListener('click', openPay);
      openPay();   // 화면이 열리면 결제창 바로 띄우기
    })();
  </script>
</body>
</html>

package com.minecake.controller;

import java.io.IOException;
import java.net.URLEncoder;
import java.sql.SQLException;
import java.time.LocalDate;
import java.time.LocalTime;
import java.util.ArrayList;
import java.util.List;
import java.util.UUID;

import com.minecake.dao.CartDAO;
import com.minecake.dao.OrderDAO;
import com.minecake.dao.ReviewDAO;
import com.minecake.dto.CartItem;
import com.minecake.dto.Member;
import com.minecake.dto.Order;
import com.minecake.util.TossPaymentClient;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

/**
 * OrderServlet — 역할 B (예지)
 *
 * 주소                                  하는 일
 * GET  /order?action=checkout           주문서 (장바구니 확인 + 픽업 일시)             → cart/checkout.jsp
 * POST /order  action=place             주문서 검사 → 결제 대기 정보 저장 → 토스 결제창    → cart/pay.jsp
 * GET  /order?action=paySuccess         토스 결제 인증 성공 → 결제 승인 API → 주문 저장 → 완료 화면
 * GET  /order?action=payFail            결제 취소·실패 → 주문서로 돌아감
 * GET  /order?action=complete&id=12     주문 완료 (주문번호·픽업 일시)                → cart/complete.jsp
 * GET  /order?action=mypage             내 주문 내역 + 제작 상태                      → member/mypage.jsp
 *
 * 규칙
 * - 픽업 날짜: 내일 ~ 30일 뒤 / 픽업 시간: 11:00 ~ 19:00 (1시간 단위)
 * - 금액은 서버에서 장바구니로 다시 계산 (화면에서 보낸 금액은 안 씀)
 * - 주문하기를 두 번 눌러도 한 번만 저장 (주문서마다 1회용 번호 orderToken)
 * - 결제는 토스페이먼츠 테스트 결제 (실제 돈 안 나감). 승인 금액은 서버가 기억한 금액만 사용
 */
@WebServlet("/order")
public class OrderServlet extends HttpServlet {

    public static final int OPEN_HOUR = 11;     // 첫 픽업 시간
    public static final int CLOSE_HOUR = 19;    // 마지막 픽업 시간
    public static final int MAX_DAYS = 30;      // 며칠 뒤까지 예약 가능

    /** 토스 결제창에 다녀오는 동안 세션에 보관하는 "결제 대기 주문" */
    static class PendingPayment implements java.io.Serializable {
        private static final long serialVersionUID = 1L;
        final String tossOrderId;    // 토스에 보내는 주문번호 (결제 1건마다 새로)
        final int amount;            // 서버가 계산한 결제 금액 → 승인할 때 이 값만 믿음
        final LocalDate pickupDate;
        final LocalTime pickupTime;
        PendingPayment(int amount, LocalDate pickupDate, LocalTime pickupTime) {
            this.tossOrderId = "MINECAKE-" + UUID.randomUUID().toString().replace("-", "");
            this.amount = amount;
            this.pickupDate = pickupDate;
            this.pickupTime = pickupTime;
        }
    }

    private final TossPaymentClient toss = new TossPaymentClient();

    private final OrderDAO orderDAO = new OrderDAO();
    private final CartDAO cartDAO = new CartDAO();
    private final ReviewDAO reviewDAO = new ReviewDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");
        String action = req.getParameter("action");
        if (action == null) action = "checkout";

        Member user = loginUser(req);
        if (user == null) {
            String back = "mypage".equals(action) ? "/order?action=mypage" : "/cart";
            redirectToLogin(req, resp, back);
            return;
        }

        try {
            switch (action) {
                case "complete":   complete(req, resp, user);   break;
                case "paySuccess": paySuccess(req, resp, user); break;
                case "payFail":    payFail(req, resp);          break;
                case "mypage":   mypage(req, resp, user);   break;
                default:         checkout(req, resp, user); break;
            }
        } catch (SQLException e) {
            throw new ServletException("주문 정보를 불러오지 못했어요.", e);
        }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");
        Member user = loginUser(req);
        if (user == null) {
            redirectToLogin(req, resp, "/cart");
            return;
        }
        if (!"place".equals(req.getParameter("action"))) {
            resp.sendError(HttpServletResponse.SC_BAD_REQUEST, "알 수 없는 요청이에요.");
            return;
        }
        try {
            place(req, resp, user);
        } catch (SQLException e) {
            throw new ServletException("주문서를 처리하지 못했어요. 잠시 후 다시 시도해 주세요.", e);
        }
    }

    // ---------------- ① 주문서 ----------------
    private void checkout(HttpServletRequest req, HttpServletResponse resp, Member user)
            throws ServletException, IOException, SQLException {
        List<CartItem> items = cartDAO.findByMember(user.getMemberId());
        if (items.isEmpty()) {
            resp.sendRedirect(req.getContextPath() + "/cart?msg=empty");
            return;
        }
        int total = 0;
        for (CartItem item : items) total += item.getLineTotal();

        // 두 번 주문 방지용 1회용 번호
        String token = UUID.randomUUID().toString();
        req.getSession().setAttribute("orderToken", token);

        LocalDate tomorrow = LocalDate.now().plusDays(1);
        req.setAttribute("cartItems", items);
        req.setAttribute("cartTotal", total);
        req.setAttribute("orderToken", token);
        req.setAttribute("minDate", tomorrow.toString());
        req.setAttribute("maxDate", LocalDate.now().plusDays(MAX_DAYS).toString());
        req.setAttribute("pickupTimes", pickupTimes());
        req.setAttribute("pgReady", toss.isConfigured());
        req.setAttribute("buyer", user);
        req.setAttribute("error", req.getParameter("error"));
        req.getRequestDispatcher("/cart/checkout.jsp").forward(req, resp);
    }

    // ---------------- ② 주문서 검사 → 토스 결제창 ----------------
    private void place(HttpServletRequest req, HttpServletResponse resp, Member user)
            throws ServletException, IOException, SQLException {
        String ctx = req.getContextPath();
        HttpSession session = req.getSession();

        // 1회용 번호 확인 → 같은 주문서로 두 번 들어오면 두 번째는 무시
        String token = req.getParameter("orderToken");
        Object saved = session.getAttribute("orderToken");
        if (token == null || saved == null || !token.equals(saved)) {
            resp.sendRedirect(ctx + "/order?action=mypage&msg=already");
            return;
        }

        // 입력값 검사
        LocalDate date = parseDate(req.getParameter("pickupDate"));
        LocalTime time = parseTime(req.getParameter("pickupTime"));
        String error = null;
        if (date == null || date.isBefore(LocalDate.now().plusDays(1)) || date.isAfter(LocalDate.now().plusDays(MAX_DAYS))) {
            error = "date";
        } else if (time == null || time.getMinute() != 0 || time.getHour() < OPEN_HOUR || time.getHour() > CLOSE_HOUR) {
            error = "time";
        } else if (req.getParameter("agree") == null) {
            error = "agree";
        } else if (!toss.isConfigured()) {
            error = "pgconfig";
        }
        if (error != null) {
            resp.sendRedirect(ctx + "/order?action=checkout&error=" + error);
            return;
        }

        // 결제 금액은 서버가 장바구니로 다시 계산 (화면 금액은 안 씀)
        List<CartItem> items = cartDAO.findByMember(user.getMemberId());
        if (items.isEmpty()) {
            resp.sendRedirect(ctx + "/cart?msg=empty");
            return;
        }
        int total = cartTotal(items);
        String orderName = items.get(0).getProductName() + (items.size() > 1 ? " 외 " + (items.size() - 1) + "건" : "");

        // 결제 대기 주문을 세션에 보관 → 토스 결제창에 다녀온 뒤 이 정보로 승인·저장
        session.removeAttribute("orderToken");   // 이 주문서는 다시 못 씀
        PendingPayment pending = new PendingPayment(total, date, time);
        session.setAttribute("pendingPay", pending);

        req.setAttribute("clientKey", toss.getClientKey());
        req.setAttribute("tossOrderId", pending.tossOrderId);
        req.setAttribute("amount", total);
        req.setAttribute("orderName", orderName.length() > 90 ? orderName.substring(0, 90) : orderName);
        req.setAttribute("buyer", user);
        req.getRequestDispatcher("/cart/pay.jsp").forward(req, resp);
    }

    // ---------------- ②-1 토스 결제 인증 성공 → 승인 → 주문 저장 ----------------
    private void paySuccess(HttpServletRequest req, HttpServletResponse resp, Member user)
            throws IOException, SQLException {
        String ctx = req.getContextPath();
        HttpSession session = req.getSession();
        String paymentKey = req.getParameter("paymentKey");
        String orderId = req.getParameter("orderId");
        int amount = toInt(req.getParameter("amount"));

        // 1) 결제 대기 주문 꺼내고 바로 지움 → 새로고침·두 번 요청해도 한 번만 처리
        PendingPayment pending = (PendingPayment) session.getAttribute("pendingPay");
        session.removeAttribute("pendingPay");
        if (pending == null) {
            resp.sendRedirect(ctx + "/order?action=mypage&msg=already");
            return;
        }

        // 2) 돌아온 값이 우리가 보낸 주문번호·금액과 같은지 확인 (주소창에서 금액을 바꿔도 안 통함)
        if (paymentKey == null || paymentKey.isBlank() || paymentKey.length() > 200
                || !pending.tossOrderId.equals(orderId) || pending.amount != amount) {
            resp.sendRedirect(ctx + "/order?action=checkout&error=paymismatch");
            return;
        }

        // 3) 결제창에 다녀오는 사이 장바구니가 바뀌었으면 승인하지 않음 (승인 전이라 돈이 안 나감)
        if (cartTotal(cartDAO.findByMember(user.getMemberId())) != pending.amount) {
            resp.sendRedirect(ctx + "/order?action=checkout&error=cartchanged");
            return;
        }

        // 4) 토스 결제 승인 API 호출 → 이때 결제가 최종 완료됨
        TossPaymentClient.Result result = toss.confirm(paymentKey, orderId, pending.amount);
        if (!result.ok) {
            resp.sendRedirect(ctx + "/order?action=checkout&error=payconfirm");
            return;
        }

        // 5) 주문 저장 (트랜잭션) — 저장이 실패하면 결제를 취소해서 돈만 나가는 일이 없게
        int newOrderId;
        try {
            newOrderId = orderDAO.placeOrder(user.getMemberId(), pending.pickupDate, pending.pickupTime);
        } catch (SQLException e) {
            toss.cancel(paymentKey, "주문 저장 실패");
            throw e;
        }
        if (newOrderId < 0) {
            toss.cancel(paymentKey, "장바구니가 비어 주문 저장 불가");
            resp.sendRedirect(ctx + "/cart?msg=empty");
            return;
        }

        session.setAttribute("cartCount", 0);
        String method = result.method == null ? "" : " · " + result.method;
        session.setAttribute("lastPay_" + newOrderId, "토스페이먼츠" + method);   // 완료 화면에 보여줄 결제 수단
        resp.sendRedirect(ctx + "/order?action=complete&id=" + newOrderId);   // 새로고침해도 다시 결제되지 않게 redirect
    }

    // ---------------- ②-2 결제창을 닫았거나 실패 ----------------
    private void payFail(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        req.getSession().removeAttribute("pendingPay");
        resp.sendRedirect(req.getContextPath() + "/order?action=checkout&error=payfail");
    }

    // ---------------- ③ 주문 완료 ----------------
    private void complete(HttpServletRequest req, HttpServletResponse resp, Member user)
            throws ServletException, IOException, SQLException {
        int id = toInt(req.getParameter("id"));
        Order order = orderDAO.findById(id, user.getMemberId());
        if (order == null) {
            resp.sendRedirect(req.getContextPath() + "/order?action=mypage");
            return;
        }
        req.setAttribute("order", order);
        req.setAttribute("payLabel", req.getSession().getAttribute("lastPay_" + id));
        req.getRequestDispatcher("/cart/complete.jsp").forward(req, resp);
    }

    // ---------------- ④ 마이페이지 ----------------
    private void mypage(HttpServletRequest req, HttpServletResponse resp, Member user)
            throws ServletException, IOException, SQLException {
        req.setAttribute("orders", orderDAO.findByMember(user.getMemberId()));
        req.setAttribute("member", user);
        req.setAttribute("reviewedKeys", reviewDAO.findReviewedKeys(user.getMemberId()));   // 후기 쓴 "주문:상품"
        req.setAttribute("msg", req.getParameter("msg"));
        req.getRequestDispatcher("/member/mypage.jsp").forward(req, resp);
    }

    // ---------------- 도우미 ----------------
    private int cartTotal(List<CartItem> items) {
        int total = 0;
        for (CartItem item : items) total += item.getLineTotal();
        return total;
    }

    private List<String> pickupTimes() {
        List<String> list = new ArrayList<>();
        for (int h = OPEN_HOUR; h <= CLOSE_HOUR; h++) list.add(String.format("%02d:00", h));
        return list;
    }

    private LocalDate parseDate(String s) {
        try { return LocalDate.parse(s.trim()); } catch (Exception e) { return null; }
    }

    private LocalTime parseTime(String s) {
        try { return LocalTime.parse(s.trim()); } catch (Exception e) { return null; }
    }

    private int toInt(String s) {
        try { return Integer.parseInt(s.trim()); } catch (Exception e) { return -1; }
    }

    private Member loginUser(HttpServletRequest req) {
        HttpSession session = req.getSession(false);
        return session == null ? null : (Member) session.getAttribute("loginUser");
    }

    private void redirectToLogin(HttpServletRequest req, HttpServletResponse resp, String back) throws IOException {
        String ctx = req.getContextPath();
        resp.sendRedirect(ctx + "/member/login.jsp?need=1&returnUrl=" + URLEncoder.encode(ctx + back, "UTF-8"));
    }
}

package com.minecake.util;

import java.io.IOException;
import java.net.URI;
import java.net.URLEncoder;
import java.net.http.HttpClient;
import java.net.http.HttpRequest;
import java.net.http.HttpResponse;
import java.nio.charset.StandardCharsets;
import java.time.Duration;
import java.util.Base64;
import java.util.regex.Matcher;
import java.util.regex.Pattern;

/**
 * TossPaymentClient — 토스페이먼츠 결제 승인 (예지)
 *
 * 결제 흐름 (토스페이먼츠 "결제창" 방식)
 *   1) 브라우저: 토스 결제창(JS SDK)에서 카드 인증 → 우리 successUrl로 paymentKey·orderId·amount를 들고 돌아옴
 *   2) 서버(여기): 그 값으로 토스 "결제 승인 API"를 호출해야 결제가 최종 완료됨 (승인 안 하면 돈이 안 나감)
 *
 * 키는 코드에 쓰지 않고 환경변수로 받음 (깃허브에 올라가지 않게)
 *   setx TOSS_CLIENT_KEY "test_ck_..."   (화면 JS에서 쓰는 키 — 공개돼도 됨)
 *   setx TOSS_SECRET_KEY "test_sk_..."   (서버에서만 쓰는 키 — 절대 공개 금지)
 * 과제용이라 테스트 키(test_ck_ / test_sk_)만 허용 → 실제 돈이 나가지 않음
 */
public class TossPaymentClient {

    private static final String CONFIRM_URL = "https://api.tosspayments.com/v1/payments/confirm";
    private static final String CANCEL_URL = "https://api.tosspayments.com/v1/payments/%s/cancel";

    private final String clientKey = System.getenv("TOSS_CLIENT_KEY");
    private final String secretKey = System.getenv("TOSS_SECRET_KEY");

    private final HttpClient http = HttpClient.newBuilder()
            .connectTimeout(Duration.ofSeconds(5))
            .build();

    /** 승인 결과 */
    public static class Result {
        public final boolean ok;
        public final String method;    // 결제 수단 (예: 카드, 간편결제)
        public final String message;   // 실패 이유
        Result(boolean ok, String method, String message) {
            this.ok = ok; this.method = method; this.message = message;
        }
    }

    /** 테스트 키가 둘 다 있어야 결제 가능 */
    public boolean isConfigured() {
        return clientKey != null && clientKey.startsWith("test_ck_")
            && secretKey != null && secretKey.startsWith("test_sk_");
    }

    /** 화면(JS)에 넘겨 줄 클라이언트 키 */
    public String getClientKey() {
        return clientKey;
    }

    /**
     * 결제 승인 요청 — 토스가 돌려준 값이 우리 주문과 똑같은지까지 확인
     * @param amount 서버가 기억해 둔 금액 (브라우저가 보낸 금액이 아님)
     */
    public Result confirm(String paymentKey, String orderId, int amount) {
        String body = "{\"paymentKey\":\"" + json(paymentKey) + "\","
                    + "\"orderId\":\"" + json(orderId) + "\","
                    + "\"amount\":" + amount + "}";
        HttpRequest request = HttpRequest.newBuilder(URI.create(CONFIRM_URL))
                .timeout(Duration.ofSeconds(15))
                .header("Authorization", basicAuth())
                .header("Content-Type", "application/json")
                .header("Idempotency-Key", orderId)   // 같은 승인 요청을 두 번 보내도 한 번만 처리
                .POST(HttpRequest.BodyPublishers.ofString(body, StandardCharsets.UTF_8))
                .build();
        try {
            HttpResponse<String> resp = http.send(request, HttpResponse.BodyHandlers.ofString(StandardCharsets.UTF_8));
            String res = resp.body();
            if (resp.statusCode() != 200) {
                String msg = text(res, "message");
                return new Result(false, null, msg != null ? msg : "결제 승인이 거절되었어요. (HTTP " + resp.statusCode() + ")");
            }
            // 토스 응답이 우리 주문과 같은지 확인 (주문번호·결제키·금액·상태)
            boolean same = orderId.equals(text(res, "orderId"))
                        && paymentKey.equals(text(res, "paymentKey"))
                        && String.valueOf(amount).equals(number(res, "totalAmount"))
                        && "DONE".equals(text(res, "status"));
            if (!same) {
                return new Result(false, null, "승인 결과가 주문과 일치하지 않아요.");
            }
            return new Result(true, text(res, "method"), null);
        } catch (InterruptedException e) {
            Thread.currentThread().interrupt();
            return new Result(false, null, "결제 승인 확인이 중단되었어요.");
        } catch (IOException e) {
            return new Result(false, null, "토스페이먼츠 서버에 연결하지 못했어요.");
        }
    }

    /** 승인은 됐는데 주문 저장이 실패했을 때 결제를 되돌림 */
    public void cancel(String paymentKey, String reason) {
        try {
            String url = String.format(CANCEL_URL, URLEncoder.encode(paymentKey, StandardCharsets.UTF_8));
            HttpRequest request = HttpRequest.newBuilder(URI.create(url))
                    .timeout(Duration.ofSeconds(15))
                    .header("Authorization", basicAuth())
                    .header("Content-Type", "application/json")
                    .POST(HttpRequest.BodyPublishers.ofString("{\"cancelReason\":\"" + json(reason) + "\"}", StandardCharsets.UTF_8))
                    .build();
            http.send(request, HttpResponse.BodyHandlers.ofString(StandardCharsets.UTF_8));
        } catch (Exception e) {
            e.printStackTrace();   // 취소 실패는 토스 개발자센터 결제내역에서 직접 확인
        }
    }

    // ---------------- 도우미 ----------------

    /** 시크릿 키 + ":" 를 Base64로 → Basic 인증 */
    private String basicAuth() {
        return "Basic " + Base64.getEncoder().encodeToString((secretKey + ":").getBytes(StandardCharsets.UTF_8));
    }

    /** JSON 문자열 값 꺼내기: "key":"value" (응답의 맨 바깥 값이 먼저 나옴) */
    private static String text(String json, String key) {
        Matcher m = Pattern.compile("\"" + key + "\"\\s*:\\s*\"((?:[^\"\\\\]|\\\\.)*)\"").matcher(json);
        return m.find() ? unescape(m.group(1)) : null;
    }

    /** JSON 숫자 값 꺼내기: "key":123 */
    private static String number(String json, String key) {
        Matcher m = Pattern.compile("\"" + key + "\"\\s*:\\s*(-?\\d+)").matcher(json);
        return m.find() ? m.group(1) : null;
    }

    /** \\uXXXX 같은 이스케이프를 원래 글자로 */
    private static String unescape(String s) {
        StringBuilder sb = new StringBuilder();
        for (int i = 0; i < s.length(); i++) {
            char c = s.charAt(i);
            if (c == '\\' && i + 1 < s.length()) {
                char n = s.charAt(++i);
                if (n == 'u' && i + 4 < s.length()) {
                    sb.append((char) Integer.parseInt(s.substring(i + 1, i + 5), 16));
                    i += 4;
                } else {
                    sb.append(n == 'n' ? '\n' : n);
                }
            } else {
                sb.append(c);
            }
        }
        return sb.toString();
    }

    /** JSON에 넣을 문자열의 " 와 \ 처리 */
    private static String json(String s) {
        return s == null ? "" : s.replace("\\", "\\\\").replace("\"", "\\\"");
    }
}

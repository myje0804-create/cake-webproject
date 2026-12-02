package com.minecake.controller;

import java.io.IOException;
import java.net.URI;
import java.net.URLEncoder;
import java.net.http.HttpClient;
import java.net.http.HttpRequest;
import java.net.http.HttpResponse;
import java.nio.charset.StandardCharsets;
import java.security.SecureRandom;
import java.sql.SQLException;
import java.time.Duration;
import java.util.Base64;
import java.util.regex.Matcher;
import java.util.regex.Pattern;

import com.minecake.dao.MemberDAO;
import com.minecake.dto.Member;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

/**
 * GoogleAuthServlet — 구글 소셜 로그인 · 회원가입 (예지)
 *
 * GET /auth/google            → 구글 로그인 화면으로 보냄
 * GET /auth/google/callback   ← 구글이 돌려보냄 (code)
 *     → 구글에서 이름·이메일 받아오기
 *     → 처음 온 사람이면 자동 회원가입 (아이디: g_구글번호, 비밀번호: 아무도 모르는 랜덤 값)
 *     → 로그인 (세션 loginUser) → 원래 가려던 곳으로
 *
 * 🔐 클라이언트 ID·보안 비밀번호는 코드에 쓰지 않고 환경변수에서만 읽음 (깃허브에 올라가면 안 됨!)
 *    setx GOOGLE_CLIENT_ID "..."   /   setx GOOGLE_CLIENT_SECRET "..."   → 톰캣 재시작
 * 구글 콘솔 "승인된 리디렉션 URI": http://localhost:8080/webapp/auth/google/callback
 */
@WebServlet({"/auth/google", "/auth/google/callback"})
public class GoogleAuthServlet extends HttpServlet {

    private static final String AUTH_URL = "https://accounts.google.com/o/oauth2/v2/auth";
    private static final String TOKEN_URL = "https://oauth2.googleapis.com/token";
    private static final String USERINFO_URL = "https://openidconnect.googleapis.com/v1/userinfo";

    private final String clientId = System.getenv("GOOGLE_CLIENT_ID");
    private final String clientSecret = System.getenv("GOOGLE_CLIENT_SECRET");
    private final MemberDAO memberDAO = new MemberDAO();
    private final HttpClient http = HttpClient.newBuilder().connectTimeout(Duration.ofSeconds(10)).build();
    private final SecureRandom random = new SecureRandom();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String ctx = req.getContextPath();
        if (clientId == null || clientId.isBlank() || clientSecret == null || clientSecret.isBlank()) {
            resp.sendRedirect(ctx + "/member/login.jsp?social=config");
            return;
        }
        if (req.getServletPath().endsWith("/callback")) {
            callback(req, resp);
        } else {
            start(req, resp);
        }
    }

    /** 1단계: 구글 로그인 화면으로 보내기 */
    private void start(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        HttpSession session = req.getSession();
        String state = randomText(24);   // 다른 사이트가 끼어드는 것 막기 (돌아왔을 때 같은 값인지 확인)
        session.setAttribute("googleState", state);
        session.setAttribute("googleReturnUrl", req.getParameter("returnUrl"));

        String url = AUTH_URL
                + "?client_id=" + enc(clientId)
                + "&redirect_uri=" + enc(redirectUri(req))
                + "&response_type=code"
                + "&scope=" + enc("openid email profile")
                + "&state=" + enc(state)
                + "&prompt=select_account";
        resp.sendRedirect(url);
    }

    /** 2단계: 구글이 돌려보낸 code로 사용자 정보 받아서 로그인 */
    private void callback(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String ctx = req.getContextPath();
        HttpSession session = req.getSession();
        String expected = (String) session.getAttribute("googleState");
        String returnUrl = (String) session.getAttribute("googleReturnUrl");
        session.removeAttribute("googleState");
        session.removeAttribute("googleReturnUrl");

        String code = req.getParameter("code");
        if (req.getParameter("error") != null || code == null) {   // 사용자가 취소함
            resp.sendRedirect(ctx + "/member/login.jsp?social=cancel");
            return;
        }
        if (expected == null || !expected.equals(req.getParameter("state"))) {
            resp.sendRedirect(ctx + "/member/login.jsp?social=fail");
            return;
        }

        try {
            // code → access token
            String form = "code=" + enc(code)
                    + "&client_id=" + enc(clientId)
                    + "&client_secret=" + enc(clientSecret)
                    + "&redirect_uri=" + enc(redirectUri(req))
                    + "&grant_type=authorization_code";
            HttpResponse<String> tokenResp = http.send(HttpRequest.newBuilder(URI.create(TOKEN_URL))
                    .timeout(Duration.ofSeconds(15))
                    .header("Content-Type", "application/x-www-form-urlencoded")
                    .POST(HttpRequest.BodyPublishers.ofString(form)).build(),
                    HttpResponse.BodyHandlers.ofString(StandardCharsets.UTF_8));
            String accessToken = jsonValue(tokenResp.body(), "access_token");
            if (tokenResp.statusCode() != 200 || accessToken == null) {
                throw new IOException("구글 토큰 받기 실패: " + tokenResp.statusCode());
            }

            // access token → 이름·이메일
            HttpResponse<String> infoResp = http.send(HttpRequest.newBuilder(URI.create(USERINFO_URL))
                    .timeout(Duration.ofSeconds(15))
                    .header("Authorization", "Bearer " + accessToken).GET().build(),
                    HttpResponse.BodyHandlers.ofString(StandardCharsets.UTF_8));
            String body = infoResp.body();
            String sub = jsonValue(body, "sub");          // 구글 계정 고유 번호 (바뀌지 않음)
            String email = jsonValue(body, "email");
            String name = jsonValue(body, "name");
            if (infoResp.statusCode() != 200 || sub == null) {
                throw new IOException("구글 사용자 정보 받기 실패: " + infoResp.statusCode());
            }

            String loginId = "g_" + sub;
            Member member = memberDAO.findByLoginId(loginId);
            boolean firstTime = (member == null);
            if (firstTime) {   // 처음 온 사람 → 자동 회원가입
                Member m = new Member();
                m.setLoginId(loginId.length() > 30 ? loginId.substring(0, 30) : loginId);
                m.setName(shorten(name == null || name.isBlank() ? "구글회원" : name, 30));
                m.setEmail(email == null ? null : shorten(email, 100));
                m.setPhone(null);
                memberDAO.insert(m, randomText(32));   // 구글 회원은 비밀번호로 로그인하지 않음
                member = memberDAO.findByLoginId(m.getLoginId());
            }

            session.setAttribute("loginUser", member);
            if ("ADMIN".equals(member.getRole())) {
                resp.sendRedirect(ctx + "/admin/dashboard.jsp");
            } else if (firstTime) {
                resp.sendRedirect(ctx + "/order?action=mypage&msg=welcome");
            } else {
                resp.sendRedirect(safeReturnUrl(ctx, returnUrl));
            }
        } catch (SQLException | IOException | InterruptedException e) {
            e.printStackTrace();
            resp.sendRedirect(ctx + "/member/login.jsp?social=fail");
        }
    }

    /** 구글 콘솔에 등록한 주소와 똑같아야 함: http://localhost:8080/webapp/auth/google/callback */
    private String redirectUri(HttpServletRequest req) {
        String scheme = req.getScheme();
        int port = req.getServerPort();
        boolean defaultPort = ("http".equals(scheme) && port == 80) || ("https".equals(scheme) && port == 443);
        return scheme + "://" + req.getServerName() + (defaultPort ? "" : ":" + port)
                + req.getContextPath() + "/auth/google/callback";
    }

    private String safeReturnUrl(String ctx, String returnUrl) {
        if (returnUrl != null && returnUrl.startsWith(ctx + "/") && !returnUrl.startsWith("//")) return returnUrl;
        return ctx + "/";
    }

    /** {"key":"value"} 에서 문자열 값 꺼내기 (\\uXXXX 한글도 풀어 줌) */
    private static String jsonValue(String json, String key) {
        if (json == null) return null;
        Matcher m = Pattern.compile("\"" + Pattern.quote(key) + "\"\\s*:\\s*\"((?:[^\"\\\\]|\\\\.)*)\"").matcher(json);
        if (!m.find()) return null;
        String raw = m.group(1);
        StringBuilder out = new StringBuilder();
        for (int i = 0; i < raw.length(); i++) {
            char c = raw.charAt(i);
            if (c == '\\' && i + 1 < raw.length()) {
                char n = raw.charAt(++i);
                switch (n) {
                    case 'u':
                        if (i + 4 < raw.length()) { out.append((char) Integer.parseInt(raw.substring(i + 1, i + 5), 16)); i += 4; }
                        break;
                    case 'n': out.append('\n'); break;
                    case 't': out.append('\t'); break;
                    default: out.append(n);
                }
            } else {
                out.append(c);
            }
        }
        return out.toString();
    }

    private String randomText(int bytes) {
        byte[] b = new byte[bytes];
        random.nextBytes(b);
        return Base64.getUrlEncoder().withoutPadding().encodeToString(b);
    }

    private static String shorten(String s, int max) {
        return s.length() > max ? s.substring(0, max) : s;
    }

    private static String enc(String s) {
        return URLEncoder.encode(s, StandardCharsets.UTF_8);
    }
}

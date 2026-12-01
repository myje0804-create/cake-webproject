package com.minecake.controller;

import java.io.File;
import java.io.IOException;
import java.util.Base64;

import com.minecake.ai.CloudflareImageClient;
import com.minecake.dao.ProductDAO;
import com.minecake.dto.Product;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

/**
 * AiLetteringServlet — AI 레터링 미리보기 (예지)
 *
 * POST /ai/lettering   productId, lettering, color(크림 색), deco(테두리),
 *                      photo(브라우저가 512px 아래로 줄인 사진, data:image/jpeg;base64,... — 없으면 서버 사진 파일 사용)
 *   → 케이크 사진 + 영어 지시문을 Cloudflare 이미지 AI에 보내고
 *   ← JSON { "ok": true, "image": "data:image/png;base64,..." }
 *      또는 { "ok": false, "message": "..." }
 *
 * 무료 사용량을 아끼려고 한 사람(세션)당 10초에 한 번만 요청 가능
 */
@WebServlet("/ai/lettering")
public class AiLetteringServlet extends HttpServlet {

    private static final long COOLDOWN_MS = 10_000;
    private static final int MAX_LETTERING = 20;

    private final CloudflareImageClient client = new CloudflareImageClient();
    private final ProductDAO productDAO = new ProductDAO();

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");
        resp.setContentType("application/json; charset=UTF-8");

        if (!client.isConfigured()) {
            fail(resp, 503, "AI 이미지 기능이 아직 설정되지 않았어요. (CF_ACCOUNT_ID, CF_API_TOKEN 환경변수 필요)");
            return;
        }

        String lettering = trim(req.getParameter("lettering"));
        if (lettering.isEmpty()) {
            fail(resp, 400, "레터링 문구를 먼저 입력해 주세요.");
            return;
        }
        if (lettering.length() > MAX_LETTERING) lettering = lettering.substring(0, MAX_LETTERING);

        // 너무 자주 누르지 않게 (무료 사용량 보호)
        HttpSession session = req.getSession();
        Long last = (Long) session.getAttribute("aiLetteringAt");
        long now = System.currentTimeMillis();
        if (last != null && now - last < COOLDOWN_MS) {
            long wait = (COOLDOWN_MS - (now - last) + 999) / 1000;
            fail(resp, 429, wait + "초 뒤에 다시 시도해 주세요.");
            return;
        }

        int productId;
        try { productId = Integer.parseInt(trim(req.getParameter("productId"))); }
        catch (NumberFormatException e) { fail(resp, 400, "상품 번호가 올바르지 않아요."); return; }

        // 브라우저가 보낸 사진 (상품 사진 중 WebP 파일은 자바가 못 읽어서 브라우저가 JPEG로 바꿔 보냄)
        byte[] photoBytes = null;
        String photoParam = trim(req.getParameter("photo"));
        if (photoParam.startsWith("data:image/") && photoParam.contains(",")) {
            if (photoParam.length() > 2_000_000) { fail(resp, 413, "사진이 너무 커요."); return; }
            try { photoBytes = Base64.getDecoder().decode(photoParam.substring(photoParam.indexOf(',') + 1)); }
            catch (IllegalArgumentException e) { fail(resp, 400, "사진 데이터가 올바르지 않아요."); return; }
        }

        try {
            if (photoBytes != null) {
                session.setAttribute("aiLetteringAt", now);
                // guided=1: 브라우저가 사진 위에 문구를 미리 정확히 써서 보냄 → AI는 글씨를 "꾸미기"만 (한글 안 깨짐)
                boolean guided = "1".equals(req.getParameter("guided"));
                String color = trim(req.getParameter("color")), deco = trim(req.getParameter("deco"));
                String prompt = guided ? buildGuidedPrompt(color, deco) : buildPrompt(lettering, color, deco);
                String base64 = client.editImage(photoBytes, prompt);
                resp.getWriter().write("{\"ok\":true,\"image\":\"data:image/png;base64," + base64 + "\"}");
                return;
            }

            Product product = productDAO.findById(productId);
            if (product == null || product.getImageUrl() == null) {
                fail(resp, 404, "케이크 사진을 찾을 수 없어요.");
                return;
            }
            String realPath = getServletContext().getRealPath(product.getImageUrl());
            File photo = realPath == null ? null : new File(realPath);
            if (photo == null || !photo.isFile()) {
                fail(resp, 404, "케이크 사진 파일이 없어요.");
                return;
            }

            session.setAttribute("aiLetteringAt", now);
            String prompt = buildPrompt(lettering, trim(req.getParameter("color")), trim(req.getParameter("deco")));
            String base64 = client.editImage(photo, prompt);

            resp.getWriter().write("{\"ok\":true,\"image\":\"data:image/png;base64," + base64 + "\"}");
        } catch (Exception e) {
            e.printStackTrace();
            fail(resp, 502, "AI 이미지를 만들지 못했어요. 잠시 뒤 다시 시도해 주세요. (" + e.getMessage() + ")");
        }
    }

    /** 고객이 고른 옵션 → 이미지 AI용 영어 지시문 */
    static String buildPrompt(String lettering, String color, String deco) {
        StringBuilder p = new StringBuilder();
        p.append("Edit image 0, a real photo of a custom cake from a bakery. ")
         .append("Keep the same cake, shape, decorations, background, lighting and camera angle. ");

        String cream = creamColor(color);
        if (cream != null) {
            p.append("Make the frosting color ").append(cream).append(". ");
        }
        String border = border(deco);
        if (border != null) {
            p.append("Add ").append(border).append(" along the top edge of the cake. ");
        }
        p.append("Write the lettering text \"").append(lettering.replace("\"", "'"))
         .append("\" on the top of the cake, piped neatly with dark chocolate icing, centered, large and clearly legible, ")
         .append("spelled exactly as given. ")
         .append("Do not add any other words. Photorealistic, high quality food photography.");
        return p.toString();
    }

    /**
     * 한글용 지시문: 글자는 이미 사진 위에 정확히 써 있음 → 모양(획)은 그대로 두고 크림 레터링처럼만 바꾸게 함
     * (이미지 AI는 한글 글자를 새로 쓰면 깨지지만, 있는 글자를 따라 꾸미는 건 잘함)
     */
    static String buildGuidedPrompt(String color, String deco) {
        StringBuilder p = new StringBuilder();
        p.append("Edit image 0, a real photo of a custom bakery cake. ")
         .append("The lettering on top of the cake is already written in the correct place. ")
         .append("Re-render that lettering as real piped dark chocolate icing on the cake surface, with a slightly raised glossy texture. ")
         .append("Keep every character exactly the same shape, stroke order, spacing and position. Do not change, add or remove any letters. ")
         .append("Keep the same cake, decorations, background, lighting and camera angle. ");
        String cream = creamColor(color);
        if (cream != null) p.append("Make the frosting color ").append(cream).append(". ");
        String border = border(deco);
        if (border != null) p.append("Add ").append(border).append(" along the top edge of the cake. ");
        p.append("Photorealistic, high quality food photography.");
        return p.toString();
    }

    private static String creamColor(String color) {
        if (color.contains("핑크")) return "soft pastel pink";
        if (color.contains("민트")) return "soft pastel mint green";
        if (color.contains("화이트")) return "clean ivory white";
        return null;
    }

    private static String border(String deco) {
        if (deco.contains("구슬")) return "a dotted pearl bead piping border";
        if (deco.contains("조개")) return "a classic shell piping border";
        if (deco.contains("하트")) return "small piped heart decorations";
        return null;
    }

    private static String trim(String s) {
        return s == null ? "" : s.trim();
    }

    private static void fail(HttpServletResponse resp, int status, String message) throws IOException {
        resp.setStatus(status);
        resp.getWriter().write("{\"ok\":false,\"message\":\"" + jsonEscape(message) + "\"}");
    }

    private static String jsonEscape(String s) {
        if (s == null) return "";
        StringBuilder b = new StringBuilder();
        for (char c : s.toCharArray()) {
            switch (c) {
                case '"':  b.append("\\\""); break;
                case '\\': b.append("\\\\"); break;
                case '\n': b.append("\\n"); break;
                case '\r': b.append("\\r"); break;
                case '\t': b.append("\\t"); break;
                default:
                    if (c < 0x20) b.append(String.format("\\u%04x", (int) c));
                    else b.append(c);
            }
        }
        return b.toString();
    }
}

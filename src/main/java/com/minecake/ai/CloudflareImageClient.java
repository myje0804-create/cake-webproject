package com.minecake.ai;

import java.awt.Graphics2D;
import java.awt.RenderingHints;
import java.awt.image.BufferedImage;
import java.io.ByteArrayInputStream;
import java.io.ByteArrayOutputStream;
import java.io.File;
import java.io.IOException;
import java.net.URI;
import java.net.http.HttpClient;
import java.net.http.HttpRequest;
import java.net.http.HttpResponse;
import java.nio.charset.StandardCharsets;
import java.time.Duration;
import java.util.UUID;
import java.util.regex.Matcher;
import java.util.regex.Pattern;

import javax.imageio.ImageIO;

/**
 * CloudflareImageClient — AI 레터링 미리보기 (예지)
 *
 * Cloudflare Workers AI의 이미지 편집 모델(FLUX.2 [klein] 4B)에
 * 케이크 사진 + 지시문(prompt)을 보내고, 레터링이 그려진 새 사진(base64 PNG)을 받아온다.
 *
 * 🔐 계정 ID·토큰은 코드에 쓰지 않고 환경변수에서만 읽는다 (깃허브에 올라가면 안 됨!)
 *    setx CF_ACCOUNT_ID "..."   /   setx CF_API_TOKEN "..."   → 톰캣 재시작
 *
 * 무료: 하루 10,000 뉴런 (768×768 한 장 ≈ 110 뉴런 → 하루 약 90장)
 */
public class CloudflareImageClient {

    public static final String MODEL = "@cf/black-forest-labs/flux-2-klein-4b";
    /** 모델 규칙: 넣는 사진은 512×512보다 작아야 함 */
    private static final int INPUT_MAX = 496;
    /** 만들어 받을 사진 크기 */
    public static final int OUTPUT_SIZE = 768;

    private final String accountId = System.getenv("CF_ACCOUNT_ID");
    private final String apiToken = System.getenv("CF_API_TOKEN");

    private final HttpClient http = HttpClient.newBuilder()
            .connectTimeout(Duration.ofSeconds(10))
            .build();

    /** 환경변수가 둘 다 있어야 쓸 수 있음 */
    public boolean isConfigured() {
        return accountId != null && !accountId.isBlank() && apiToken != null && !apiToken.isBlank();
    }

    /**
     * 사진 편집 요청
     * @param photo  원본 케이크 사진 파일 (JPEG·PNG — 자바는 WebP를 못 읽음)
     * @param prompt 영어 지시문
     * @return 결과 사진 (base64 PNG 문자열, "data:" 앞부분 없음)
     */
    public String editImage(File photo, String prompt) throws IOException, InterruptedException {
        BufferedImage src = ImageIO.read(photo);
        if (src == null) throw new IOException("케이크 사진을 읽을 수 없어요: " + photo.getName());
        return editImage(src, prompt);
    }

    /**
     * 사진 편집 요청 (브라우저가 줄여서 보낸 사진 바이트 — WebP 사진도 브라우저가 JPEG로 바꿔서 보냄)
     */
    public String editImage(byte[] photoBytes, String prompt) throws IOException, InterruptedException {
        BufferedImage src = ImageIO.read(new ByteArrayInputStream(photoBytes));
        if (src == null) throw new IOException("보내 준 케이크 사진을 읽을 수 없어요.");
        return editImage(src, prompt);
    }

    private String editImage(BufferedImage src, String prompt) throws IOException, InterruptedException {
        if (!isConfigured()) {
            throw new IllegalStateException("CF_ACCOUNT_ID / CF_API_TOKEN 환경변수가 없어요.");
        }
        byte[] jpg = shrinkToJpeg(src);

        // multipart/form-data 본문 만들기
        String boundary = "----MineCake" + UUID.randomUUID().toString().replace("-", "");
        ByteArrayOutputStream body = new ByteArrayOutputStream();
        writeField(body, boundary, "prompt", prompt);
        writeField(body, boundary, "width", String.valueOf(OUTPUT_SIZE));
        writeField(body, boundary, "height", String.valueOf(OUTPUT_SIZE));
        writeFile(body, boundary, "input_image_0", "cake.jpg", "image/jpeg", jpg);
        body.write(("--" + boundary + "--\r\n").getBytes(StandardCharsets.UTF_8));

        HttpRequest request = HttpRequest.newBuilder()
                .uri(URI.create("https://api.cloudflare.com/client/v4/accounts/" + accountId + "/ai/run/" + MODEL))
                .timeout(Duration.ofSeconds(90))
                .header("Authorization", "Bearer " + apiToken)
                .header("Content-Type", "multipart/form-data; boundary=" + boundary)
                .POST(HttpRequest.BodyPublishers.ofByteArray(body.toByteArray()))
                .build();

        HttpResponse<String> response = http.send(request, HttpResponse.BodyHandlers.ofString(StandardCharsets.UTF_8));
        String json = response.body();

        Matcher m = Pattern.compile("\"image\"\\s*:\\s*\"([A-Za-z0-9+/=\\\\]+)\"").matcher(json);
        if (response.statusCode() == 200 && m.find()) {
            return m.group(1).replace("\\/", "/");
        }
        // 실패: Cloudflare가 보낸 오류 메시지를 꺼내서 알려줌
        Matcher err = Pattern.compile("\"message\"\\s*:\\s*\"([^\"]*)\"").matcher(json);
        String reason = err.find() ? err.group(1) : ("HTTP " + response.statusCode());
        throw new IOException("Cloudflare 오류: " + reason);
    }

    /** 사진을 496px 이하로 줄여서 JPEG로 */
    private byte[] shrinkToJpeg(BufferedImage src) throws IOException {
        double scale = Math.min(1.0, (double) INPUT_MAX / Math.max(src.getWidth(), src.getHeight()));
        int w = Math.max(1, (int) Math.round(src.getWidth() * scale));
        int h = Math.max(1, (int) Math.round(src.getHeight() * scale));

        BufferedImage out = new BufferedImage(w, h, BufferedImage.TYPE_INT_RGB);
        Graphics2D g = out.createGraphics();
        g.setRenderingHint(RenderingHints.KEY_INTERPOLATION, RenderingHints.VALUE_INTERPOLATION_BICUBIC);
        g.setRenderingHint(RenderingHints.KEY_RENDERING, RenderingHints.VALUE_RENDER_QUALITY);
        g.drawImage(src, 0, 0, w, h, java.awt.Color.WHITE, null);
        g.dispose();

        ByteArrayOutputStream bos = new ByteArrayOutputStream();
        ImageIO.write(out, "jpg", bos);
        return bos.toByteArray();
    }

    private static void writeField(ByteArrayOutputStream out, String boundary, String name, String value) throws IOException {
        out.write(("--" + boundary + "\r\n"
                + "Content-Disposition: form-data; name=\"" + name + "\"\r\n\r\n").getBytes(StandardCharsets.UTF_8));
        out.write(value.getBytes(StandardCharsets.UTF_8));
        out.write("\r\n".getBytes(StandardCharsets.UTF_8));
    }

    private static void writeFile(ByteArrayOutputStream out, String boundary, String name, String filename,
                                  String type, byte[] data) throws IOException {
        out.write(("--" + boundary + "\r\n"
                + "Content-Disposition: form-data; name=\"" + name + "\"; filename=\"" + filename + "\"\r\n"
                + "Content-Type: " + type + "\r\n\r\n").getBytes(StandardCharsets.UTF_8));
        out.write(data);
        out.write("\r\n".getBytes(StandardCharsets.UTF_8));
    }
}

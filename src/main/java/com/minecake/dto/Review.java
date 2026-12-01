package com.minecake.dto;

import java.time.LocalDateTime;

/** 후기 (review 테이블) */
public class Review {
    private int reviewId;
    private int orderId;   // 픽업 완료 주문만
    private int memberId;
    private int productId;
    private int rating;   // 1~5
    private String content;
    private String imageUrl;
    private boolean hidden;   // true면 고객 화면에서 안 보임 (관리자 숨김)
    private LocalDateTime createdAt;

    // 화면에 보여줄 때 JOIN으로 같이 가져오는 값 (관리자 후기 관리)
    private String productName;
    private String writerName;
    private String writerLoginId;
    private String lettering;   // 그 주문의 레터링 문구 (후기 목록 표시용)

    public Review() {}

    public int getReviewId() { return reviewId; }
    public void setReviewId(int reviewId) { this.reviewId = reviewId; }

    public int getOrderId() { return orderId; }
    public void setOrderId(int orderId) { this.orderId = orderId; }

    public int getMemberId() { return memberId; }
    public void setMemberId(int memberId) { this.memberId = memberId; }

    public int getProductId() { return productId; }
    public void setProductId(int productId) { this.productId = productId; }

    public int getRating() { return rating; }
    public void setRating(int rating) { this.rating = rating; }

    public String getContent() { return content; }
    public void setContent(String content) { this.content = content; }

    public String getImageUrl() { return imageUrl; }
    public void setImageUrl(String imageUrl) { this.imageUrl = imageUrl; }

    public boolean isHidden() { return hidden; }
    public void setHidden(boolean hidden) { this.hidden = hidden; }

    public LocalDateTime getCreatedAt() { return createdAt; }
    public void setCreatedAt(LocalDateTime createdAt) { this.createdAt = createdAt; }

    public String getProductName() { return productName; }
    public void setProductName(String productName) { this.productName = productName; }

    public String getWriterName() { return writerName; }
    public void setWriterName(String writerName) { this.writerName = writerName; }

    public String getLettering() { return lettering; }
    public void setLettering(String lettering) { this.lettering = lettering; }

    /** 고객 화면용 이름 가리기: 김서은 → 김*은, 이도 → 이* */
    public String getMaskedWriter() {
        if (writerName == null || writerName.isEmpty()) return "고객";
        if (writerName.length() == 1) return writerName;
        if (writerName.length() == 2) return writerName.charAt(0) + "*";
        return writerName.charAt(0) + "*".repeat(writerName.length() - 2) + writerName.charAt(writerName.length() - 1);
    }

    public String getWriterLoginId() { return writerLoginId; }
    public void setWriterLoginId(String writerLoginId) { this.writerLoginId = writerLoginId; }
}

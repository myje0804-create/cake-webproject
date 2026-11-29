package com.minecake.dto;

import java.time.LocalDateTime;

/** 1:1 문의 (inquiry 테이블) */
public class Inquiry {
    private int inquiryId;
    private int memberId;
    private String title;
    private String content;
    private String answer;   // 관리자 답변 (없으면 답변 대기)
    private LocalDateTime createdAt;
    private String writerName;     // 화면 표시용 (관리자 목록에서 member 테이블과 같이 가져옴)
    private String writerLoginId;  // 화면 표시용

    public Inquiry() {}

    /** 답변이 달렸는지 */
    public boolean isAnswered() { return answer != null && !answer.trim().isEmpty(); }

    public int getInquiryId() { return inquiryId; }
    public void setInquiryId(int inquiryId) { this.inquiryId = inquiryId; }

    public int getMemberId() { return memberId; }
    public void setMemberId(int memberId) { this.memberId = memberId; }

    public String getTitle() { return title; }
    public void setTitle(String title) { this.title = title; }

    public String getContent() { return content; }
    public void setContent(String content) { this.content = content; }

    public String getAnswer() { return answer; }
    public void setAnswer(String answer) { this.answer = answer; }

    public LocalDateTime getCreatedAt() { return createdAt; }
    public void setCreatedAt(LocalDateTime createdAt) { this.createdAt = createdAt; }

    public String getWriterName() { return writerName; }
    public void setWriterName(String writerName) { this.writerName = writerName; }

    public String getWriterLoginId() { return writerLoginId; }
    public void setWriterLoginId(String writerLoginId) { this.writerLoginId = writerLoginId; }
}

package com.minecake.dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Timestamp;
import java.util.ArrayList;
import java.util.List;

import com.minecake.dto.Inquiry;
import com.minecake.util.DBUtil;

/**
 * SupportDAO — 고객센터 (1:1 문의: 예지)
 * 고객: 문의 쓰기 · 내 문의 보기 / 관리자: 전체 문의 보기 · 답변 달기 · 답변 대기 개수
 * 공지·FAQ 조회는 이 파일 아래쪽에 추가하면 됨
 */
public class SupportDAO {

    private static final String SELECT_WITH_WRITER =
        "SELECT i.*, m.name AS writer_name, m.login_id AS writer_login_id "
      + "FROM inquiry i JOIN member m ON i.member_id = m.member_id ";

    /** 문의 쓰기 */
    public int insertInquiry(int memberId, String title, String content) throws SQLException {
        String sql = "INSERT INTO inquiry (member_id, title, content) VALUES (?, ?, ?)";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, memberId);
            ps.setString(2, title);
            ps.setString(3, content);
            return ps.executeUpdate();
        }
    }

    /** 내 문의 목록 (최근 것 먼저) */
    public List<Inquiry> findByMember(int memberId) throws SQLException {
        String sql = SELECT_WITH_WRITER + "WHERE i.member_id = ? ORDER BY i.inquiry_id DESC";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, memberId);
            return read(ps);
        }
    }

    /**
     * 관리자: 전체 문의 목록
     * @param filter "waiting"(답변 대기) / "done"(답변 완료) / 그 외(전체)
     *               답변 대기를 위로 올리고, 그 안에서는 최근 것 먼저
     */
    public List<Inquiry> findAll(String filter) throws SQLException {
        String where = "";
        if ("waiting".equals(filter)) where = "WHERE (i.answer IS NULL OR TRIM(i.answer) = '') ";
        else if ("done".equals(filter)) where = "WHERE i.answer IS NOT NULL AND TRIM(i.answer) <> '' ";
        String sql = SELECT_WITH_WRITER + where
                   + "ORDER BY (i.answer IS NULL OR TRIM(i.answer) = '') DESC, i.inquiry_id DESC";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            return read(ps);
        }
    }

    /** 관리자: 답변 달기 · 고치기 */
    public int answer(int inquiryId, String answer) throws SQLException {
        String sql = "UPDATE inquiry SET answer = ? WHERE inquiry_id = ?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, answer);
            ps.setInt(2, inquiryId);
            return ps.executeUpdate();
        }
    }

    /** 관리자 홈: 답변 대기 문의 개수 */
    public int countWaiting() throws SQLException {
        String sql = "SELECT COUNT(*) FROM inquiry WHERE answer IS NULL OR TRIM(answer) = ''";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            rs.next();
            return rs.getInt(1);
        }
    }

    private List<Inquiry> read(PreparedStatement ps) throws SQLException {
        List<Inquiry> list = new ArrayList<>();
        try (ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                Inquiry q = new Inquiry();
                q.setInquiryId(rs.getInt("inquiry_id"));
                q.setMemberId(rs.getInt("member_id"));
                q.setTitle(rs.getString("title"));
                q.setContent(rs.getString("content"));
                q.setAnswer(rs.getString("answer"));
                Timestamp at = rs.getTimestamp("created_at");
                if (at != null) q.setCreatedAt(at.toLocalDateTime());
                q.setWriterName(rs.getString("writer_name"));
                q.setWriterLoginId(rs.getString("writer_login_id"));
                list.add(q);
            }
        }
        return list;
    }
}

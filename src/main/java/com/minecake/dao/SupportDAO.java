package com.minecake.dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Timestamp;
import java.util.ArrayList;
import java.util.List;

import com.minecake.dto.Inquiry;
import com.minecake.dto.Notice;
import com.minecake.util.DBUtil;

/**
 * SupportDAO — 고객센터
 *  - 공지사항 (선우): 목록 · 등록 · 수정 · 삭제
 *  - 1:1 문의 (예지): 고객 문의 쓰기 · 내 문의 / 관리자 전체 문의 · 답변 · 답변 대기 개수
 * 연결은 DBUtil.getConnection() 사용, PreparedStatement로 SQL 실행
 */
public class SupportDAO {

    // ======================= 공지사항 (선우) =======================

    public List<Notice> findAll() throws SQLException {
        List<Notice> list = new ArrayList<>();
        String sql = "SELECT notice_id, title, content, created_at FROM notice ORDER BY notice_id DESC";

        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {

            while (rs.next()) {
                Notice n = new Notice();
                n.setNoticeId(rs.getInt("notice_id"));
                n.setTitle(rs.getString("title"));
                n.setContent(rs.getString("content"));

                Timestamp ts = rs.getTimestamp("created_at");
                if (ts != null) {
                    n.setCreatedAt(ts.toLocalDateTime());
                }

                list.add(n);
            }
        }

        return list;
    }

    public int insertNotice(String title, String content) throws SQLException {
        String sql = "INSERT INTO notice (title, content, created_at) VALUES (?, ?, NOW())";

        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, title);
            ps.setString(2, content);
            return ps.executeUpdate();
        }
    }

    public int updateNotice(int noticeId, String title, String content) throws SQLException {
        String sql = "UPDATE notice SET title = ?, content = ? WHERE notice_id = ?";

        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, title);
            ps.setString(2, content);
            ps.setInt(3, noticeId);
            return ps.executeUpdate();
        }
    }

    public int deleteNotice(int noticeId) throws SQLException {
        String sql = "DELETE FROM notice WHERE notice_id = ?";

        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, noticeId);
            return ps.executeUpdate();
        }
    }

    // ======================= 1:1 문의 (예지) =======================

    private static final String SELECT_INQUIRY =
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
    public List<Inquiry> findInquiriesByMember(int memberId) throws SQLException {
        String sql = SELECT_INQUIRY + "WHERE i.member_id = ? ORDER BY i.inquiry_id DESC";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, memberId);
            return readInquiries(ps);
        }
    }

    /**
     * 관리자: 전체 문의 목록
     * @param filter "waiting"(답변 대기) / "done"(답변 완료) / 그 외(전체)
     *               답변 대기를 위로 올리고, 그 안에서는 최근 것 먼저
     */
    public List<Inquiry> findAllInquiries(String filter) throws SQLException {
        String where = "";
        if ("waiting".equals(filter)) where = "WHERE (i.answer IS NULL OR TRIM(i.answer) = '') ";
        else if ("done".equals(filter)) where = "WHERE i.answer IS NOT NULL AND TRIM(i.answer) <> '' ";
        String sql = SELECT_INQUIRY + where
                   + "ORDER BY (i.answer IS NULL OR TRIM(i.answer) = '') DESC, i.inquiry_id DESC";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            return readInquiries(ps);
        }
    }

    /** 관리자: 답변 달기 · 고치기 */
    public int answerInquiry(int inquiryId, String answer) throws SQLException {
        String sql = "UPDATE inquiry SET answer = ? WHERE inquiry_id = ?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, answer);
            ps.setInt(2, inquiryId);
            return ps.executeUpdate();
        }
    }

    /** 관리자 홈: 답변 대기 문의 개수 */
    public int countWaitingInquiries() throws SQLException {
        String sql = "SELECT COUNT(*) FROM inquiry WHERE answer IS NULL OR TRIM(answer) = ''";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            rs.next();
            return rs.getInt(1);
        }
    }

    private List<Inquiry> readInquiries(PreparedStatement ps) throws SQLException {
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

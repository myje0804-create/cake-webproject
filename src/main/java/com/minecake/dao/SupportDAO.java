package com.minecake.dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Timestamp;
import java.util.ArrayList;
import java.util.List;

import com.minecake.dto.Notice;
import com.minecake.util.DBUtil;

/**
 * SupportDAO — 역할 C
 * 할 일: 공지·FAQ·문의 조회와 작성
 * 연결은 DBUtil.getConnection() 사용, PreparedStatement로 SQL 실행
 */
public class SupportDAO {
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
}

package com.minecake.dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;

import com.minecake.dto.Member;
import com.minecake.util.DBUtil;
import com.minecake.util.PasswordUtil;

/**
 * MemberDAO — 역할 B
 * 회원가입, 아이디 중복 확인, 로그인 확인
 * (회원 정보 수정 · 관리자 회원 목록은 이후 주차에 추가)
 */
public class MemberDAO {

    /** 이미 있는 아이디인지 확인 */
    public boolean existsLoginId(String loginId) throws SQLException {
        String sql = "SELECT 1 FROM member WHERE login_id = ?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, loginId);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next();
            }
        }
    }

    /** 회원가입: 비밀번호는 SHA-256으로 바꿔서 저장 */
    public int insert(Member m, String rawPassword) throws SQLException {
        String sql = "INSERT INTO member (login_id, password, name, phone, email, role) "
                   + "VALUES (?, ?, ?, ?, ?, 'USER')";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, m.getLoginId());
            ps.setString(2, PasswordUtil.hash(rawPassword));
            ps.setString(3, m.getName());
            ps.setString(4, m.getPhone());
            ps.setString(5, m.getEmail());
            return ps.executeUpdate();
        }
    }

    /**
     * 로그인: 아이디와 (바꾼) 비밀번호가 둘 다 맞는 회원을 찾음
     * @return 맞으면 회원 정보, 틀리면 null
     */
    public Member login(String loginId, String rawPassword) throws SQLException {
        String sql = "SELECT member_id, login_id, name, phone, email, role "
                   + "FROM member WHERE login_id = ? AND password = ?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, loginId);
            ps.setString(2, PasswordUtil.hash(rawPassword));
            try (ResultSet rs = ps.executeQuery()) {
                if (!rs.next()) return null;
                Member m = new Member();
                m.setMemberId(rs.getInt("member_id"));
                m.setLoginId(rs.getString("login_id"));
                m.setName(rs.getString("name"));
                m.setPhone(rs.getString("phone"));
                m.setEmail(rs.getString("email"));
                m.setRole(rs.getString("role"));
                return m;   // 비밀번호는 세션에 담지 않음
            }
        }
    }


    // ---------------- 소셜 로그인 (예지) ----------------

    /** 아이디로 회원 찾기 (소셜 로그인: 구글 회원은 아이디가 "g_구글번호") — 없으면 null */
    public Member findByLoginId(String loginId) throws SQLException {
        String sql = "SELECT member_id, login_id, name, phone, email, role FROM member WHERE login_id = ?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, loginId);
            try (ResultSet rs = ps.executeQuery()) {
                if (!rs.next()) return null;
                Member m = new Member();
                m.setMemberId(rs.getInt("member_id"));
                m.setLoginId(rs.getString("login_id"));
                m.setName(rs.getString("name"));
                m.setPhone(rs.getString("phone"));
                m.setEmail(rs.getString("email"));
                m.setRole(rs.getString("role"));
                return m;
            }
        }
    }


            //---------------관리자의 회원정보 수정용 메소드------------//

    public int updateByAdmin(Member member) throws SQLException {
    String sql = "UPDATE member SET password = ?, name = ?, phone = ?, email = ?, role = ? WHERE member_id = ?";
    try (Connection conn = DBUtil.getConnection();
         PreparedStatement pstmt = conn.prepareStatement(sql)) {
        pstmt.setString(1, member.getPassword());
        pstmt.setString(2, member.getName());
        pstmt.setString(3, member.getPhone());
        pstmt.setString(4, member.getEmail());
        pstmt.setString(5, member.getRole());
        pstmt.setInt(6, member.getMemberId());
        return pstmt.executeUpdate();
    }
}
/** 전체 회원 목록 조회 */
    public java.util.List<Member> findAll() throws SQLException {
        String sql = "SELECT member_id, login_id, password, name, phone, email, role, created_at "
                   + "FROM member ORDER BY member_id ASC";
        java.util.List<Member> list = new java.util.ArrayList<>();
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                Member m = new Member();
                m.setMemberId(rs.getInt("member_id"));
                m.setLoginId(rs.getString("login_id"));
                m.setPassword(rs.getString("password"));
                m.setName(rs.getString("name"));
                m.setPhone(rs.getString("phone"));
                m.setEmail(rs.getString("email"));
                m.setRole(rs.getString("role"));
                java.sql.Timestamp ts = rs.getTimestamp("created_at");
                if (ts != null) {
                    m.setCreatedAt(ts.toLocalDateTime());
                }
                list.add(m);
            }
        }
        return list;
    }

    /** 회원 단건 조회 (member_id 기준) */
    public Member findById(int memberId) throws SQLException {
        String sql = "SELECT member_id, login_id, password, name, phone, email, role, created_at "
                   + "FROM member WHERE member_id = ?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, memberId);
            try (ResultSet rs = ps.executeQuery()) {
                if (!rs.next()) return null;
                Member m = new Member();
                m.setMemberId(rs.getInt("member_id"));
                m.setLoginId(rs.getString("login_id"));
                m.setPassword(rs.getString("password"));
                m.setName(rs.getString("name"));
                m.setPhone(rs.getString("phone"));
                m.setEmail(rs.getString("email"));
                m.setRole(rs.getString("role"));
                java.sql.Timestamp ts = rs.getTimestamp("created_at");
                if (ts != null) {
                    m.setCreatedAt(ts.toLocalDateTime());
                }
                return m;
            }
        }
        }
        /** 고객 본인 정보 수정 (새 비밀번호가 null이 아니면 비밀번호도 SHA-256으로 갱신) */
public int updateProfile(Member m, String newRawPassword) throws SQLException {
    boolean changePassword = (newRawPassword != null && !newRawPassword.isEmpty());

    String sql = changePassword
            ? "UPDATE member SET password = ?, name = ?, phone = ?, email = ? WHERE member_id = ?"
            : "UPDATE member SET name = ?, phone = ?, email = ? WHERE member_id = ?";

    try (Connection conn = DBUtil.getConnection();
         PreparedStatement ps = conn.prepareStatement(sql)) {
        if (changePassword) {
            ps.setString(1, PasswordUtil.hash(newRawPassword));
            ps.setString(2, m.getName());
            ps.setString(3, m.getPhone());
            ps.setString(4, m.getEmail());
            ps.setInt(5, m.getMemberId());
        } else {
            ps.setString(1, m.getName());
            ps.setString(2, m.getPhone());
            ps.setString(3, m.getEmail());
            ps.setInt(4, m.getMemberId());
        }
        return ps.executeUpdate();
    }

    }
}

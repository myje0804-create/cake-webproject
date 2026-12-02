package com.minecake.dao;

import java.sql.Connection;
import java.sql.Date;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Timestamp;
import java.util.ArrayList;
import java.util.HashSet;
import java.util.List;
import java.util.Set;

import com.minecake.dto.CustomShowcase;
import com.minecake.dto.Review;
import com.minecake.util.DBUtil;

/**
 * ReviewDAO — 역할 B (예지)
 * 지금 있는 것: 상품 상세의 "다른 고객님들의 커스텀" 사진 모음, 고객 후기 작성, 관리자 후기 관리(목록·숨김·삭제)
 */
public class ReviewDAO {

    /**
     * 이 상품을 주문한 고객들이 올린 사진 후기 + 그 주문의 옵션·레터링
     * (숨김 처리된 후기는 제외, 사진 없는 후기는 상품 사진으로)
     */
    public List<CustomShowcase> findCustomShowcase(int productId, int limit) throws SQLException {
        // 사진 없이 쓴 후기는 상품 사진으로 대신 보여줌
        String sql = "SELECT r.review_id, COALESCE(r.image_url, p.image_url) AS image_url, r.rating, r.content, m.name AS writer_name, "
                   + "       oi.options, oi.lettering, o.pickup_date "
                   + "FROM review r "
                   + "JOIN member m ON r.member_id = m.member_id "
                   + "JOIN orders o ON r.order_id = o.order_id "
                   + "JOIN product p ON r.product_id = p.product_id "
                   // 한 주문에 같은 케이크가 여러 개면 첫 번째 것만 (후기가 겹쳐 보이지 않게)
                   + "LEFT JOIN order_item oi ON oi.order_item_id = ("
                   + "    SELECT MIN(x.order_item_id) FROM order_item x WHERE x.order_id = r.order_id AND x.product_id = r.product_id) "
                   + "WHERE r.product_id = ? AND r.is_hidden = FALSE "
                   + "ORDER BY r.created_at DESC, r.review_id DESC "
                   + "LIMIT ?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, productId);
            ps.setInt(2, limit);
            try (ResultSet rs = ps.executeQuery()) {
                List<CustomShowcase> list = new ArrayList<>();
                while (rs.next()) {
                    CustomShowcase c = new CustomShowcase();
                    c.setReviewId(rs.getInt("review_id"));
                    c.setImageUrl(rs.getString("image_url"));
                    c.setRating(rs.getInt("rating"));
                    c.setContent(rs.getString("content"));
                    c.setWriterName(rs.getString("writer_name"));
                    c.setOptions(rs.getString("options"));
                    c.setLettering(rs.getString("lettering"));
                    Date d = rs.getDate("pickup_date");
                    if (d != null) c.setPickupDate(d.toLocalDate());
                    list.add(c);
                }
                return list;
            }
        }
    }

    /* =====================================================================
       고객 후기 작성 (예지) — ReviewServlet, 마이페이지에서 사용
       한 주문의 한 케이크에는 후기 1개만
       ===================================================================== */

    /** 이 주문의 이 케이크에 이미 후기를 썼는지 */
    public boolean exists(int memberId, int orderId, int productId) throws SQLException {
        String sql = "SELECT 1 FROM review WHERE member_id = ? AND order_id = ? AND product_id = ? LIMIT 1";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, memberId);
            ps.setInt(2, orderId);
            ps.setInt(3, productId);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next();
            }
        }
    }

    /** 내가 후기를 쓴 "주문번호:상품번호" 목록 (마이페이지 버튼 표시용) */
    public Set<String> findReviewedKeys(int memberId) throws SQLException {
        String sql = "SELECT order_id, product_id FROM review WHERE member_id = ?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, memberId);
            try (ResultSet rs = ps.executeQuery()) {
                Set<String> keys = new HashSet<>();
                while (rs.next()) keys.add(rs.getInt("order_id") + ":" + rs.getInt("product_id"));
                return keys;
            }
        }
    }

    /** 후기 저장 */
    public void insert(Review r) throws SQLException {
        String sql = "INSERT INTO review (order_id, member_id, product_id, rating, content, image_url, is_hidden) "
                   + "VALUES (?, ?, ?, ?, ?, ?, FALSE)";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, r.getOrderId());
            ps.setInt(2, r.getMemberId());
            ps.setInt(3, r.getProductId());
            ps.setInt(4, r.getRating());
            ps.setString(5, r.getContent());
            ps.setString(6, r.getImageUrl());
            ps.executeUpdate();
        }
    }

    /* =====================================================================
       고객 후기 목록 (예지) — /review?action=list
       공개 후기만 · sort: latest(최신순) | high(별점 높은순) | low(별점 낮은순)
       photoOnly: 고객이 올린 실제 사진 후기만 (/images/reviews/...)
       ===================================================================== */

    /** 후기 목록 (페이지 단위) */
    public List<Review> findPublic(String sort, boolean photoOnly, int offset, int limit) throws SQLException {
        String order;
        if ("high".equals(sort)) order = "r.rating DESC, r.created_at DESC, r.review_id DESC";
        else if ("low".equals(sort)) order = "r.rating ASC, r.created_at DESC, r.review_id DESC";
        else order = "r.created_at DESC, r.review_id DESC";

        String sql = "SELECT r.review_id, r.order_id, r.member_id, r.product_id, r.rating, r.content, r.created_at, "
                   + "       COALESCE(r.image_url, p.image_url) AS image_url, "
                   + "       p.name AS product_name, m.name AS writer_name, oi.lettering "
                   + "FROM review r "
                   + "JOIN product p ON r.product_id = p.product_id "
                   + "JOIN member m ON r.member_id = m.member_id "
                   + "LEFT JOIN order_item oi ON oi.order_item_id = ("
                   + "    SELECT MIN(x.order_item_id) FROM order_item x WHERE x.order_id = r.order_id AND x.product_id = r.product_id) "
                   + publicWhere(photoOnly)
                   + "ORDER BY " + order + " "
                   + "LIMIT ? OFFSET ?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, limit);
            ps.setInt(2, offset);
            try (ResultSet rs = ps.executeQuery()) {
                List<Review> list = new ArrayList<>();
                while (rs.next()) {
                    Review r = new Review();
                    r.setReviewId(rs.getInt("review_id"));
                    r.setOrderId(rs.getInt("order_id"));
                    r.setMemberId(rs.getInt("member_id"));
                    r.setProductId(rs.getInt("product_id"));
                    r.setRating(rs.getInt("rating"));
                    r.setContent(rs.getString("content"));
                    r.setImageUrl(rs.getString("image_url"));
                    Timestamp t = rs.getTimestamp("created_at");
                    if (t != null) r.setCreatedAt(t.toLocalDateTime());
                    r.setProductName(rs.getString("product_name"));
                    r.setWriterName(rs.getString("writer_name"));
                    r.setLettering(rs.getString("lettering"));
                    list.add(r);
                }
                return list;
            }
        }
    }

    /** 공개 후기 개수 */
    public int countPublic(boolean photoOnly) throws SQLException {
        String sql = "SELECT COUNT(*) FROM review r " + publicWhere(photoOnly);
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            return rs.next() ? rs.getInt(1) : 0;
        }
    }

    /** 별점별 개수 (공개 후기) — [1]~[5]에 각 별점 개수, [0]은 안 씀 */
    public int[] countByRating() throws SQLException {
        String sql = "SELECT rating, COUNT(*) FROM review WHERE is_hidden = FALSE GROUP BY rating";
        int[] counts = new int[6];
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                int star = rs.getInt(1);
                if (star >= 1 && star <= 5) counts[star] = rs.getInt(2);
            }
        }
        return counts;
    }

    private String publicWhere(boolean photoOnly) {
        return "WHERE r.is_hidden = FALSE " + (photoOnly ? "AND r.image_url LIKE '/images/reviews/%' " : "");
    }

    /* =====================================================================
       관리자 후기 관리 (예지) — AdminReviewServlet에서 사용
       status: "all" | "visible"(공개) | "hidden"(숨김)
       star  : "all" | "5" | "4" | "3" | "low"(1~2점)
       ===================================================================== */

    /** 관리자 후기 목록 (최신순, 페이지 단위) */
    public List<Review> findForAdmin(String status, String star, int offset, int limit) throws SQLException {
        String sql = "SELECT r.*, p.name AS product_name, m.name AS writer_name, m.login_id AS writer_login_id "
                   + "FROM review r "
                   + "JOIN product p ON r.product_id = p.product_id "
                   + "JOIN member m ON r.member_id = m.member_id "
                   + adminWhere(status, star)
                   + "ORDER BY r.created_at DESC, r.review_id DESC "
                   + "LIMIT ? OFFSET ?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            int i = bindAdminWhere(ps, star);
            ps.setInt(i++, limit);
            ps.setInt(i, offset);
            try (ResultSet rs = ps.executeQuery()) {
                List<Review> list = new ArrayList<>();
                while (rs.next()) {
                    Review r = new Review();
                    r.setReviewId(rs.getInt("review_id"));
                    r.setOrderId(rs.getInt("order_id"));
                    r.setMemberId(rs.getInt("member_id"));
                    r.setProductId(rs.getInt("product_id"));
                    r.setRating(rs.getInt("rating"));
                    r.setContent(rs.getString("content"));
                    r.setImageUrl(rs.getString("image_url"));
                    r.setHidden(rs.getBoolean("is_hidden"));
                    Timestamp t = rs.getTimestamp("created_at");
                    if (t != null) r.setCreatedAt(t.toLocalDateTime());
                    r.setProductName(rs.getString("product_name"));
                    r.setWriterName(rs.getString("writer_name"));
                    r.setWriterLoginId(rs.getString("writer_login_id"));
                    list.add(r);
                }
                return list;
            }
        }
    }

    /** 필터에 맞는 후기 개수 (페이지 계산용) */
    public int countForAdmin(String status, String star) throws SQLException {
        String sql = "SELECT COUNT(*) FROM review r " + adminWhere(status, star);
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            bindAdminWhere(ps, star);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next() ? rs.getInt(1) : 0;
            }
        }
    }

    /**
     * 요약 숫자: [0] 전체 후기 수, [1] 숨긴 후기 수, [2] 낮은 별점(1~2점) 수
     * 평균 별점은 findAverageRating()
     */
    public int[] countSummary() throws SQLException {
        String sql = "SELECT COUNT(*), "
                   + "       IFNULL(SUM(is_hidden = TRUE), 0), "
                   + "       IFNULL(SUM(rating <= 2), 0) "
                   + "FROM review";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            if (!rs.next()) return new int[] {0, 0, 0};
            return new int[] { rs.getInt(1), rs.getInt(2), rs.getInt(3) };
        }
    }

    /** 공개 중인 후기의 평균 별점 (후기가 없으면 0) */
    public double findAverageRating() throws SQLException {
        String sql = "SELECT IFNULL(AVG(rating), 0) FROM review WHERE is_hidden = FALSE";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            return rs.next() ? rs.getDouble(1) : 0;
        }
    }

    /** 숨김(true) / 다시 보이기(false) — 바뀐 줄이 있으면 true */
    public boolean updateHidden(int reviewId, boolean hidden) throws SQLException {
        String sql = "UPDATE review SET is_hidden = ? WHERE review_id = ?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setBoolean(1, hidden);
            ps.setInt(2, reviewId);
            return ps.executeUpdate() > 0;
        }
    }

    /** 후기 완전 삭제 — 지운 줄이 있으면 true */
    public boolean delete(int reviewId) throws SQLException {
        String sql = "DELETE FROM review WHERE review_id = ?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, reviewId);
            return ps.executeUpdate() > 0;
        }
    }

    /** 필터 → WHERE 절 (값은 ?로 따로 넣음) */
    private String adminWhere(String status, String star) {
        StringBuilder w = new StringBuilder("WHERE 1 = 1 ");
        if ("visible".equals(status)) w.append("AND r.is_hidden = FALSE ");
        else if ("hidden".equals(status)) w.append("AND r.is_hidden = TRUE ");
        if ("low".equals(star)) w.append("AND r.rating <= 2 ");
        else if (isStarNumber(star)) w.append("AND r.rating = ? ");
        return w.toString();
    }

    /** adminWhere의 ?에 값 넣기 — 다음에 쓸 ? 번호를 돌려줌 */
    private int bindAdminWhere(PreparedStatement ps, String star) throws SQLException {
        int i = 1;
        if (isStarNumber(star)) ps.setInt(i++, Integer.parseInt(star));
        return i;
    }

    private boolean isStarNumber(String star) {
        return "5".equals(star) || "4".equals(star) || "3".equals(star);
    }
}

-- 상품별 리뷰 예시 데이터 (소은 review_data.sql을 우리 DB에 맞게 고친 버전)
-- 리뷰 작성자를 admin·yeji가 아닌 리뷰어 전용 계정으로 넣음. 여러 번 실행해도 중복 안 생김
USE minecake;

-- 1) 리뷰어 계정 2개 (비밀번호 1234)
INSERT IGNORE INTO member (login_id, password, name, phone, email, role) VALUES
('reviewer1', '03ac674216f3e15c761ee1a5e255f067953623c8b388b4459e13f978d7c846f4', '김서은', '010-1000-0001', 'rev1@minecake.local', 'USER'),
('reviewer2', '03ac674216f3e15c761ee1a5e255f067953623c8b388b4459e13f978d7c846f4', '이도우', '010-1000-0002', 'rev2@minecake.local', 'USER');
SET @r1 = (SELECT member_id FROM member WHERE login_id = 'reviewer1');
SET @r2 = (SELECT member_id FROM member WHERE login_id = 'reviewer2');

-- 2) 리뷰어의 픽업 완료 주문 (없을 때만)
INSERT INTO orders (member_id, total_price, pickup_date, pickup_time, status)
SELECT @r1, 35000, '2026-11-20', '14:00:00', 'PICKED_UP' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM orders WHERE member_id = @r1);
INSERT INTO orders (member_id, total_price, pickup_date, pickup_time, status)
SELECT @r2, 32000, '2026-11-22', '16:00:00', 'PICKED_UP' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM orders WHERE member_id = @r2);
SET @o1 = (SELECT MIN(order_id) FROM orders WHERE member_id = @r1);
SET @o2 = (SELECT MIN(order_id) FROM orders WHERE member_id = @r2);

-- 3) 케이크마다 리뷰 1개 + 짝수 번호 케이크는 1개 더
INSERT INTO review (order_id, member_id, product_id, rating, content, image_url, is_hidden)
SELECT @o1, @r1, p.product_id, 5,
       CONCAT(p.name, ' 주문했는데 디자인이 깔끔하고 맛도 무난하게 좋아서 기념일에 잘 어울렸어요.'),
       p.image_url, FALSE
FROM product p
WHERE p.type = 'CAKE'
  AND NOT EXISTS (SELECT 1 FROM review r WHERE r.member_id = @r1 AND r.product_id = p.product_id);

INSERT INTO review (order_id, member_id, product_id, rating, content, image_url, is_hidden)
SELECT @o2, @r2, p.product_id, 5,
       CONCAT(p.name, ' 사진이랑 비슷하게 나와서 만족스러웠고 픽업도 수월했습니다.'),
       p.image_url, FALSE
FROM product p
WHERE p.type = 'CAKE' AND MOD(p.product_id, 2) = 0
  AND NOT EXISTS (SELECT 1 FROM review r WHERE r.member_id = @r2 AND r.product_id = p.product_id);

SELECT COUNT(*) AS review_count FROM review;

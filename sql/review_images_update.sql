-- =====================================================================
-- 소은 review_data.sql(#24)의 "3. 리뷰 사진·작성자 다양화"를 우리 DB에 맞게 고친 버전 (예지)
--  - 리뷰를 새로 넣지 않음 (이미 211개 있음 → 중복 방지)
--  - member_id 1~8 고정 대신 reviewer1~8 계정을 login_id로 찾아서 사용 (admin·yeji 계정 안 건드림)
--  - 샘플 리뷰어(reviewer%)가 쓴 리뷰만 수정, 여러 번 실행해도 결과 같음
--  - 깃에 없는 사진 4장(review_85_2, 33_3, 64_3, 135_1)은 아예 쓰지 않음
--    (85 → 사진 1장 그룹, 33·64 → 사진 2장 그룹, 135 → 제외해서 상품 사진 그대로)
-- =====================================================================
USE minecake;
SET SQL_SAFE_UPDATES = 0;   -- Workbench 안전 모드 잠시 끄기 (마지막에 다시 켬)

-- 1) 리뷰어 3~8 추가 (비밀번호 1234, 이미 있으면 건너뜀)
INSERT IGNORE INTO member (login_id, password, name, phone, email, role) VALUES
('reviewer3', '03ac674216f3e15c761ee1a5e255f067953623c8b388b4459e13f978d7c846f4', '박서윤', '010-1000-0003', 'rev3@minecake.local', 'USER'),
('reviewer4', '03ac674216f3e15c761ee1a5e255f067953623c8b388b4459e13f978d7c846f4', '최지윤', '010-1000-0004', 'rev4@minecake.local', 'USER'),
('reviewer5', '03ac674216f3e15c761ee1a5e255f067953623c8b388b4459e13f978d7c846f4', '정우현', '010-1000-0005', 'rev5@minecake.local', 'USER'),
('reviewer6', '03ac674216f3e15c761ee1a5e255f067953623c8b388b4459e13f978d7c846f4', '강하지', '010-1000-0006', 'rev6@minecake.local', 'USER'),
('reviewer7', '03ac674216f3e15c761ee1a5e255f067953623c8b388b4459e13f978d7c846f4', '조수민', '010-1000-0007', 'rev7@minecake.local', 'USER'),
('reviewer8', '03ac674216f3e15c761ee1a5e255f067953623c8b388b4459e13f978d7c846f4', '윤나아', '010-1000-0008', 'rev8@minecake.local', 'USER');

-- 2) reviewer1~8 → 0~7 번호표
DROP TEMPORARY TABLE IF EXISTS rv_map;
CREATE TEMPORARY TABLE rv_map AS
SELECT member_id, CAST(SUBSTRING(login_id, 9) AS UNSIGNED) - 1 AS k
FROM member
WHERE login_id IN ('reviewer1','reviewer2','reviewer3','reviewer4','reviewer5','reviewer6','reviewer7','reviewer8');

-- 3) 상품별 리뷰 순번(rn) 매기기 (샘플 리뷰어가 쓴 리뷰만)
DROP TEMPORARY TABLE IF EXISTS rv_rn;
CREATE TEMPORARY TABLE rv_rn AS
SELECT r.review_id, r.product_id,
       ROW_NUMBER() OVER (PARTITION BY r.product_id ORDER BY r.review_id) AS rn
FROM review r
JOIN member m ON m.member_id = r.member_id AND m.login_id LIKE 'reviewer%';

-- 4) 사진 2장 있는 상품
UPDATE review r
JOIN rv_rn t ON t.review_id = r.review_id
JOIN rv_map mp ON mp.k = (r.product_id + t.rn) MOD 8
SET r.image_url = CONCAT('/images/reviews/review_', r.product_id, '_', ((t.rn - 1) MOD 2) + 1, '.jpg'),
    r.member_id = mp.member_id
WHERE r.product_id IN (
  11, 12, 16, 17, 20, 22, 25, 27, 28, 29, 33, 35, 61, 64, 69, 77, 81, 84, 86, 88, 92,
  94, 96, 98, 99, 100, 101, 105, 112, 113, 114, 115, 116, 117, 122, 125, 126, 127,
  132, 134, 136, 137, 138, 139, 140, 143, 145, 146, 147, 149, 151, 154, 155, 157, 158, 159, 160, 162);

-- 5) 사진 3장 있는 상품
UPDATE review r
JOIN rv_rn t ON t.review_id = r.review_id
JOIN rv_map mp ON mp.k = (r.product_id + t.rn) MOD 8
SET r.image_url = CONCAT('/images/reviews/review_', r.product_id, '_', ((t.rn - 1) MOD 3) + 1, '.jpg'),
    r.member_id = mp.member_id
WHERE r.product_id IN (19, 23, 26, 31, 36, 39, 40, 44, 60, 65, 70, 73, 79, 80, 89, 95, 118);

-- 6) 사진 1장 있는 상품
UPDATE review r
JOIN rv_rn t ON t.review_id = r.review_id
JOIN rv_map mp ON mp.k = (r.product_id + t.rn) MOD 8
SET r.image_url = CONCAT('/images/reviews/review_', r.product_id, '_1.jpg'),
    r.member_id = mp.member_id
WHERE r.product_id IN (82, 85, 123, 124, 133, 148, 150, 161);

DROP TEMPORARY TABLE IF EXISTS rv_rn;
DROP TEMPORARY TABLE IF EXISTS rv_map;
SET SQL_SAFE_UPDATES = 1;

-- 확인: 리뷰 사진으로 바뀐 리뷰 수, 리뷰어 수
SELECT COUNT(*) AS review_photo_count FROM review WHERE image_url LIKE '/images/reviews/%';
SELECT COUNT(DISTINCT member_id) AS reviewer_count FROM review;

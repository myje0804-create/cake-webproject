USE minecake;

-- 1. 외래키(member_id, order_id) 참조용 기본 더미 데이터 (중복 무시)
INSERT IGNORE INTO member (member_id, login_id, password, name, phone, email, role) VALUES
(1, 'reviewer1', '03ac674216f3e15c761ee1a5e255f067953623c8b388b4459e13f978d7c846f4', '김*은', '010-1000-0001', 'rev1@minecake.local', 'USER'),
(2, 'reviewer2', '03ac674216f3e15c761ee1a5e255f067953623c8b388b4459e13f978d7c846f4', '이*우', '010-1000-0002', 'rev2@minecake.local', 'USER');

INSERT IGNORE INTO orders (order_id, member_id, total_price, pickup_date, pickup_time, status) VALUES
(1, 1, 35000, '2026-11-20', '14:00:00', 'PICKED_UP'),
(2, 2, 32000, '2026-11-22', '16:00:00', 'PICKED_UP');

-- 2. 상품(product_id 9~163)별 리뷰 1~2개 자동 생성
DROP PROCEDURE IF EXISTS seed_product_reviews;
DELIMITER //
CREATE PROCEDURE seed_product_reviews()
BEGIN
  DECLARE done INT DEFAULT FALSE;
  DECLARE pid INT;
  DECLARE pname VARCHAR(50);
  DECLARE pimg VARCHAR(255);
  DECLARE cur CURSOR FOR
    SELECT product_id, name, image_url
    FROM product
    WHERE product_id BETWEEN 9 AND 163
    ORDER BY product_id;
  DECLARE CONTINUE HANDLER FOR NOT FOUND SET done = TRUE;

  OPEN cur;
  read_loop: LOOP
    FETCH cur INTO pid, pname, pimg;
    IF done THEN
      LEAVE read_loop;
    END IF;

    INSERT INTO review (order_id, member_id, product_id, rating, content, image_url, is_hidden)
    VALUES (
      1,
      1,
      pid,
      5,
      CONCAT(pname, ' 주문했는데 디자인이 깔끔하고 맛도 무난하게 좋아서 기념일에 잘 어울렸어요.'),
      pimg,
      FALSE
    );

    IF MOD(pid, 2) = 0 THEN
      INSERT INTO review (order_id, member_id, product_id, rating, content, image_url, is_hidden)
      VALUES (
        2,
        2,
        pid,
        5,
        CONCAT(pname, ' 사진이랑 비슷하게 나와서 만족스러웠고 픽업도 수월했습니다.'),
        pimg,
        FALSE
      );
    END IF;
  END LOOP;
  CLOSE cur;
END //
DELIMITER ;

CALL seed_product_reviews();
DROP PROCEDURE IF EXISTS seed_product_reviews;

-- 3. 다양한 리뷰어 회원 추가 및 카테고리별 리뷰 이미지·작성자 업데이트
INSERT IGNORE INTO member (member_id, login_id, password, name, phone, email, role) VALUES
(3, 'reviewer3', '03ac674216f3e15c761ee1a5e255f067953623c8b388b4459e13f978d7c846f4', '박*서', '010-1000-0003', 'rev3@minecake.local', 'USER'),
(4, 'reviewer4', '03ac674216f3e15c761ee1a5e255f067953623c8b388b4459e13f978d7c846f4', '최*윤', '010-1000-0004', 'rev4@minecake.local', 'USER'),
(5, 'reviewer5', '03ac674216f3e15c761ee1a5e255f067953623c8b388b4459e13f978d7c846f4', '정*현', '010-1000-0005', 'rev5@minecake.local', 'USER'),
(6, 'reviewer6', '03ac674216f3e15c761ee1a5e255f067953623c8b388b4459e13f978d7c846f4', '강*지', '010-1000-0006', 'rev6@minecake.local', 'USER'),
(7, 'reviewer7', '03ac674216f3e15c761ee1a5e255f067953623c8b388b4459e13f978d7c846f4', '조*민', '010-1000-0007', 'rev7@minecake.local', 'USER'),
(8, 'reviewer8', '03ac674216f3e15c761ee1a5e255f067953623c8b388b4459e13f978d7c846f4', '윤*아', '010-1000-0008', 'rev8@minecake.local', 'USER');

UPDATE review r
JOIN (
  SELECT review_id, ROW_NUMBER() OVER (PARTITION BY product_id ORDER BY review_id) AS rn
  FROM review
  WHERE product_id IN (
    11, 12, 16, 17, 20, 22, 25, 27, 28, 29, 35, 61, 69, 77, 81, 84, 85, 86, 88, 92,
    94, 96, 98, 99, 100, 101, 105, 112, 113, 114, 115, 116, 117, 122, 125, 126, 127,
    132, 134, 136, 137, 138, 139, 140, 143, 145, 146, 147, 149, 151, 154, 155, 157, 158, 159, 160, 162
  )
) t ON r.review_id = t.review_id
SET
  r.image_url = CONCAT('/images/reviews/review_', r.product_id, '_', ((t.rn - 1) MOD 2) + 1, '.jpg'),
  r.member_id = ((r.product_id + t.rn) MOD 8) + 1;

UPDATE review r
JOIN (
  SELECT review_id, ROW_NUMBER() OVER (PARTITION BY product_id ORDER BY review_id) AS rn
  FROM review
  WHERE product_id IN (
    19, 23, 26, 31, 33, 36, 39, 40, 44, 60, 64, 65, 70, 73, 79, 80, 89, 95, 118
  )
) t ON r.review_id = t.review_id
SET
  r.image_url = CONCAT('/images/reviews/review_', r.product_id, '_', ((t.rn - 1) MOD 3) + 1, '.jpg'),
  r.member_id = ((r.product_id + t.rn) MOD 8) + 1;

UPDATE review r
JOIN (
  SELECT review_id, ROW_NUMBER() OVER (PARTITION BY product_id ORDER BY review_id) AS rn
  FROM review
  WHERE product_id IN (82, 123, 124, 133, 135, 148, 150, 161)
) t ON r.review_id = t.review_id
SET
  r.image_url = CONCAT('/images/reviews/review_', r.product_id, '_1.jpg'),
  r.member_id = ((r.product_id + t.rn) MOD 8) + 1;
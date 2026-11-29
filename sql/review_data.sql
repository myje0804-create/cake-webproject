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
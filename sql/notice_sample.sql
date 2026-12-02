INSERT INTO minecake.notice (title, content)
SELECT
    '[시스템 점검] 서비스 안정화를 위한 서버 점검 안내',
    '더 빠르고 안정적인 주문 환경을 제공해 드리기 위해 시스템 정기 점검을 진행합니다. 점검 시간 동안 일부 서비스 이용이 일시 제한되오니 양해 부탁드립니다.\n점검 일시: 2026년 12월 4일(금) 02:00 ~ 05:00 (약 3시간)'
FROM DUAL
WHERE NOT EXISTS (
    SELECT 1 FROM minecake.notice
    WHERE title = '[시스템 점검] 서비스 안정화를 위한 서버 점검 안내'
);

INSERT INTO minecake.notice (title, content)
SELECT
    '[고객센터] 주문량 급증으로 인한 주문 지연 안내',
    '현재 고객님들의 주문량 급증으로 인한 주문 지연 상태가 발생하고 있습니다.\n최대한 빨리 케이크가 고객님께 전달될 수 있도록 최선을 다하고 있습니다. 고객님들의 양해 부탁드립니다. 감사합니다.'
FROM DUAL
WHERE NOT EXISTS (
    SELECT 1 FROM minecake.notice
    WHERE title = '[고객센터] 주문량 급증으로 인한 주문 지연 안내'
);

INSERT INTO minecake.notice (title, content)
SELECT
    '[이벤트 안내] 크리스마스 기념 케이크 사전예약 이벤트 안내',
    '11월 20일 부터 12월 15일 기간내 케이크 사전 예약시 크리스마스 케이크 초를 무료로 증정하는 이벤트를 진행합니다.'
FROM DUAL
WHERE NOT EXISTS (
    SELECT 1 FROM minecake.notice
    WHERE title = '[이벤트 안내] 크리스마스 기념 케이크 사전예약 이벤트 안내'
);

-- 1. 답변 완료된 샘플 문의 (케이크 픽업 및 레터링 변경 문의)
INSERT INTO minecake.inquiry (member_id, title, content, answer)
SELECT
    (SELECT MIN(member_id) FROM minecake.member),
    '케이크 실온보관 가능한가요?',
    '어제 러블리 핑크 하츄핑 캐릭터 파티 케이크를 픽업 받아왔습니다. \n 케이크를 당일 다 먹기엔 무리가 있어 소분해 보관하려고 하는데 실온보관이 가능할까요?',
    '안녕하세요, Mine Cake입니다.\n 저희 생크림·앙금·생과일 등이 포함된 제품은 수령 후 냉장보관을 권장드리고 있습니다. 자세한 사항은 이용약관과 제품별 상세페이지에서 확인하실 수 있습니다. 감사합니다.'
FROM DUAL
WHERE EXISTS (SELECT 1 FROM minecake.member)
  AND NOT EXISTS (
      SELECT 1 FROM minecake.inquiry
      WHERE title = '케이크 실온보관 가능한가요?'
  );

-- 2. 답변 대기 중인 샘플 문의 (알레르기 성분 문의 -> answer가 NULL)
INSERT INTO minecake.inquiry (member_id, title, content, answer)
SELECT
    (SELECT MIN(member_id) FROM minecake.member),
    '픽업시간 관련 문의',
    '갑작스러운 사정으로 인해 금일 예약한 픽업시간에 맞추지 못할 것 같은데 예약 픽업시간보다 늦게 픽업이 가능한지 궁금합니다.',
    NULL
FROM DUAL
WHERE EXISTS (SELECT 1 FROM minecake.member)
  AND NOT EXISTS (
      SELECT 1 FROM minecake.inquiry
      WHERE title = '픽업시간 관련 문의'
  );

INSERT INTO minecake.inquiry (member_id, title, content, answer)
SELECT
    (SELECT MIN(member_id) FROM minecake.member),
    '케이크 색상 변경 가능한가요?',
    '케이크 주문 화면에서의 커스텀 색상이 아닌 다른 색상으로의 커스텀이 가능한지 궁금합니다.',
    NULL
FROM DUAL
WHERE EXISTS (SELECT 1 FROM minecake.member)
  AND NOT EXISTS (
      SELECT 1 FROM minecake.inquiry
      WHERE title = '케이크 색상 변경 가능한가요?'
  );

-- 3. 답변 완료된 샘플 문의 (보냉백 및 보관 방법 문의)
INSERT INTO minecake.inquiry (member_id, title, content, answer)
SELECT
    (SELECT MIN(member_id) FROM minecake.member),
    '커스텀 케이크 옵션 변경이 가능한가요?',
    '커스텀 케이크 주문 이후 변심으로 인해 옵션 변경을 희망할 때 변경이 가능한가요?',
    '안녕하세요, Mine Cake입니다. \n 케이크 주문상태가 주문접수상재(제작시작 전)에는 1대1문의나 고객센터를 통해 주문관련 문의를 받을 수 있습니다. \n 다만 제작이 들어간 이후의 주문의 취소나 변경은 제한되는 점 양해 부탁 드립니다.'
FROM DUAL
WHERE EXISTS (SELECT 1 FROM minecake.member)
  AND NOT EXISTS (
      SELECT 1 FROM minecake.inquiry
      WHERE title = '커스텀 케이크 옵션 변경이 가능한가요?'
  );
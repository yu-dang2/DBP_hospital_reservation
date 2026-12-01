-- =====================================================================
-- 이미 만들어진 DB에서 증상 가중치를 0~1 소수로 바꾸는 스크립트
-- (새로 만드는 DB는 DDL_tables_final.sql에 반영되어 있어 실행하지 않아도 됨)
--
-- NUMBER(3) → NUMBER(3,2)는 정수 자릿수가 줄어드는 변경이라 컬럼이 비어 있어야 함.
-- 기존 키워드는 정수 가중치라 그대로 쓸 수 없으므로 지우고,
-- 실행 후 symptom_keyword_data.sql로 다시 넣음.
-- =====================================================================

DELETE FROM SYMPTOM_KEYWORD;
COMMIT;

ALTER TABLE SYMPTOM_KEYWORD MODIFY (WEIGHT NUMBER(3,2));

ALTER TABLE SYMPTOM_KEYWORD ADD CONSTRAINT CK_SYM_WEIGHT CHECK (WEIGHT > 0 AND WEIGHT <= 1);

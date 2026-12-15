-- =====================================================================
-- 진료과 · 증상 키워드 데이터 (DDL_tables_final.sql 실행 후 사용)
--
-- [추천 방식]
--   입력 문장에 KEYWORD가 포함되어 있으면 해당 진료과에 WEIGHT를 더함
--   진료과별 합계가 높은 순으로 최대 3개 추천 (동점이면 진료과명 가나다순)
--
-- [가중치 기준] WEIGHT는 0 초과 1 이하로, 그 증상이 해당 진료과와 얼마나 관련 있는지를 뜻함
--   1.00         전문 진료과: 그 증상만으로 진료과를 거의 정할 수 있음 (두통 → 신경과)
--   0.60 ~ 0.90  관련 높음: 그 진료과에서 주로 보지만 다른 원인도 있음 (어지러움 → 신경과 0.80)
--   0.30 ~ 0.50  겹침: 다른 진료과가 전문이지만 이 진료과에서도 볼 수 있음 (두통 → 내과 0.40)
--
-- [값을 정한 규칙]
--   1. 전문 진료과 유지: 겹침 가중치는 0.50 이하로 두어,
--      증상 하나만 입력하면 전문 진료과가 항상 1위가 되도록 함
--   2. 같은 키워드의 진료과별 가중치는 서로 다르게 줌:
--      증상 하나만 입력했을 때 추천 순위에 동점이 생기지 않도록 함
--      (예: 두통은 가정의학과가 0.30이므로 내과는 0.30이 아닌 0.40)
--   3. 내과 · 가정의학과는 여러 증상을 함께 보는 진료과:
--      흔한 증상(두통, 복통, 설사, 기침, 발열)에 겹침 가중치를 주어,
--      서로 다른 부위의 증상이 함께 있으면 이 진료과가 위로 올라오도록 함
--      (예: 두통 + 복통 → 내과 1.40 · 신경과 1.00 · 가정의학과 0.70)
--   4. 같은 증상의 다른 표현은 같은 진료과에 가중치를 줌:
--      의학 용어(두통, 복통)는 그대로, 일상 표현(머리+아프, 배+아프)은 0.10 낮게 줌
--      (일상 표현은 다친 경우 등 다른 원인도 포함하므로)
--   5. 표현만 다른 키워드(어지러 / 어지럽, 저림 / 저려)는 같은 가중치를 줌
--
-- [키워드 작성]
--   문장 안에서 포함 여부로 찾기 때문에 활용형이 달라도 걸리도록 어간 위주로 작성
--   (예: '어지러' + '어지럽' → 어지러워요, 어지럽고 모두 인식)
--   단, '귀가 아'처럼 다른 말("귀가 아니라")에도 걸리는 경우는 활용형별로 나눠 등록
--   (예: '귀가 아프' / '귀가 아파' / '귀가 아픈' / '귀가 아픕' / '귀가 아팠')
--   '+'로 나눈 키워드는 조각이 문장에 모두 있으면 인식
--   (예: '머리+아파' → 머리 아파요, 머리가 깨질 듯이 아파요 모두 인식)
--   UNION ALL로 묶은 문자열 상수는 가장 긴 값 길이에 맞춰 뒤에 공백이 붙으므로 TRIM 처리
-- =====================================================================

-- 진료과: 없는 것만 추가 (이미 있으면 그대로 둠)
MERGE INTO DEPARTMENT d
USING (
    SELECT '내과' AS DEPT_NAME FROM DUAL UNION ALL
    SELECT '신경과' FROM DUAL UNION ALL
    SELECT '이비인후과' FROM DUAL UNION ALL
    SELECT '정형외과' FROM DUAL UNION ALL
    SELECT '피부과' FROM DUAL UNION ALL
    SELECT '안과' FROM DUAL UNION ALL
    SELECT '가정의학과' FROM DUAL UNION ALL
    SELECT '소아청소년과' FROM DUAL
) s
ON (d.DEPT_NAME = TRIM(s.DEPT_NAME))
WHEN NOT MATCHED THEN
    INSERT (DEPT_ID, DEPT_NAME) VALUES (SEQ_DEPARTMENT.NEXTVAL, TRIM(s.DEPT_NAME));

-- 증상 키워드: 다시 실행해도 중복되지 않도록 기존 키워드를 지우고 새로 넣음
DELETE FROM SYMPTOM_KEYWORD;

INSERT INTO SYMPTOM_KEYWORD (KEYWORD_ID, KEYWORD, WEIGHT, DEPT_ID)
SELECT SEQ_SYMPTOM_KEYWORD.NEXTVAL, TRIM(k.KEYWORD), k.WEIGHT, d.DEPT_ID
FROM (
    -- 두통
    SELECT '두통' AS KEYWORD, 1.00 AS WEIGHT, '신경과' AS DEPT_NAME FROM DUAL UNION ALL
    SELECT '두통', 0.40, '내과' FROM DUAL UNION ALL
    SELECT '두통', 0.30, '가정의학과' FROM DUAL UNION ALL
    SELECT '머리+아프', 0.90, '신경과' FROM DUAL UNION ALL
    SELECT '머리+아파', 0.90, '신경과' FROM DUAL UNION ALL
    SELECT '머리+아픈', 0.90, '신경과' FROM DUAL UNION ALL
    SELECT '머리+아픕', 0.90, '신경과' FROM DUAL UNION ALL
    SELECT '머리+아팠', 0.90, '신경과' FROM DUAL UNION ALL
    SELECT '머리+아프', 0.40, '내과' FROM DUAL UNION ALL
    SELECT '머리+아파', 0.40, '내과' FROM DUAL UNION ALL
    SELECT '머리+아픈', 0.40, '내과' FROM DUAL UNION ALL
    SELECT '머리+아픕', 0.40, '내과' FROM DUAL UNION ALL
    SELECT '머리+아팠', 0.40, '내과' FROM DUAL UNION ALL
    SELECT '머리+아프', 0.30, '가정의학과' FROM DUAL UNION ALL
    SELECT '머리+아파', 0.30, '가정의학과' FROM DUAL UNION ALL
    SELECT '머리+아픈', 0.30, '가정의학과' FROM DUAL UNION ALL
    SELECT '머리+아픕', 0.30, '가정의학과' FROM DUAL UNION ALL
    SELECT '머리+아팠', 0.30, '가정의학과' FROM DUAL UNION ALL

    -- 신경과
    SELECT '어지러', 0.80, '신경과' FROM DUAL UNION ALL
    SELECT '어지럽', 0.80, '신경과' FROM DUAL UNION ALL
    SELECT '어지러', 0.60, '이비인후과' FROM DUAL UNION ALL
    SELECT '어지럽', 0.60, '이비인후과' FROM DUAL UNION ALL
    SELECT '저림', 0.80, '신경과' FROM DUAL UNION ALL
    SELECT '저려', 0.80, '신경과' FROM DUAL UNION ALL
    SELECT '마비', 1.00, '신경과' FROM DUAL UNION ALL
    SELECT '기억력', 0.90, '신경과' FROM DUAL UNION ALL
    SELECT '떨림', 0.70, '신경과' FROM DUAL UNION ALL

    -- 이비인후과
    SELECT '콧물', 1.00, '이비인후과' FROM DUAL UNION ALL
    SELECT '코막힘', 1.00, '이비인후과' FROM DUAL UNION ALL
    SELECT '코가 막', 1.00, '이비인후과' FROM DUAL UNION ALL
    SELECT '재채기', 0.80, '이비인후과' FROM DUAL UNION ALL
    SELECT '인후통', 1.00, '이비인후과' FROM DUAL UNION ALL
    SELECT '목이 아', 0.90, '이비인후과' FROM DUAL UNION ALL
    SELECT '목이 붓', 0.90, '이비인후과' FROM DUAL UNION ALL
    SELECT '귀 통증', 1.00, '이비인후과' FROM DUAL UNION ALL
    SELECT '귀가 아프', 0.90, '이비인후과' FROM DUAL UNION ALL
    SELECT '귀가 아파', 0.90, '이비인후과' FROM DUAL UNION ALL
    SELECT '귀가 아픈', 0.90, '이비인후과' FROM DUAL UNION ALL
    SELECT '귀가 아픕', 0.90, '이비인후과' FROM DUAL UNION ALL
    SELECT '귀가 아팠', 0.90, '이비인후과' FROM DUAL UNION ALL
    SELECT '귀가 먹먹', 0.90, '이비인후과' FROM DUAL UNION ALL
    SELECT '청력', 1.00, '이비인후과' FROM DUAL UNION ALL
    SELECT '난청', 1.00, '이비인후과' FROM DUAL UNION ALL
    SELECT '안 들려', 0.90, '이비인후과' FROM DUAL UNION ALL
    SELECT '안들려', 0.90, '이비인후과' FROM DUAL UNION ALL
    SELECT '이명', 1.00, '이비인후과' FROM DUAL UNION ALL

    -- 기침
    SELECT '기침', 0.80, '내과' FROM DUAL UNION ALL
    SELECT '기침', 0.60, '이비인후과' FROM DUAL UNION ALL
    SELECT '기침', 0.40, '가정의학과' FROM DUAL UNION ALL
    SELECT '가래', 0.80, '내과' FROM DUAL UNION ALL

    -- 발열
    SELECT '발열', 0.70, '내과' FROM DUAL UNION ALL
    SELECT '발열', 0.50, '가정의학과' FROM DUAL UNION ALL
    SELECT '발열', 0.40, '소아청소년과' FROM DUAL UNION ALL
    SELECT '열이 나', 0.70, '내과' FROM DUAL UNION ALL
    SELECT '열이 나', 0.50, '가정의학과' FROM DUAL UNION ALL
    SELECT '열이 나', 0.40, '소아청소년과' FROM DUAL UNION ALL

    -- 복통·설사·구토
    SELECT '복통', 1.00, '내과' FROM DUAL UNION ALL
    SELECT '복통', 0.40, '가정의학과' FROM DUAL UNION ALL
    SELECT '배+아프', 0.90, '내과' FROM DUAL UNION ALL
    SELECT '배+아파', 0.90, '내과' FROM DUAL UNION ALL
    SELECT '배+아픈', 0.90, '내과' FROM DUAL UNION ALL
    SELECT '배+아픕', 0.90, '내과' FROM DUAL UNION ALL
    SELECT '배+아팠', 0.90, '내과' FROM DUAL UNION ALL
    SELECT '배+아프', 0.40, '가정의학과' FROM DUAL UNION ALL
    SELECT '배+아파', 0.40, '가정의학과' FROM DUAL UNION ALL
    SELECT '배+아픈', 0.40, '가정의학과' FROM DUAL UNION ALL
    SELECT '배+아픕', 0.40, '가정의학과' FROM DUAL UNION ALL
    SELECT '배+아팠', 0.40, '가정의학과' FROM DUAL UNION ALL
    SELECT '설사', 0.90, '내과' FROM DUAL UNION ALL
    SELECT '설사', 0.40, '가정의학과' FROM DUAL UNION ALL
    SELECT '구토', 0.80, '내과' FROM DUAL UNION ALL
    SELECT '토할', 0.80, '내과' FROM DUAL UNION ALL

    -- 내과
    SELECT '속쓰림', 1.00, '내과' FROM DUAL UNION ALL
    SELECT '소화', 0.90, '내과' FROM DUAL UNION ALL
    SELECT '변비', 0.90, '내과' FROM DUAL UNION ALL
    SELECT '숨이 차', 0.80, '내과' FROM DUAL UNION ALL

    -- 감기·몸살·피로
    SELECT '감기', 0.70, '가정의학과' FROM DUAL UNION ALL
    SELECT '감기', 0.50, '내과' FROM DUAL UNION ALL
    SELECT '몸살', 0.80, '가정의학과' FROM DUAL UNION ALL
    SELECT '몸살', 0.40, '내과' FROM DUAL UNION ALL
    SELECT '피로', 0.70, '가정의학과' FROM DUAL UNION ALL
    SELECT '피로', 0.40, '내과' FROM DUAL UNION ALL
    SELECT '피곤', 0.70, '가정의학과' FROM DUAL UNION ALL
    SELECT '피곤', 0.40, '내과' FROM DUAL UNION ALL

    -- 가정의학과
    SELECT '건강검진', 1.00, '가정의학과' FROM DUAL UNION ALL
    SELECT '예방접종', 0.90, '가정의학과' FROM DUAL UNION ALL
    SELECT '예방접종', 0.60, '소아청소년과' FROM DUAL UNION ALL

    -- 정형외과
    SELECT '허리', 1.00, '정형외과' FROM DUAL UNION ALL
    SELECT '무릎', 1.00, '정형외과' FROM DUAL UNION ALL
    SELECT '관절', 1.00, '정형외과' FROM DUAL UNION ALL
    SELECT '골절', 1.00, '정형외과' FROM DUAL UNION ALL
    SELECT '삐었', 1.00, '정형외과' FROM DUAL UNION ALL
    SELECT '어깨', 0.90, '정형외과' FROM DUAL UNION ALL
    SELECT '발목', 0.90, '정형외과' FROM DUAL UNION ALL
    SELECT '손목', 0.90, '정형외과' FROM DUAL UNION ALL
    SELECT '뼈', 0.80, '정형외과' FROM DUAL UNION ALL

    -- 피부과
    SELECT '발진', 1.00, '피부과' FROM DUAL UNION ALL
    SELECT '두드러기', 1.00, '피부과' FROM DUAL UNION ALL
    SELECT '여드름', 1.00, '피부과' FROM DUAL UNION ALL
    SELECT '습진', 1.00, '피부과' FROM DUAL UNION ALL
    SELECT '가려', 0.90, '피부과' FROM DUAL UNION ALL
    SELECT '탈모', 0.90, '피부과' FROM DUAL UNION ALL
    SELECT '물집', 0.80, '피부과' FROM DUAL UNION ALL
    SELECT '피부', 0.60, '피부과' FROM DUAL UNION ALL

    -- 안과
    SELECT '충혈', 1.00, '안과' FROM DUAL UNION ALL
    SELECT '시력', 1.00, '안과' FROM DUAL UNION ALL
    SELECT '눈곱', 1.00, '안과' FROM DUAL UNION ALL
    SELECT '다래끼', 1.00, '안과' FROM DUAL UNION ALL
    SELECT '눈 통증', 1.00, '안과' FROM DUAL UNION ALL
    SELECT '눈이 아프', 0.90, '안과' FROM DUAL UNION ALL
    SELECT '눈이 아파', 0.90, '안과' FROM DUAL UNION ALL
    SELECT '눈이 아픈', 0.90, '안과' FROM DUAL UNION ALL
    SELECT '눈이 아픕', 0.90, '안과' FROM DUAL UNION ALL
    SELECT '눈이 아팠', 0.90, '안과' FROM DUAL UNION ALL
    SELECT '눈이 뻑뻑', 0.90, '안과' FROM DUAL UNION ALL
    SELECT '눈이 부', 0.90, '안과' FROM DUAL UNION ALL
    SELECT '침침', 0.90, '안과' FROM DUAL UNION ALL
    SELECT '눈물', 0.80, '안과' FROM DUAL UNION ALL

    -- 소아청소년과
    SELECT '아이가', 1.00, '소아청소년과' FROM DUAL UNION ALL
    SELECT '아기', 1.00, '소아청소년과' FROM DUAL UNION ALL
    SELECT '어린이', 1.00, '소아청소년과' FROM DUAL UNION ALL
    SELECT '신생아', 1.00, '소아청소년과' FROM DUAL
) k
JOIN DEPARTMENT d ON d.DEPT_NAME = TRIM(k.DEPT_NAME);

COMMIT;

-- 확인: 진료과별 키워드 수
SELECT d.DEPT_NAME, COUNT(*) AS KEYWORD_CNT
FROM SYMPTOM_KEYWORD s JOIN DEPARTMENT d ON d.DEPT_ID = s.DEPT_ID
GROUP BY d.DEPT_NAME
ORDER BY d.DEPT_NAME;

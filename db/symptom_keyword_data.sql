-- =====================================================================
-- 진료과 · 증상 키워드 데이터 (DDL_tables_final.sql 실행 후 사용)
--
-- [추천 방식]
--   입력 문장에 KEYWORD가 포함되어 있으면 해당 진료과에 WEIGHT를 더함
--   진료과별 합계가 높은 순으로 최대 3개 추천 (동점이면 진료과명 가나다순)
--
-- [가중치 기준] WEIGHT는 1~10 정수로, 그 증상이 해당 진료과와 얼마나 관련 있는지를 뜻함
--   (0~1 소수 기준에 10을 곱한 값. 비율이 같아 추천 순위는 소수 버전과 동일)
--   10      전문 진료과: 그 증상만으로 진료과를 거의 정할 수 있음 (두통 → 신경과)
--   6 ~ 9   관련 높음: 그 진료과에서 주로 보지만 다른 원인도 있음 (어지러움 → 신경과 8)
--   3 ~ 5   겹침: 다른 진료과가 전문이지만 이 진료과에서도 볼 수 있음 (두통 → 내과 4)
--
-- [값을 정한 규칙]
--   1. 전문 진료과 유지: 겹침 가중치는 5 이하로 두어,
--      증상 하나만 입력하면 전문 진료과가 항상 1위가 되도록 함
--   2. 같은 키워드의 진료과별 가중치는 서로 다르게 줌:
--      증상 하나만 입력했을 때 추천 순위에 동점이 생기지 않도록 함
--      (예: 두통은 가정의학과가 3이므로 내과는 3이 아닌 4)
--   3. 내과 · 가정의학과는 여러 증상을 함께 보는 진료과:
--      흔한 증상(두통, 복통, 설사, 기침, 발열)에 겹침 가중치를 주어,
--      서로 다른 부위의 증상이 함께 있으면 이 진료과가 위로 올라오도록 함
--      (예: 두통 + 복통 → 내과 14 · 신경과 10 · 가정의학과 7)
--   4. 같은 증상의 다른 표현은 같은 진료과에 가중치를 줌:
--      의학 용어(두통, 복통)는 그대로, 일상 표현(머리가 아, 배가 아)은 1 낮게 줌
--      (일상 표현은 다친 경우 등 다른 원인도 포함하므로)
--   5. 표현만 다른 키워드(어지러 / 어지럽, 저림 / 저려)는 같은 가중치를 줌
--
-- [키워드 작성]
--   문장 안에서 포함 여부로 찾기 때문에 활용형이 달라도 걸리도록 어간 위주로 작성
--   (예: '어지러' + '어지럽' → 어지러워요, 어지럽고 모두 인식)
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
    -- 두통: 신경과 전문, 내과·가정의학과 겹침 (규칙 2, 3)
    SELECT '두통' AS KEYWORD, 10 AS WEIGHT, '신경과' AS DEPT_NAME FROM DUAL UNION ALL
    SELECT '두통', 4, '내과' FROM DUAL UNION ALL
    SELECT '두통', 3, '가정의학과' FROM DUAL UNION ALL
    SELECT '머리가 아', 9, '신경과' FROM DUAL UNION ALL
    SELECT '머리가 아', 4, '내과' FROM DUAL UNION ALL
    SELECT '머리가 아', 3, '가정의학과' FROM DUAL UNION ALL

    -- 신경과
    SELECT '어지러', 8, '신경과' FROM DUAL UNION ALL
    SELECT '어지럽', 8, '신경과' FROM DUAL UNION ALL
    SELECT '어지러', 6, '이비인후과' FROM DUAL UNION ALL
    SELECT '어지럽', 6, '이비인후과' FROM DUAL UNION ALL
    SELECT '저림', 8, '신경과' FROM DUAL UNION ALL
    SELECT '저려', 8, '신경과' FROM DUAL UNION ALL
    SELECT '마비', 10, '신경과' FROM DUAL UNION ALL
    SELECT '기억력', 9, '신경과' FROM DUAL UNION ALL
    SELECT '떨림', 7, '신경과' FROM DUAL UNION ALL

    -- 이비인후과
    SELECT '콧물', 10, '이비인후과' FROM DUAL UNION ALL
    SELECT '코막힘', 10, '이비인후과' FROM DUAL UNION ALL
    SELECT '코가 막', 10, '이비인후과' FROM DUAL UNION ALL
    SELECT '재채기', 8, '이비인후과' FROM DUAL UNION ALL
    SELECT '인후통', 10, '이비인후과' FROM DUAL UNION ALL
    SELECT '목이 아', 9, '이비인후과' FROM DUAL UNION ALL
    SELECT '목이 붓', 9, '이비인후과' FROM DUAL UNION ALL
    SELECT '귀가', 9, '이비인후과' FROM DUAL UNION ALL
    SELECT '이명', 10, '이비인후과' FROM DUAL UNION ALL

    -- 기침: 내과 관련 높음, 이비인후과 관련 높음, 가정의학과 겹침
    SELECT '기침', 8, '내과' FROM DUAL UNION ALL
    SELECT '기침', 6, '이비인후과' FROM DUAL UNION ALL
    SELECT '기침', 4, '가정의학과' FROM DUAL UNION ALL
    SELECT '가래', 8, '내과' FROM DUAL UNION ALL

    -- 발열: 내과 관련 높음, 가정의학과·소아청소년과 겹침
    SELECT '발열', 7, '내과' FROM DUAL UNION ALL
    SELECT '발열', 5, '가정의학과' FROM DUAL UNION ALL
    SELECT '발열', 4, '소아청소년과' FROM DUAL UNION ALL
    SELECT '열이 나', 7, '내과' FROM DUAL UNION ALL
    SELECT '열이 나', 5, '가정의학과' FROM DUAL UNION ALL
    SELECT '열이 나', 4, '소아청소년과' FROM DUAL UNION ALL

    -- 복통·설사·구토: 내과 전문·관련 높음, 가정의학과 겹침
    SELECT '복통', 10, '내과' FROM DUAL UNION ALL
    SELECT '복통', 4, '가정의학과' FROM DUAL UNION ALL
    SELECT '배가 아', 9, '내과' FROM DUAL UNION ALL
    SELECT '배가 아', 4, '가정의학과' FROM DUAL UNION ALL
    SELECT '설사', 9, '내과' FROM DUAL UNION ALL
    SELECT '설사', 4, '가정의학과' FROM DUAL UNION ALL
    SELECT '구토', 8, '내과' FROM DUAL UNION ALL
    SELECT '토할', 8, '내과' FROM DUAL UNION ALL

    -- 내과
    SELECT '속쓰림', 10, '내과' FROM DUAL UNION ALL
    SELECT '소화', 9, '내과' FROM DUAL UNION ALL
    SELECT '변비', 9, '내과' FROM DUAL UNION ALL
    SELECT '숨이 차', 8, '내과' FROM DUAL UNION ALL

    -- 감기·몸살·피로: 가정의학과 관련 높음, 내과 겹침
    SELECT '감기', 7, '가정의학과' FROM DUAL UNION ALL
    SELECT '감기', 5, '내과' FROM DUAL UNION ALL
    SELECT '몸살', 8, '가정의학과' FROM DUAL UNION ALL
    SELECT '몸살', 4, '내과' FROM DUAL UNION ALL
    SELECT '피로', 7, '가정의학과' FROM DUAL UNION ALL
    SELECT '피로', 4, '내과' FROM DUAL UNION ALL
    SELECT '피곤', 7, '가정의학과' FROM DUAL UNION ALL
    SELECT '피곤', 4, '내과' FROM DUAL UNION ALL

    -- 가정의학과
    SELECT '건강검진', 10, '가정의학과' FROM DUAL UNION ALL
    SELECT '예방접종', 9, '가정의학과' FROM DUAL UNION ALL
    SELECT '예방접종', 6, '소아청소년과' FROM DUAL UNION ALL

    -- 정형외과
    SELECT '허리', 10, '정형외과' FROM DUAL UNION ALL
    SELECT '무릎', 10, '정형외과' FROM DUAL UNION ALL
    SELECT '관절', 10, '정형외과' FROM DUAL UNION ALL
    SELECT '골절', 10, '정형외과' FROM DUAL UNION ALL
    SELECT '삐었', 10, '정형외과' FROM DUAL UNION ALL
    SELECT '어깨', 9, '정형외과' FROM DUAL UNION ALL
    SELECT '발목', 9, '정형외과' FROM DUAL UNION ALL
    SELECT '손목', 9, '정형외과' FROM DUAL UNION ALL
    SELECT '뼈', 8, '정형외과' FROM DUAL UNION ALL

    -- 피부과
    SELECT '발진', 10, '피부과' FROM DUAL UNION ALL
    SELECT '두드러기', 10, '피부과' FROM DUAL UNION ALL
    SELECT '여드름', 10, '피부과' FROM DUAL UNION ALL
    SELECT '습진', 10, '피부과' FROM DUAL UNION ALL
    SELECT '가려', 9, '피부과' FROM DUAL UNION ALL
    SELECT '탈모', 9, '피부과' FROM DUAL UNION ALL
    SELECT '물집', 8, '피부과' FROM DUAL UNION ALL
    SELECT '피부', 6, '피부과' FROM DUAL UNION ALL

    -- 안과
    SELECT '충혈', 10, '안과' FROM DUAL UNION ALL
    SELECT '시력', 10, '안과' FROM DUAL UNION ALL
    SELECT '눈곱', 10, '안과' FROM DUAL UNION ALL
    SELECT '다래끼', 10, '안과' FROM DUAL UNION ALL
    SELECT '눈이', 9, '안과' FROM DUAL UNION ALL
    SELECT '침침', 9, '안과' FROM DUAL UNION ALL
    SELECT '눈물', 8, '안과' FROM DUAL UNION ALL

    -- 소아청소년과: 환자가 아이임을 나타내는 표현
    SELECT '아이가', 10, '소아청소년과' FROM DUAL UNION ALL
    SELECT '아기', 10, '소아청소년과' FROM DUAL UNION ALL
    SELECT '어린이', 10, '소아청소년과' FROM DUAL UNION ALL
    SELECT '신생아', 10, '소아청소년과' FROM DUAL
) k
JOIN DEPARTMENT d ON d.DEPT_NAME = TRIM(k.DEPT_NAME);

COMMIT;

-- 확인: 진료과별 키워드 수
SELECT d.DEPT_NAME, COUNT(*) AS KEYWORD_CNT
FROM SYMPTOM_KEYWORD s JOIN DEPARTMENT d ON d.DEPT_ID = s.DEPT_ID
GROUP BY d.DEPT_NAME
ORDER BY d.DEPT_NAME;

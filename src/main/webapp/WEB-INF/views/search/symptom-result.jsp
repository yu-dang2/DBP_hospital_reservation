<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<c:set var="ctx" value="${pageContext.request.contextPath}" />
<!DOCTYPE html>
<html lang="ko">
<head>
  <jsp:include page="/WEB-INF/views/common/head.jsp"><jsp:param name="title" value="추천 진료과" /></jsp:include>
</head>
<body>
<jsp:include page="/WEB-INF/views/common/header.jsp" />
<main class="page">
  <div class="container-xl">

    <div class="crumb"><a href="${ctx}/">홈</a> › 증상으로 찾기</div>

    <form class="card-w d-flex flex-wrap gap-3 align-items-end mb-4" action="${ctx}/symptom" method="post">
      <input type="hidden" name="action" value="recommendDepartments">
      <div class="flex-grow-1">
        <label for="sym2" class="form-label">증상 입력</label>
        <textarea id="sym2" name="symptom" class="form-control" rows="2" maxlength="200" required><c:out value="${symptom}" /></textarea>
      </div>
      <button type="submit" class="btn btn-primary">다시 추천받기</button>
    </form>

    <c:choose>
      <c:when test="${noMatch}">
        <section class="card-w" aria-label="일치하는 진료과 없음">
          <p class="mb-3">입력하신 증상과 일치하는 진료과를 찾지 못했어요. 아래 전체 진료과에서 선택해 주세요.</p>
          <div class="d-flex flex-wrap gap-2">
            <c:forEach var="d" items="${departmentList}">
              <a href="${ctx}/doctor?action=listDoctors&amp;deptId=${d.deptId}" class="chip-link"><c:out value="${d.deptName}" /></a>
            </c:forEach>
          </div>
        </section>
      </c:when>
      <c:otherwise>
        <section aria-labelledby="recTitle">
          <h1 id="recTitle" class="mb-1" style="font-size:24px">추천 진료과</h1>
          <p class="text-muted-w mb-3">입력하신 증상과 관련이 높은 순서예요. 진료과를 선택하면 소속 의사를 볼 수 있어요.</p>
          <ol class="list-unstyled d-flex flex-column gap-3 mb-3">
            <c:forEach var="rec" items="${recommendList}" varStatus="st">
              <li class="card-w d-flex flex-wrap align-items-center gap-4 py-3 px-4">
                <span class="rank${st.first ? ' first' : ''}">${st.count}</span>
                <div class="fw-bold" style="font-size:19px;width:140px"><c:out value="${rec.department.deptName}" /></div>
                <div class="flex-grow-1" style="min-width:240px">
                  <div class="d-flex align-items-center gap-3 mb-2">
                    <%-- 점수 막대: 1위 점수를 100%로 놓고 비교 --%>
                    <fmt:formatNumber var="scoreText" value="${rec.score}" minFractionDigits="2" maxFractionDigits="2" />
                    <div class="score-bar" role="img" aria-label="유사도 점수 ${scoreText}점"><span style="width:<fmt:formatNumber value='${rec.score * 100 / recommendList[0].score}' maxFractionDigits='0' groupingUsed='false' />%"></span></div>
                    <span class="fw-semibold small text-nowrap">${scoreText}점</span>
                  </div>
                  <div class="d-flex flex-wrap align-items-center gap-2">
                    <span class="small-note">일치 증상</span>
                    <c:forEach var="kw" items="${rec.matchedKeywords}"><span class="chip"><c:out value="${kw}" /></span></c:forEach>
                  </div>
                </div>
                <a href="${ctx}/doctor?action=listDoctors&amp;deptId=${rec.department.deptId}" class="btn btn-outline-primary">의사 보기</a>
              </li>
            </c:forEach>
          </ol>
          <p class="small-note">추천 결과는 참고용이며, 정확한 진단은 의료진 상담이 필요합니다.</p>
        </section>
      </c:otherwise>
    </c:choose>
  </div>
</main>
</body>
</html>

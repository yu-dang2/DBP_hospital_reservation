<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<c:set var="ctx" value="${pageContext.request.contextPath}" />
<%-- 진료과 아이콘은 임시(이모지). 일러스트 아이콘이 정해지면 교체 --%>
<c:set var="deptIcons" value="${{'내과':'🩺','신경과':'🧠','이비인후과':'👂','정형외과':'🦴','피부과':'🧴','안과':'👁️','가정의학과':'🏠','소아청소년과':'🧸'}}" />
<!DOCTYPE html>
<html lang="ko">
<head>
  <jsp:include page="/WEB-INF/views/common/head.jsp"><jsp:param name="title" value="진료과·의사 찾기" /></jsp:include>
</head>
<body>
<jsp:include page="/WEB-INF/views/common/header.jsp" />
<main class="page">
  <div class="container-xl">

    <div class="crumb"><a href="${ctx}/">홈</a> › 진료과·의사 찾기</div>

    <form class="d-flex gap-2 align-items-center mb-4" action="${ctx}/doctor" method="get">
      <input type="hidden" name="action" value="searchDoctors">
      <label for="q" class="visually-hidden">검색어</label>
      <input id="q" name="keyword" type="search" class="form-control" placeholder="예: 신경과, 김○○" required>
      <button type="submit" class="btn btn-primary">검색</button>
    </form>

    <section aria-labelledby="deptTitle">
      <div class="section-title"><h2 id="deptTitle">진료과별로 찾기</h2></div>
      <c:choose>
        <c:when test="${empty departmentList}">
          <div class="card-w"><p class="mb-0">등록된 진료과가 없어요.</p></div>
        </c:when>
        <c:otherwise>
          <div class="dept-grid">
            <c:forEach var="d" items="${departmentList}">
              <a href="${ctx}/doctor?action=listDoctors&amp;deptId=${d.deptId}" class="dept-tile">
                <span class="dept-icon" aria-hidden="true">${empty deptIcons[d.deptName] ? '🏥' : deptIcons[d.deptName]}</span>
                <strong><c:out value="${d.deptName}" /></strong>
              </a>
            </c:forEach>
          </div>
        </c:otherwise>
      </c:choose>
    </section>
  </div>
</main>
</body>
</html>

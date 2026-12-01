<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<c:set var="ctx" value="${pageContext.request.contextPath}" />
<%-- 진료과별 의사 목록(department 있음)과 검색 결과(keyword 있음)에 함께 사용 --%>
<!DOCTYPE html>
<html lang="ko">
<head>
  <jsp:include page="/WEB-INF/views/common/head.jsp"><jsp:param name="title" value="${empty department ? '의사 검색' : department.deptName.concat(' 의사 목록')}" /></jsp:include>
</head>
<body>
<jsp:include page="/WEB-INF/views/common/header.jsp" />
<main class="page">
  <div class="container-xl">

    <div class="crumb">
      <a href="${ctx}/">홈</a> › <a href="${ctx}/department">진료과·의사 찾기</a> ›
      <c:choose>
        <c:when test="${not empty department}"><c:out value="${department.deptName}" /></c:when>
        <c:otherwise>검색</c:otherwise>
      </c:choose>
    </div>

    <div class="row g-4">
      <div class="col-lg-3">
        <nav class="card-w side-nav" aria-label="진료과 선택">
          <div class="label">진료과</div>
          <c:forEach var="d" items="${departmentList}">
            <a href="${ctx}/doctor?action=listDoctors&amp;deptId=${d.deptId}" ${d.deptId eq department.deptId ? 'class="active" aria-current="page"' : ''}><c:out value="${d.deptName}" /></a>
          </c:forEach>
        </nav>
      </div>

      <div class="col-lg-9">
        <form class="d-flex gap-2 align-items-center mb-3" action="${ctx}/doctor" method="get">
          <input type="hidden" name="action" value="searchDoctors">
          <label for="q2" class="visually-hidden">검색어</label>
          <input id="q2" name="keyword" type="search" class="form-control" value="<c:out value='${keyword}' />" placeholder="진료과 이름이나 의사 이름" required>
          <button type="submit" class="btn btn-primary text-nowrap">검색</button>
        </form>

        <p class="mb-3">
          <c:choose>
            <c:when test="${not empty department}"><strong><c:out value="${department.deptName}" /></strong></c:when>
            <c:otherwise><strong>'<c:out value="${keyword}" />'</strong> 검색 결과</c:otherwise>
          </c:choose>
          의사 ${fn:length(doctorList)}명
        </p>

        <c:choose>
          <c:when test="${empty doctorList}">
            <div class="card-w mb-3">
              <p class="mb-0">${empty message ? '이 진료과에 등록된 의사가 없어요.' : message} 다른 진료과를 선택하거나 다른 검색어로 찾아보세요.</p>
            </div>
          </c:when>
          <c:otherwise>
            <ul class="list-unstyled d-flex flex-column gap-3 mb-3">
              <c:forEach var="doc" items="${doctorList}">
                <li class="card-w d-flex flex-wrap align-items-center gap-4">
                  <div class="ph round" style="width:88px;height:88px">사진</div>
                  <div class="flex-grow-1">
                    <div class="d-flex align-items-baseline gap-2 mb-1">
                      <span class="fw-bold" style="font-size:19px"><c:out value="${doc.name}" /> 교수</span>
                      <span class="small-note"><c:out value="${doc.departmentName}" /></span>
                    </div>
                    <c:if test="${not empty doc.specialty}">
                      <div class="small">전문 분야 · <c:out value="${doc.specialty}" /></div>
                    </c:if>
                  </div>
                  <div class="d-flex gap-2">
                    <a href="${ctx}/doctor?action=viewDoctor&amp;doctorId=${doc.doctorId}" class="btn btn-line">상세 보기</a>
                    <a href="${ctx}${empty sessionScope.memberId ? '/login' : '/reservation?action=showReservationForm&doctorId='.concat(doc.doctorId)}" class="btn btn-primary">예약하기</a>
                  </div>
                </li>
              </c:forEach>
            </ul>
          </c:otherwise>
        </c:choose>

        <p class="small-note">진료과·의사 조회와 검색은 로그인 없이 이용할 수 있어요.</p>
      </div>
    </div>
  </div>
</main>
</body>
</html>

<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<c:set var="ctx" value="${pageContext.request.contextPath}"/>
<!DOCTYPE html>
<html lang="ko">
<head>
  <jsp:include page="/WEB-INF/views/common/head.jsp">
    <jsp:param name="title" value="홈"/>
  </jsp:include>
</head>
<body>
<jsp:include page="/WEB-INF/views/common/header.jsp"/>

<main class="page">
  <div class="container-xl">

    <c:if test="${not empty infoMessage}">
      <div class="notice mb-4"><c:out value="${infoMessage}"/></div>
    </c:if>
    <c:if test="${not empty errorMessage}">
      <div class="notice danger mb-4"><c:out value="${errorMessage}"/></div>
    </c:if>

    <c:choose>
      <%-- 로그인 상태 --%>
      <c:when test="${not empty member}">
        <div class="card-w mb-4">
          <h1 class="mb-4"><c:out value="${member.name}"/>님, 안녕하세요.</h1>

          <div class="section-title">
            <h2>다가오는 예약</h2>
            <a href="${ctx}/members/me">마이페이지에서 전체 보기</a>
          </div>

          <c:choose>
            <c:when test="${empty upcomingReservations}">
              <p class="text-muted-w mb-0">예정된 예약이 없습니다.</p>
            </c:when>
            <c:otherwise>
              <c:forEach var="r" items="${upcomingReservations}">
                <div class="list-row">
                  <span class="chip on">
                    <fmt:formatDate value="${r.reservationDate}" pattern="yyyy.MM.dd HH:mm"/>
                  </span>
                  <span><c:out value="${r.doctorName}"/> 의사</span>
                </div>
              </c:forEach>
            </c:otherwise>
          </c:choose>
        </div>
      </c:when>

      <%-- 비로그인 상태 --%>
      <c:otherwise>
        <section class="hero mb-4">
          <div class="fr">
            <h1 class="mb-2">딱맞닥 병원 진료 예약</h1>
            <p class="mb-4">진료과와 의사를 찾고 원하는 시간에 진료를 예약해 보세요.
              로그인하면 예약 내역과 진료기록을 확인할 수 있습니다.</p>
            <div class="d-flex gap-2">
              <a class="btn btn-light" href="${ctx}/login">로그인</a>
              <a class="btn btn-line" href="${ctx}/members/new">회원가입</a>
            </div>
          </div>
        </section>
      </c:otherwise>
    </c:choose>

    <div class="row g-4">
      <div class="col-md-6">
        <a class="card-w dept-card" href="${ctx}/department/list">
          <div class="dept-icon">🏥</div>
          <div>
            <h2 class="mb-1">진료과·의사 찾기</h2>
            <p class="small-note mb-0">진료과별 의사 목록과 진료 시간표를 확인합니다.</p>
          </div>
        </a>
      </div>
      <div class="col-md-6">
        <a class="card-w dept-card" href="${ctx}/symptom/recommend">
          <div class="dept-icon">🩺</div>
          <div>
            <h2 class="mb-1">증상으로 진료과 찾기</h2>
            <p class="small-note mb-0">증상을 입력하면 관련 진료과를 추천해 드립니다.</p>
          </div>
        </a>
      </div>
    </div>

  </div>
</main>
</body>
</html>
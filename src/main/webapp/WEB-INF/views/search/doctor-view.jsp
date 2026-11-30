<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<fmt:setLocale value="ko_KR" />
<c:set var="ctx" value="${pageContext.request.contextPath}" />
<c:set var="dayNames" value="${{'MONDAY':'월','TUESDAY':'화','WEDNESDAY':'수','THURSDAY':'목','FRIDAY':'금','SATURDAY':'토','SUNDAY':'일'}}" />
<jsp:useBean id="now" class="java.util.Date" />
<!DOCTYPE html>
<html lang="ko">
<head>
  <jsp:include page="/WEB-INF/views/common/head.jsp"><jsp:param name="title" value="${doctor.name} 교수" /></jsp:include>
</head>
<body>
<jsp:include page="/WEB-INF/views/common/header.jsp" />
<main class="page">
  <div class="container-xl">

    <div class="crumb">
      <a href="${ctx}/">홈</a> ›
      <a href="${ctx}/doctor?action=listDoctors&amp;deptId=${doctor.deptId}"><c:out value="${doctor.departmentName}" /></a> ›
      <c:out value="${doctor.name}" /> 교수
    </div>

    <section class="card-w p-4 p-lg-5 d-flex flex-wrap gap-4 mb-4">
      <div class="ph" style="width:160px;height:200px">프로필 사진</div>
      <div class="flex-grow-1">
        <div class="d-flex align-items-center gap-2 mb-3">
          <h1><c:out value="${doctor.name}" /> 교수</h1>
          <span class="text-muted-w" style="font-size:16px"><c:out value="${doctor.departmentName}" /></span>
        </div>
        <dl class="row mb-0 small">
          <dt class="col-sm-2 text-muted-w fw-normal">전문 분야</dt>
          <dd class="col-sm-10 d-flex gap-2 flex-wrap">
            <c:choose>
              <c:when test="${empty doctor.specialty}">-</c:when>
              <c:otherwise>
                <c:forEach var="sp" items="${fn:split(doctor.specialty, ',')}">
                  <span class="chip"><c:out value="${fn:trim(sp)}" /></span>
                </c:forEach>
              </c:otherwise>
            </c:choose>
          </dd>
          <dt class="col-sm-2 text-muted-w fw-normal">약력</dt>
          <dd class="col-sm-10" style="white-space:pre-line"><c:out value="${empty doctor.bio ? '-' : doctor.bio}" /></dd>
        </dl>
      </div>
      <%-- 비로그인이면 로그인 화면으로 이동 --%>
      <div class="align-self-end"><a href="${ctx}${empty sessionScope.memberId ? '/login' : '/reservation?action=showReservationForm&doctorId='.concat(doctor.doctorId)}" class="btn btn-primary btn-lg px-4">이 의사에게 예약하기</a></div>
    </section>

    <section class="card-w p-4" aria-labelledby="ttTitle">
      <h2 id="ttTitle" class="mb-3">진료 시간표</h2>
      <c:choose>
        <c:when test="${empty doctor.schedules}">
          <p class="small-note">등록된 진료 시간이 없어요.</p>
        </c:when>
        <c:otherwise>
          <div class="table-responsive">
            <table class="table table-w timetable align-middle mb-0">
              <thead>
                <tr>
                  <c:forEach var="s" items="${doctor.schedules}">
                    <th scope="col" class="text-center"><c:out value="${empty dayNames[s.dayOfWeek] ? s.dayOfWeek : dayNames[s.dayOfWeek]}" /></th>
                  </c:forEach>
                </tr>
              </thead>
              <tbody>
                <tr>
                  <c:forEach var="s" items="${doctor.schedules}">
                    <td class="text-center ${s.dayOff ? 'off' : 'on'}">${s.dayOff ? '휴무' : s.startTime.concat('–').concat(s.endTime)}</td>
                  </c:forEach>
                </tr>
              </tbody>
            </table>
          </div>
        </c:otherwise>
      </c:choose>

      <%-- 오늘 이후의 휴진만 안내 --%>
      <c:forEach var="off" items="${doctor.offs}">
        <c:if test="${off.offDate.time + 86400000 > now.time}">
          <div class="notice mt-3"><strong>휴진 안내</strong> <fmt:formatDate value="${off.offDate}" pattern="M월 d일(E)" /> 휴진<c:if test="${not empty off.reason}"> · <c:out value="${off.reason}" /></c:if></div>
        </c:if>
      </c:forEach>
    </section>
  </div>
</main>
</body>
</html>

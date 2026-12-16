<%@ page language="java" contentType="text/html; charset=UTF-8"
	pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="jakarta.tags.core"%>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt"%>
<!DOCTYPE html>
<html lang="ko">
<head>
<jsp:include page="/WEB-INF/views/common/head.jsp">
	<jsp:param name="title" value="진료 스케줄 관리" />
</jsp:include>
</head>
<body>
	<jsp:include page="/WEB-INF/views/common/admin-header.jsp">
		<jsp:param name="menu" value="schedule" />
	</jsp:include>

	<main class="page">
		<div class="container-xl">

			<h1 class="mb-3">진료 스케줄 관리</h1>

			<!-- 의사 선택 -->
			<form class="card-w d-flex flex-wrap gap-3 align-items-end py-3 mb-4"
				action="${pageContext.request.contextPath}/admin/schedule"
				method="get">
				<input type="hidden" name="action" value="showSchedule">
				<div>
					<label for="doctorId" class="form-label small">의사</label> <select
						id="doctorId" name="doctorId" class="form-select"
						style="width: 220px">
						<option value="">의사를 선택해 주세요</option>
						<c:forEach var="d" items="${doctorList}">
							<option value="${d.doctorId}" ${doctor.doctorId eq d.doctorId ? 'selected' : ''}>
								<c:out value="${d.departmentName} · ${d.name}"/>
							</option>
						</c:forEach>
					</select>
				</div>
				<button type="submit" class="btn btn-line">조회</button>
				<p class="small-note pb-2 mb-0">예약 가능 시간은 이 스케줄을 30분 단위로 나눠
					계산돼요.</p>
			</form>
			<form class="d-flex gap-2 align-items-end mb-3"
				action="${pageContext.request.contextPath}/admin/schedule"
				method="post">
				<input type="hidden" name="action" value="syncHolidays">
				<input type="hidden" name="doctorId" value="${doctor.doctorId}">
				
				<label for="year" class="form-label small">연도</label>
				<input id="year" name="year" type="number" class="form-control" required >
				<label for="month" class="form-label small">월</label>
				<input id="month" name="month" type="number" class="form-control" required min="1" max="12">
				
				<button type="submit" class="btn btn-outline-primary">공휴일 등록</button>
			</form>

			<c:if test="${not empty errorMessage}">
				<div class="alert alert-danger" role="alert">
					<c:out value="${errorMessage}" />
				</div>
			</c:if>
			<c:if test="${not empty param.synced}">
	    		<c:choose>
	        		<c:when test="${param.synced > 0}">
	            		<div class="alert alert-success" role="alert">
	                		새로 등록된 휴진 <c:out value="${param.synced}"/>개를 추가했습니다.
	            		</div>
	        		</c:when>
	        	<c:otherwise>
	            	<div class="alert alert-info" role="alert">새로 추가된 휴진이 없어요.</div>
        			</c:otherwise>
    			</c:choose>
			</c:if>
			<c:if test="${empty doctor}">
				<div class="card-w dashed text-center text-muted-w py-5">의사를 먼저 조회하세요</div>
			</c:if>

			<c:if test="${not empty doctor }">
				<div class="row g-4">

					<!-- 요일별 진료 시간 -->
					<div class="col-lg-7">
						<section class="card-w">
							<h2 style="font-size: 17px" class="mb-3">
								<c:out value="${doctor.departmentName } · ${doctor.name }" />
								요일별 진료 시간
							</h2>

							<c:forEach var="s" items="${doctor.schedules}">
								<form
									class="d-flex flex-wrap align-items-center gap-3 py-2 border-top"
									action="${pageContext.request.contextPath}/admin/schedule"
									method="post">
									<input type="hidden" name="action" value="updateSchedule">
									<input type="hidden" name="scheduleId" value="${s.scheduleId}">
									<input type="hidden" name="doctorId" value="${doctor.doctorId}">

									<strong style="width: 30px"> <c:choose>
											<c:when test="${s.dayOfWeek eq '1' }">월</c:when>
											<c:when test="${s.dayOfWeek eq '2' }">화</c:when>
											<c:when test="${s.dayOfWeek eq '3' }">수</c:when>
											<c:when test="${s.dayOfWeek eq '4' }">목</c:when>
											<c:when test="${s.dayOfWeek eq '5' }">금</c:when>
											<c:when test="${s.dayOfWeek eq '6' }">토</c:when>
											<c:when test="${s.dayOfWeek eq '7' }">일</c:when>
											<c:otherwise><c:out value="${s.dayOfWeek}"/></c:otherwise>
										</c:choose>
									</strong>
									<div class="form-check m-0">
										<input class="form-check-input" type="checkbox" name="dayOff"
											id="dayOff-${s.scheduleId}" ${s.dayOff ? 'checked' : ''}>
										<label class="form-check-label small"
											for="dayOff-${s.scheduleId}">휴무</label>
									</div>
									<input type="time" name="startTime" class="form-control"
										style="width: 130px" value="${s.startTime}"> <span>~</span>
									<input type="time" name="endTime" class="form-control"
										style="width: 130px" value="${s.endTime}">
									<button type="submit" class="btn btn-primary btn-sm">저장</button>
								</form>
							</c:forEach>

							<c:if test="${empty doctor.schedules}">
								<p class="small-note mt-2 mb-0">등록된 진료 시간이 없어요.</p>
							</c:if>
						</section>
					</div>

					<!-- 휴진일 -->
					<div class="col-lg-5">
						<section class="card-w">
							<h2 style="font-size: 17px" class="mb-3">휴진일</h2>

							<form class="d-flex gap-2 align-items-end mb-3"
								action="${pageContext.request.contextPath}/admin/schedule"
								method="post">
								<input type="hidden" name="action" value="createOff"> <input
									type="hidden" name="doctorId" value="${doctor.doctorId}">


								<div>
									<label for="offDate" class="form-label small">날짜</label> 
									<input id="offDate" name="offDate" type="date" class="form-control" style="width: 150px">
								</div>
								<div class="flex-grow-1">
									<label for="reason" class="form-label small">사유</label>
									<input id="reason" name="reason" type="text" class="form-control">
								</div>
								<button type="submit" class="btn btn-outline-primary">추가</button>
							</form>

							<ul class="list-unstyled mb-2">
								<c:forEach var="off" items="${doctor.offs}">
									<li
										class="d-flex align-items-center gap-2 py-2 border-top small">
										<strong style="width: 130px"><fmt:formatDate
												value="${off.offDate}" pattern="yyyy-MM-dd (E)" /></strong> 
												<span class="flex-grow-1"> <c:out value="${off.reason}" />
									</span>
									<c:choose>
										<c:when test="${off.source eq 'HOLIDAY_API'}">
											<span class="chip" style="height: 24px; font-size: 12px">공휴일 API</span>
										</c:when>
										<c:otherwise>
										<form
											action="${pageContext.request.contextPath}/admin/schedule"
											method="post" class="m-0">
											<button type="submit" class="btn btn-line btn-sm">삭제</button>
											<input type="hidden" name="action" value="deleteOff">
											<input type="hidden" name="offId" value="${off.offId}">
											<input type="hidden" name="doctorId"
												value="${doctor.doctorId}">
										</form>
										</c:otherwise>
									</c:choose> 
									</li>
								</c:forEach>
							</ul>
							<p class="small-note mb-0">공휴일 등록 버튼을 불러올 수 있습니다.</p>
						</section>
					</div>

				</div>
			</c:if>

		</div>
	</main>
</body>
</html>
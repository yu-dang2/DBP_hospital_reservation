<%@ page language="java" contentType="text/html; charset=UTF-8"
	pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="jakarta.tags.core"%>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt"%>
<%-- UI 디자인(HTML·CSS 구조)은 AI 도움을 받아 작성, 데이터 연결은 직접 작성 --%>
<jsp:useBean id="now" class="java.util.Date" />
<fmt:setLocale value="ko_KR" />
<!DOCTYPE html>
<html lang="ko">
<head>
<jsp:include page="/WEB-INF/views/common/head.jsp">
	<jsp:param name="title" value="관리자 예약 현황" />
</jsp:include>
</head>
<body>
	<jsp:include page="/WEB-INF/views/common/admin-header.jsp">
		<jsp:param name="menu" value="reservation" />
	</jsp:include>

	<main class="page">
		<div class="container-xl">

			<!-- 제목 + 검색 -->
			<div
				class="d-flex flex-wrap justify-content-between align-items-end gap-3 mb-4">
				<div>
					<h1>예약 현황</h1>
					<div class="text-muted-w mt-1">
						<c:choose>
							<c:when test="${not empty param.searchDate}">
								<c:out value="${param.searchDate}" />
							</c:when>
							<c:otherwise>
								<fmt:formatDate value="${now}" pattern="yyyy년 M월 d일(E)" />
							</c:otherwise>
						</c:choose>
					</div>
				</div>
				<form class="d-flex flex-wrap gap-2 align-items-end"
					action="${pageContext.request.contextPath}/admin/reservation"
					method="get">
					<input type="hidden" name="action" value="listReservations">
					<div>
						<label for="searchDate" class="form-label small">날짜</label>
						<input id="searchDate" name="searchDate" type="date" class="form-control" value="<c:out value='${param.searchDate}'/ >">
					</div>
					<div>
						<label for="searchDoctorId" class="form-label small">의사</label>
						<select id="searchDoctorId" name="searchDoctorId" class="form-select" style="width: 180px">
							<option value="${d.doctorId}" ${param.searchDoctorId eq d.doctorId.toString() ? 'selected' : '' }>전체</option>
							<c:forEach var="d" items="${doctorList}">
								<option value="${d.doctorId}"><c:out value="${d.departmentName}·${d.name }"/></option>
							</c:forEach>
						</select>
					</div>
					<div>
						<label for="searchStatus" class="form-label small">상태</label> <select
							id="searchStatus" name="searchStatus" class="form-select"
							style="width: 130px">
							<option value="">전체</option>
							<option value="RESERVED" ${param.searchStatus eq 'RESERVED' ? 'selected' : '' }>예약완료</option>
							<option value="COMPLETED" ${param.searchStatus eq 'COMPLETED' ? 'selected' : '' }>진료완료</option>
							<option value="CANCELED" ${param.searchStatus eq 'CANCELED' ? 'selected' : '' }>취소</option>
							<option value="NOSHOW" ${param.searchStatus eq 'NOSHOW' ? 'selected' : '' }>노쇼</option>
						</select>
					</div>
					<button type="submit" class="btn btn-line">조회</button>
				</form>
			</div>

			<!-- 오류 메시지 (TODO: 있을 때만 보이게) -->
			<c:if test="${not empty errorMessage}">
				<div class="alert alert-danger" role="alert">
					<c:out value="${errorMessage}" />
				</div>
			</c:if>


			<!-- 상태별 건수 -->
			<c:set var="waitCount" value="0" />
			<c:set var="doneCount" value="0" />
			<c:set var="noshowCount" value="0" />
			<c:forEach var="r" items="${reservationList}">
				<c:if test="${r.status eq 'RESERVED'}">
					<c:set var="waitCount" value="${waitCount + 1}" />
				</c:if>
				<c:if test="${r.status eq 'COMPLETED'}">
					<c:set var="doneCount" value="${doneCount + 1}" />
				</c:if>
				<c:if test="${r.status eq 'NOSHOW'}">
					<c:set var="noshowCount" value="${noshowCount+ 1}" />
				</c:if>
			</c:forEach>
			<div class="row g-3 mb-4">
				<div class="col-6 col-lg-3">
					<div class="card-w stat">
						<span class="small-note">전체 예약</span><strong
							style="color: var(--text)">${reservationList.size()}</strong>
					</div>
				</div>
				<div class="col-6 col-lg-3">
					<div class="card-w stat">
						<span class="small-note">진료 대기</span><strong
							style="color: var(--ac)">${waitCount}</strong>
					</div>
				</div>
				<div class="col-6 col-lg-3">
					<div class="card-w stat">
						<span class="small-note">진료완료</span><strong
							style="color: var(--ok)">${doneCount}</strong>
					</div>
				</div>
				<div class="col-6 col-lg-3">
					<div class="card-w stat">
						<span class="small-note">노쇼</span><strong
							style="color: var(--danger)">${noshowCount}</strong>
					</div>
				</div>
			</div>

			<!-- 예약 없을 때 (TODO: 목록이 비었을 때만) -->
			<c:if test="${empty reservationList}">
				<div class="card-w dashed text-center text-muted-w py-5">조건에
					맞는 예약이 없어요.</div>
			</c:if>
			<!-- 예약 표 -->
			<c:if test="${not empty  reservationList}">
				<section class="card-w flush">
					<div class="table-responsive">
						<table class="table table-w mb-0">
							<thead>
								<tr>
									<th scope="col">시간</th>
									<th scope="col">의사</th>
									<th scope="col">환자</th>
									<th scope="col">상태</th>
									<th scope="col">처리</th>
								</tr>
							</thead>
							<tbody>
								<c:forEach var="r" items="${reservationList}">
									<tr>
										<td class="fw-semibold"><fmt:formatDate
												value="${r.reservationDate}" pattern="HH:mm" /></td>
										<td><c:out value="${r.doctor.name }"/></td>
										<td><c:out value="${r.member.name}"/></td>
										<td><c:choose>
												<c:when test="${r.status eq 'RESERVED'}">
													<span class="status s-wait">예약완료</span>
												</c:when>
												<c:when test="${r.status eq 'COMPLETED'}">
													<span class="status s-done">진료완료</span>
												</c:when>
												<c:when test="${r.status eq 'NOSHOW'}">
													<span class="status s-noshow">노쇼</span>
												</c:when>
												<c:otherwise>
													<span class="status s-cancel">취소</span>
												</c:otherwise>
											</c:choose></td>
										<td><c:choose>
												<c:when test="${r.status eq 'RESERVED'}">
													<form
														action="${pageContext.request.contextPath}/admin/reservation"
														method="post" class="d-flex gap-1 m-0">
														<input type="hidden" name="action" value="changeStatus">
														<input type="hidden" name="reservationId" value="${r.reservationId}">
														<input type="hidden" name="searchDate" value="<c:out value='${param.searchDate}'/>">
														<input type="hidden" name="searchDoctorId" value="<c:out value='${param.searchDoctorId}'/>">
														<input type="hidden" name="searchStatus" value="<c:out value='${param.searchStatus}'/>">
														<button type="submit" name="status" value="COMPLETED"
															class="btn btn-outline-primary btn-sm">진료완료</button>
														<button type="submit" name="status" value="NOSHOW"
															class="btn btn-line btn-sm" style="color: var(--danger)">노쇼</button>
													</form>
												</c:when>
												<c:when test="${r.status eq 'COMPLETED'}">
													<a
														href="${pageContext.request.contextPath}/admin/reservation/?action=showRecordForm&reservationId=${r.reservationId}"
														class="btn btn-primary btn-sm">진료기록 등록</a>
												</c:when>
												<c:otherwise>
													<span class="small-note">—</span>
												</c:otherwise>
											</c:choose></td>
									</tr>
								</c:forEach>

							</tbody>
						</table>
					</div>
				</section>
			</c:if>

		</div>
	</main>
</body>
</html>
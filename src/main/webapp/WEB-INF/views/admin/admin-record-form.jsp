<%@ page language="java" contentType="text/html; charset=UTF-8"
	pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="jakarta.tags.core"%>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt"%>
<%-- UI 디자인(HTML·CSS 구조)은 AI 도움을 받아 작성, 데이터 연결은 직접 작성 --%>
<!DOCTYPE html>
<html lang="ko">
<head>
<jsp:include page="/WEB-INF/views/common/head.jsp">
	<jsp:param name="title" value="진료기록 등록" />
</jsp:include>
</head>
<body>
	<jsp:include page="/WEB-INF/views/common/admin-header.jsp">
		<jsp:param name="menu" value="reservation" />
	</jsp:include>

	<main class="page">
		<div class="container-xl" style="max-width: 640px">
			<form class="card-w d-flex flex-column gap-3" action="${pageContext.request.contextPath}/admin/reservation" method="post">
				<input type="hidden" name="action" value="createRecord">
				<input type="hidden" name="reservationId" value="${reservation.reservationId}">
			
			<h1 style="font-size: 20px">진료기록 등록</h1>
			<div class="small-note">
				<c:out value="${reservation.member.name}" /> ·
    			<fmt:formatDate value="${reservation.reservationDate}" pattern="yyyy-MM-dd HH:mm" /> ·
    			<c:out value="${reservation.doctor.name}" />
			</div>

			<c:if test="${not empty errorMessage}">
				<div class="alert alert-danger" role="alert">
					<c:out value="${errorMessage}" />
				</div>
			</c:if>

			<div>
				<label for="diagnosis" class="form-label">진단 내용</label>
				<textarea id="diagnosis" name="diagnosis" class="form-control" rows="4"><c:out value="${diagnosis}" /></textarea>
			</div>
			<div>
				<label for="prescription" class="form-label">처방·소견</label>
				<textarea id="prescription" name="prescription" class="form-control" rows="4"><c:out value="${prescription}" /></textarea>
			</div>

			<div class="d-flex gap-2">
				<a href="${pageContext.request.contextPath}/admin/reservation?action=listReservations" class="btn btn-line flex-fill">목록으로</a>

				<button type="submit" class="btn btn-primary flex-fill">저장</button>
			</div>
			<p class="small-note mb-0">진료완료 처리한 예약에만 등록할 수 있어요.</p>
			</form>

		</div>
	</main>
</body>
</html>
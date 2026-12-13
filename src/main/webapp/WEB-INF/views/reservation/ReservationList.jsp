<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="jakarta.tags.core"%>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt"%>
<!DOCTYPE html>
<html lang="ko">
<head>
<meta charset="UTF-8">

<jsp:include page="/WEB-INF/views/common/head.jsp">
	<jsp:param name="title" value="예약 내역" />
</jsp:include>

<link rel="stylesheet"
	href="${pageContext.request.contextPath}/resources/css/style.css">
</head>
<body>

	<jsp:include page="/WEB-INF/views/common/header.jsp" />

	<main class="page">
		<div class="container">
			<div class="row g-4">
				<!-- 왼쪽 메뉴 -->
				<aside class="col-lg-3">
					<div class="card-w side-nav">
						<div class="label">마이페이지</div>

						<a href="${pageContext.request.contextPath}/members/me"> 마이페이지
							홈 </a> <a
							href="${pageContext.request.contextPath}/reservation?action=listReservations"
							class="active"> 예약 내역 </a> <a href="#">진료 기록</a> <a
							href="${pageContext.request.contextPath}/members/me/edit">
							회원정보 수정 </a> <a
							href="${pageContext.request.contextPath}/members/me/withdraw"
							class="danger"> 회원 탈퇴 </a>
					</div>
				</aside>

				<!-- 예약 내역 -->
				<section class="col-lg-9">
					<h1 class="mb-4">예약 내역</h1>

					<!-- 예약 취소 실패 메시지 -->
					<c:if test="${not empty errorMessage}">
						<div class="alert alert-danger" role="alert">
							<c:out value="${errorMessage}" />
						</div>
					</c:if>

					<div class="row g-4">

						<!-- 예약 목록 -->
						<div class="col-xl-8">
							<div class="card-w flush">
								<div class="tabs-w">
									<button type="button" class="active" data-filter="all">전체</button>
									<button type="button" data-filter="RESERVED">예약완료</button>
									<button type="button" data-filter="COMPLETED">진료완료</button>
									<button type="button" data-filter="CANCELED">취소</button>
								</div>

								<div class="table-responsive">
									<table class="table table-w">
										<thead>
											<tr>
												<th>진료 일시</th>
												<th>진료과 · 의사</th>
												<th>상태</th>
												<%--<th>관리</th>--%>
											</tr>
										</thead>
										<tbody id="reservationTbody">
											<c:choose>
												<c:when test="${empty reservationList}">
													<tr data-status="${reservation.status.code}">
												</c:when>

												<c:otherwise>
													<c:forEach var="reservation" items="${reservationList}">

														<fmt:formatDate value="${reservation.reservationDate}"
															pattern="yyyy.MM.dd HH:mm" var="formattedDate" />

														<fmt:formatDate value="${reservation.reservationDate}"
															pattern="yyyy-MM-dd'T'HH:mm:ss" var="isoDate" />

														<c:set var="reservationTimestamp"
															value="${reservation.reservationDate.time}" />

														<fmt:formatDate value="${reservation.createdAt}"
															pattern="M월 d일(EEE)" var="createdDate" />

														<tr class="reservation-row"
															data-reservation-id="${reservation.reservationId}"
															data-reservation-date="${reservationTimestamp}"
															data-display-date="${formattedDate}"
															data-created-at="${createdDate}"
															data-department="<c:out value='${reservation.doctor.departmentName}'/>"
															data-doctor="<c:out value='${reservation.doctor.name}'/>"
															data-status="${reservation.status}">

															<td>${formattedDate}</td>

															<td>${reservation.doctor.departmentName}·
																${reservation.doctor.name}</td>

															<td><span class="status"> <c:choose>
																		<c:when test="${reservation.status == 'CANCELED'}">
																			<span style="color: #dc3545; font-weight: 600;">취소</span>
																		</c:when>
																		<c:when test="${reservation.status == 'RESERVED'}">
																			<span>예약완료</span>
																		</c:when>
																		<c:when test="${reservation.status == 'COMPLETED'}">
																			<span>진료완료</span>
																		</c:when>
																		<c:when test="${reservation.status == 'NOSHOW'}">
																			<span>노쇼</span>
																		</c:when>
																		<c:otherwise>알 수 없음</c:otherwise>
																	</c:choose>
															</span></td>

															<td>
																<%-- 변경·취소는 나중에 연결 --%>
															</td>
														</tr>

													</c:forEach>
												</c:otherwise>
											</c:choose>
										</tbody>
									</table>
								</div>

							</div>
						</div>

						<!-- 선택한 예약 상세 -->
						<aside class="col-xl-4">
							<div class="card-w">
								<h2 class="mb-3">예약 상세</h2>

								<div class="kv">
									<span>예약번호</span> <span id="detailReservationId">예약을
										선택해주세요.</span>
								</div>

								<div class="kv">
									<span>일시</span> <span id="detailReservationDate">-</span>
								</div>

								<div class="kv">
									<span>진료과·의사</span> <span id="detailDoctor">-</span>
								</div>

								<div class="kv">
									<span>예약한 날</span> <span id="detailCreatedAt">-</span>
								</div>

								<div class="kv">
									<span>상태</span> <span id="detailStatus">-</span>
								</div>

								<div class="d-flex gap-2 mt-3">
									<button type="button" id="updateReservationBtn"
										class="btn btn-line flex-fill" disabled>일시 변경</button>

									<button type="button" id="cancelReservationBtn"
										class="btn btn-danger-line flex-fill" disabled>예약 취소
									</button>
								</div>

								<p class="small-note mt-3">변경·취소는 진료 24시간 전까지 가능해요.</p>
							</div>
						</aside>

					</div>
				</section>
			</div>
		</div>
	</main>
	<script>
const tbody = document.getElementById("reservationTbody");
const filterButtons = document.querySelectorAll(".tabs-w button");

filterButtons.forEach(button => {
    button.addEventListener("click", () => {
        filterButtons.forEach(tab => tab.classList.remove("active"));
        button.classList.add("active");

        const filter = button.dataset.filter;

        tbody.querySelectorAll("tr").forEach(row => {
            row.style.display =
                filter === "all" || row.dataset.status === filter
                    ? ""
                    : "none";
        });
    });
});

//예약 목록 클릭 시 오른쪽 상세 정보 표시

const reservationRows = document.querySelectorAll(".reservation-row");
const updateButton = document.getElementById("updateReservationBtn");
const cancelButton = document.getElementById("cancelReservationBtn");

function updateActionButtons(reservationTimestamp, status) {
    const now = Date.now();
    const appointmentTime = Number(reservationTimestamp);

    const remainingTime = appointmentTime - now;
    const requiredTime = 24 * 60 * 60 * 1000;

    const canChangeOrCancel =
        status === "RESERVED" &&
        remainingTime >= requiredTime;

    updateButton.disabled = !canChangeOrCancel;
    cancelButton.disabled = !canChangeOrCancel;
}

let selectedReservationId = null;

const contextPath = "${pageContext.request.contextPath}";

// 예약 행 클릭 이벤트
reservationRows.forEach(row => {

    row.addEventListener("click", () => {

        // 기존 선택 표시 제거
        reservationRows.forEach(item => {
            item.classList.remove("selected");
        });

        // 클릭한 행 선택
        row.classList.add("selected");

        // 선택된 예약 ID 저장
        selectedReservationId = row.dataset.reservationId;
        updateActionButtons(
        	    row.dataset.reservationDate,
        	    row.dataset.status
        	);

        // 예약 상세 정보 갱신
        document.getElementById("detailReservationId").textContent =
            row.dataset.reservationId;

        document.getElementById("detailReservationDate").textContent =
            row.dataset.displayDate;

        document.getElementById("detailDoctor").textContent =
            row.dataset.department + " · " + row.dataset.doctor;

        document.getElementById("detailCreatedAt").textContent =
            row.dataset.createdAt;

        const statusNames = {
            RESERVED: "예약완료",
            COMPLETED: "진료완료",
            CANCELED: "취소",
            NOSHOW: "노쇼"
        };

        document.getElementById("detailStatus").textContent =
            statusNames[row.dataset.status] || "알 수 없음";

    });

});

//예약 취소 버튼 클릭
document.getElementById("cancelReservationBtn").addEventListener("click", () => {

    if (!selectedReservationId) {
        alert("취소할 예약을 먼저 선택해주세요.");
        return;
    }

    if (!confirm("정말 예약을 취소하시겠습니까?")) {
        return;
    }

    const form = document.createElement("form");
    form.method = "POST";
    form.action = contextPath + "/reservation";

    const actionInput = document.createElement("input");
    actionInput.type = "hidden";
    actionInput.name = "action";
    actionInput.value = "cancelReservation";

    const reservationIdInput = document.createElement("input");
    reservationIdInput.type = "hidden";
    reservationIdInput.name = "reservationId";
    reservationIdInput.value = selectedReservationId;

    form.appendChild(actionInput);
    form.appendChild(reservationIdInput);

    document.body.appendChild(form);
    form.submit();
});

// 일시 변경 버튼 클릭 이벤트
document.getElementById("updateReservationBtn").addEventListener("click", () => {

    if (!selectedReservationId) {
        alert("예약을 먼저 선택해주세요.");
        return;
    }

    location.href = contextPath
        + "/reservation?action=showUpdateForm&reservationId="
        + selectedReservationId;

});
</script>
</body>
</html>
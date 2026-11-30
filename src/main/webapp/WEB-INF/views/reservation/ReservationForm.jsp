<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html>
<html lang="ko">
<head>
<jsp:include page="/WEB-INF/views/common/head.jsp">
	<jsp:param name="title" value="진료 예약" />
</jsp:include>
</head>
<body>
	<%-- 공통 헤더 --%>
	<jsp:include page="/WEB-INF/views/common/header.jsp" />

	<main class="page">
		<div class="container-xl">
			<%-- 진료 정보 / 달력 / 시간 선택 --%>
			<div class="row g-3">

				<%-- 왼쪽: 진료 정보 --%>
				<div class="col-12 col-lg-3">
					<section class="card-w h-100">
						<div class="kv">
							<span>진료과</span>
							<div>
								<select id="departmentId" name="departmentId">
									<c:forEach var="department" items="${departments}">
										<option value="${department.deptId}"
											${department.deptId == selectedDeptId ? 'selected' : ''}>
											${department.deptName}</option>
									</c:forEach>
								</select>
							</div>
						</div>


						<div class="kv">
							<span>의사</span>
							<div>
								<select id="doctorId" name="doctorId">
									<c:forEach var="doctor" items="${doctors}">
										<option value="${doctor.doctorId}">${doctor.name}</option>
									</c:forEach>
								</select>
							</div>
						</div>

						<hr>

						<p class="small-note mb-2">화/목요일은 오후(13:30-17:30), 나머지 요일은 오전에
							진료해요.</p>
						<p class="small-note">예약은 30분 단위예요.</p>
					</section>
				</div>

				<%-- 가운데: 날짜 선택 --%>
				<div class="col-12 col-lg-5">
					<section class="card-w h-100">

						<div
							class="d-flex justify-content-between align-items-center mb-3">
							<button type="button" class="btn btn-line btn-sm" id="prevMonth">‹</button>
							<strong id="monthLabel"></strong>
							<button type="button" class="btn btn-line btn-sm" id="nextMonth">›</button>
						</div>

						<form id="dateForm"
							action="${pageContext.request.contextPath}/reservation"
							method="get">

							<input type="hidden" name="action" value="showReservationForm">
							<input type="hidden" name="doctorId" value="${doctorId}">

							<input type="hidden" name="year" id="selectedYear"> <input
								type="hidden" name="month" id="selectedMonth"> <input
								type="hidden" name="date" id="selectedDate">

							<div class="cal-grid mb-2" id="calendar">
								<div class="cal-head">일</div>
								<div class="cal-head">월</div>
								<div class="cal-head">화</div>
								<div class="cal-head">수</div>
								<div class="cal-head">목</div>
								<div class="cal-head">금</div>
								<div class="cal-head">토</div>
							</div>
						</form>

					</section>
				</div>

				<%-- 오른쪽: 시간 선택 --%>
				<div class="col-12 col-lg-4">
					<section class="card-w h-100">
						<h2 class="mb-3" id="availableTimeTitle">예약 가능 시간</h2>

						<div class="slot-grid" id="timeSlots">
							<button type="button" class="slot">13:30</button>
							<button type="button" class="slot">14:00</button>
							<button type="button" class="slot">14:30</button>
							<button type="button" class="slot">15:00</button>
							<button type="button" class="slot">15:30</button>
							<button type="button" class="slot">16:00</button>
							<button type="button" class="slot">16:30</button>
							<button type="button" class="slot">17:00</button>
						</div>

						<p class="small-note mt-3">취소선이 있는 시간은 이미 예약이 찬 시간이에요.</p>
					</section>
				</div>
			</div>

			<%-- 하단: 선택 일정 및 예약하기 --%>
			<section
				class="card-w mt-3 d-flex flex-column flex-md-row
           justify-content-between align-items-md-center gap-3">

				<div>
					<span class="small-note d-block mb-1">선택한 일정</span> <strong
						id="selectedSchedule"></strong>
				</div>

				<button id="reserveButton" type="button"
					class="btn btn-primary px-4">예약하기</button>
			</section>
	</main>
	<script>
    const contextPath = "<%= request.getContextPath() %>";

    const today = new Date();
    let currentYear = today.getFullYear();
    let currentMonth = today.getMonth(); // JavaScript는 0부터 시작
    let selectedDate = today.getDate();

    const calendar = document.getElementById("calendar");
    const monthLabel = document.getElementById("monthLabel");
    const timeSlots = document.getElementById("timeSlots");

    // 선택한 진료과·의사·날짜·시간을 하단에 표시
    function updateSelectedSchedule() {
        const departmentSelect = document.getElementById("departmentId");
        const doctorSelect = document.getElementById("doctorId");

        const departmentName =
            departmentSelect.options[departmentSelect.selectedIndex].text;
        const doctorName =
            doctorSelect.options[doctorSelect.selectedIndex].text;

        const dateText =
            currentYear + "년 " + (currentMonth + 1) + "월 " + selectedDate + "일";

        const selectedTime =
            timeSlots.querySelector(".slot.active")?.textContent.trim();

        document.getElementById("selectedSchedule").textContent =
            dateText +
            (selectedTime ? " " + selectedTime : "") +
            " · " + departmentName + " " + doctorName;
    }

    function renderCalendar() {
        calendar.querySelectorAll(".cal-day, .calendar-empty")
            .forEach(element => element.remove());

        const firstDay = new Date(currentYear, currentMonth, 1).getDay();
        const lastDate = new Date(currentYear, currentMonth + 1, 0).getDate();

        monthLabel.textContent = currentYear + "년 " + (currentMonth + 1) + "월";

        // 해당 월 1일 앞의 빈칸
        for (let i = 0; i < firstDay; i++) {
            const empty = document.createElement("div");
            empty.className = "calendar-empty";
            calendar.appendChild(empty);
        }

        // 날짜 버튼 생성
        for (let day = 1; day <= lastDate; day++) {
            const button = document.createElement("button");
            button.type = "button";
            button.className = "cal-day";
            button.textContent = day;
            
            const date = new Date(currentYear, currentMonth, day);

         // 오늘보다 이전 날짜는 선택 불가
         if (date < new Date(today.getFullYear(), today.getMonth(), today.getDate())) {
             button.disabled = true;
             button.classList.add("past");
         }

            if (
                currentYear === today.getFullYear() &&
                currentMonth === today.getMonth() &&
                day === today.getDate()
            ) {
                button.classList.add("active");
            }

            button.addEventListener("click", () => {
                selectedDate = day;

                document.getElementById("selectedYear").value = currentYear;
                document.getElementById("selectedMonth").value = currentMonth + 1;
                document.getElementById("selectedDate").value = day;

                calendar.querySelectorAll(".cal-day").forEach(btn => {
                    btn.classList.remove("active");
                });
                button.classList.add("active");

                const dateText = (currentMonth + 1) + "월 " + day + "일";
                document.getElementById("availableTimeTitle").textContent =
                    dateText + " 예약 가능 시간";

                updateSelectedSchedule();
            });

            calendar.appendChild(button);
        }
    }

    document.getElementById("prevMonth").addEventListener("click", () => {
        currentMonth--;

        if (currentMonth < 0) {
            currentMonth = 11;
            currentYear--;
        }

        renderCalendar();
    });

    document.getElementById("nextMonth").addEventListener("click", () => {
        currentMonth++;

        if (currentMonth > 11) {
            currentMonth = 0;
            currentYear++;
        }

        renderCalendar();
    });

    // 시간 버튼 선택 처리
    timeSlots.querySelectorAll(".slot:not(:disabled)").forEach(button => {
        button.addEventListener("click", () => {
            timeSlots.querySelectorAll(".slot").forEach(btn => {
                btn.classList.remove("active");
            });

            button.classList.add("active");
            updateSelectedSchedule();
        });
    });

    // 진료과 또는 의사를 변경하면 하단 일정도 갱신
    document.getElementById("departmentId")
        .addEventListener("change", updateSelectedSchedule);

    document.getElementById("doctorId")
        .addEventListener("change", updateSelectedSchedule);

    // 예약하기 버튼 클릭 시 API 전송
    document.getElementById("reserveButton").addEventListener("click", () => {
        const timeText =
            timeSlots.querySelector(".slot.active")?.textContent.trim();

        if (!timeText) {
            alert("예약 시간을 선택해주세요.");
            return;
        }

        const year = currentYear;
        const month = String(currentMonth + 1).padStart(2, "0");
        const day = String(selectedDate).padStart(2, "0");
        const reservationDate =
            year + "-" + month + "-" + day + "T" + timeText;

        const formData = new URLSearchParams();
        formData.append("action", "createReservation");
        formData.append(
            "departmentId",
            document.getElementById("departmentId").value
        );
        formData.append(
            "doctorId",
            document.getElementById("doctorId").value
        );
        formData.append("reservationDate", reservationDate);

        fetch(contextPath + "/reservation", {
            method: "POST",
            headers: {
                "Content-Type": "application/x-www-form-urlencoded"
            },
            body: formData
        })
        .then(async response => {
        	const text = await response.text();
        	console.log("응답 상태:", response.status);
        	console.log("서버 응답:", text);

        	const result = JSON.parse(text);

            if (!response.ok || !result.success) {
                throw new Error(result.message || "예약에 실패했습니다.");
            }

            // 성공하면 팝업 없이 예약 내역으로 이동
            location.href = contextPath + "/reservation?action=listReservations";
        })
        .catch(error => {
            console.error("예약 오류:", error);
            alert(error.message || "예약 처리 중 오류가 발생했습니다.");
        });
    });

    renderCalendar();
    updateSelectedSchedule();
</script>
</body>
</html>
<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core"%>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<!DOCTYPE html>
<html lang="ko">
<head>
<jsp:include page="/WEB-INF/views/common/head.jsp">
	<jsp:param name="title" value="진료 변경" />
</jsp:include>
<style>
    .slot.reserved {
        text-decoration: line-through;
        color: #999;
        background-color: #f1f1f1;
        border-color: #ddd;
        cursor: not-allowed;
        opacity: 0.7;
    }
    .cal-day.off-day {
    background-color: #f1f1f1;
    color: #aaa;
    cursor: not-allowed;
    border-color: #ddd;
    opacity: 0.7;
}
</style>
<div id="doctorOffDates" hidden>
    <c:forEach var="off" items="${doctorOffs}">
        <fmt:formatDate value="${off.offDate}"
                        pattern="yyyy-MM-dd"
                        var="offDateText" />
        <span data-date="${offDateText}"></span>
    </c:forEach>
</div>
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
								<strong>${reservation.doctor.departmentName}</strong>
							</div>
						</div>

						<div class="kv">
							<span>의사</span>
							<div>
								<strong>${reservation.doctor.name}</strong>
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

						<div class="slot-grid" id="timeSlots"></div>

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
				<button id="updateButton" type="button" class="btn btn-primary px-4">변경하기</button>
			</section>
	</main>
	
	 <fmt:formatDate value="${reservation.reservationDate}"
        pattern="yyyy-MM-dd" var="initialDate" />

    <fmt:formatDate value="${reservation.reservationDate}"
        pattern="HH:mm" var="initialTime" />
	<script>
    const contextPath = "${pageContext.request.contextPath}";

    const today = new Date();

    // 기존 예약 날짜
    const initialDate = "${initialDate}".split("-").map(Number);
    const initialTime = "${initialTime}";

    let currentYear = initialDate[0];
    let currentMonth = initialDate[1] - 1;
    let selectedDate = initialDate[2];

    let selectedYear = initialDate[0];
    let selectedMonth = initialDate[1] - 1;

    const calendar = document.getElementById("calendar");
    const monthLabel = document.getElementById("monthLabel");
    const timeSlots = document.getElementById("timeSlots");
    const doctorId = "${reservation.doctor.doctorId}";
 	// 의사 휴진일 목록
    const doctorOffDates = new Set(
        Array.from(
            document.querySelectorAll("#doctorOffDates [data-date]")
        ).map(el => el.dataset.date)
    );

    console.log("변경 화면 휴진일:", [...doctorOffDates]);
    
    const reservationId = "${reservation.reservationId}";

    let reservedTimeRequest = 0;
    

    async function renderTimeSlots() {

        const dayOfWeek = new Date(
            selectedYear,
            selectedMonth,
            selectedDate
        ).getDay();

        const isAfternoon = dayOfWeek === 2 || dayOfWeek === 4;

        const startMinutes = isAfternoon ? 13 * 60 + 30 : 9 * 60;
        const endMinutes = isAfternoon ? 17 * 60 + 30 : 13 * 60;

        timeSlots.innerHTML = "";

        const requestId = ++reservedTimeRequest;

        // 시간 버튼 생성
        for (let minutes = startMinutes; minutes < endMinutes; minutes += 30) {

            const hour = String(Math.floor(minutes / 60)).padStart(2, "0");
            const minute = String(minutes % 60).padStart(2, "0");

            const timeText = hour + ":" + minute;

            const button = document.createElement("button");
            button.type = "button";
            button.className = "slot";
            button.disabled = true;
            button.textContent = timeText;

            // 처음 화면에 들어왔을 때 기존 예약 시간 선택
            if (
                selectedYear === initialDate[0] &&
                selectedMonth === initialDate[1] - 1 &&
                selectedDate === initialDate[2] &&
                timeText === initialTime
            ) {
                button.classList.add("active");
            }

            timeSlots.appendChild(button);
        }

        updateSelectedSchedule();

        // 날짜별 예약된 시간 조회
        const year = selectedYear;
        const month = String(selectedMonth + 1).padStart(2, "0");
        const day = String(selectedDate).padStart(2, "0");

        const date = year + "-" + month + "-" + day;

        try {
            const url = contextPath
                + "/reservation?action=findReservedTimes"
                + "&doctorId=" + encodeURIComponent(doctorId)
                + "&date=" + encodeURIComponent(date)
                + "&reservationId=" + encodeURIComponent(reservationId);

            const response = await fetch(url);

            if (!response.ok) {
                throw new Error("예약된 시간을 불러오지 못했습니다.");
            }

            const reservedTimes = await response.json();

            // 이전 날짜의 응답이면 무시
            if (requestId !== reservedTimeRequest) {
                return;
            }

            // 이미 예약된 시간 비활성화
            timeSlots.querySelectorAll(".slot").forEach(button => {

                if (reservedTimes.includes(button.textContent.trim())) {
                    button.classList.add("reserved");
                    button.classList.remove("active");
                    button.disabled = true;
                    button.title = "이미 예약된 시간입니다.";
                } else {
                    button.disabled = false;
                }
            });

            updateSelectedSchedule();

        } catch (error) {
            console.error("예약 시간 조회 오류:", error);
            alert(error.message);
        }
    }

    // 선택한 진료과·의사·날짜·시간을 하단에 표시
function updateSelectedSchedule() {

    const departmentName = "${reservation.doctor.departmentName}";
    const doctorName = "${reservation.doctor.name}";

    const dateText =
        selectedYear + "년 " + (selectedMonth + 1) + "월 " + selectedDate + "일";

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

         // 날짜를 yyyy-MM-dd 형식으로 변환
            const dateText =
                currentYear + "-" +
                String(currentMonth + 1).padStart(2, "0") + "-" +
                String(day).padStart(2, "0");

            // 의사 휴진일은 선택 불가
            if (doctorOffDates.has(dateText)) {
                button.disabled = true;
                button.classList.add("off-day");
                button.textContent = day + " 휴진";
            }
            
         // 오늘보다 이전 날짜는 선택 불가
         if (date < new Date(today.getFullYear(), today.getMonth(), today.getDate())) {
             button.disabled = true;
             button.classList.add("past");
         }

      // 실제 선택한 날짜는 active로 표시
         if (
             currentYear === selectedYear &&
             currentMonth === selectedMonth &&
             day === selectedDate
         ) {
             button.classList.add("active");
         }

         // 오늘 날짜는 별도 클래스로 표시
         if (
             currentYear === today.getFullYear() &&
             currentMonth === today.getMonth() &&
             day === today.getDate()
         ) {
             button.classList.add("today");
         }

            button.addEventListener("click", () => {
                selectedDate = day;
                selectedYear = currentYear;
                selectedMonth = currentMonth;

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

                renderTimeSlots(); 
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
	timeSlots.addEventListener("click", event => {
    	const button = event.target.closest(".slot");

  	if (!button) return;

    timeSlots.querySelectorAll(".slot").forEach(btn => {
        btn.classList.remove("active");
    });

    button.classList.add("active");
    updateSelectedSchedule();
	
	});

	//예약 변경 버튼 클릭 시 API 전송
	document.getElementById("updateButton").addEventListener("click", () => {

    const timeText =
        timeSlots.querySelector(".slot.active")?.textContent.trim();

    if (!timeText) {
        alert("예약 시간을 선택해주세요.");
        return;
    }

    const year = selectedYear;
    const month = String(selectedMonth + 1).padStart(2, "0");
    const day = String(selectedDate).padStart(2, "0");

    const reservationDate =
        year + "-" + month + "-" + day + "T" + timeText;

    const formData = new URLSearchParams();

    formData.append("action", "updateReservation");
    formData.append("reservationId", "${reservation.reservationId}");
    formData.append("reservationDate", reservationDate);

    fetch(contextPath + "/reservation", {
        method: "POST",
        headers: {
            "Content-Type": "application/x-www-form-urlencoded"
        },
        body: formData
    	})
    	.then(response => {

        	// 변경 성공 시 컨트롤러가 목록 화면으로 redirect함
        	if (response.redirected) {
            	location.href = response.url;
            	return;
        	}
        	throw new Error("예약 변경에 실패했습니다. 예약 날짜와 시간을 확인해주세요.");
    	})
    	.catch(error => {
        	console.error("예약 변경 오류:", error);
        	alert(error.message);
    	});
	});
        renderCalendar();
        renderTimeSlots();
        updateSelectedSchedule();
</script>
</body>
</html>
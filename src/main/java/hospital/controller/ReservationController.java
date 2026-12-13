package hospital.controller;

import java.io.IOException;
import java.sql.SQLException;
import java.util.List;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import hospital.model.domain.Reservation;
import hospital.model.domain.ReservationStatus;
import hospital.model.manager.ReservationManager;
import hospital.model.domain.ReservationFormData;
import hospital.model.domain.GeneralMember;
import hospital.model.domain.Doctor;
import hospital.model.manager.DoctorManager;
import hospital.model.domain.Department;

@WebServlet("/reservation/*")
public class ReservationController extends HttpServlet {
    //private static final long serialVersionUID = 1L; (추후 필요시 추가)
    private ReservationManager reservationManager;
    private DoctorManager doctorManager = DoctorManager.getInstance();

    @Override
    public void init() throws ServletException {
        reservationManager = new ReservationManager();
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String action = request.getParameter("action");

        try {
        	
            if ("showReservationForm".equals(action)) {
                showReservationForm(request, response);
            } else if ("findDoctorsByDepartment".equals(action)) {
                findDoctorsByDepartment(request, response);
            } else if ("listReservations".equals(action)) {
                listReservations(request, response);

            } else if ("showReservationDetail".equals(action)) {
                showReservationDetail(request, response);

            } else if ("showUpdateForm".equals(action)) {
                showUpdateForm(request, response);
                
            } else if ("findReservedTimes".equals(action)) {
                findReservedTimes(request, response);
            } else if ("findDoctorOffDates".equals(action)) {
                findDoctorOffDates(request, response);
            } else {
                response.sendError(HttpServletResponse.SC_NOT_FOUND);
            }
            

        } catch (SQLException e) {
            throw new ServletException(e);
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String action = request.getParameter("action");

        try {
        	if ("createReservation".equals(action)) {
                createReservation(request, response);
            } else if ("updateReservation".equals(action)) {
                updateReservation(request, response);
            } else if ("cancelReservation".equals(action)) {
                cancelReservation(request, response);
            } else {
                response.sendError(HttpServletResponse.SC_NOT_FOUND);
            }
            
        } catch (SQLException e) {
            throw new ServletException(e);
        }
    }

    // 1. 예약 등록 화면
    private void showReservationForm(HttpServletRequest request,
                                    HttpServletResponse response)
            throws ServletException, IOException, SQLException {

        // 예약하기 버튼에서 전달받은 의사 ID
        Long doctorId = parseIdParameter(request, response, "doctorId");

        if (doctorId == null) {
            return;
        }

        // 선택한 의사 정보 조회
        Doctor selectedDoctor = doctorManager.findDoctor(doctorId);

        if (selectedDoctor == null) {
            response.sendError(HttpServletResponse.SC_NOT_FOUND);
            return;
        }
        
     // 선택한 의사의 휴진일 목록 전달
        request.setAttribute("doctorOffs", selectedDoctor.getOffs());
        // 전체 진료과 목록
        List<Department> departments = doctorManager.findDepartmentList();

        // 선택한 의사의 소속 진료과 ID
        Long deptId = selectedDoctor.getDeptId();

        // 해당 진료과의 의사 목록
        List<Doctor> doctors = doctorManager.findDoctorList(deptId);

        // JSP에 전달
        request.setAttribute("departments", departments);
        request.setAttribute("doctors", doctors);
        request.setAttribute("selectedDeptId", deptId);
        request.setAttribute("selectedDoctorId", doctorId);

        request.getRequestDispatcher(
                "/WEB-INF/views/reservation/ReservationForm.jsp"
        ).forward(request, response);
    }

    // 2. 예약 등록
    private void createReservation(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException, SQLException {
    	
    	HttpSession session = request.getSession(false);
    	if (session == null || session.getAttribute("memberId") == null) {
    	    response.sendError(HttpServletResponse.SC_UNAUTHORIZED, "로그인이 필요합니다.");
    	    return;
    	}

    	Long memberId = (Long) session.getAttribute("memberId");
    	Long departmentId = parseIdParameter(request, response, "departmentId");
    	if (departmentId == null) {
    	    return;
    	}

    	Long doctorId = parseIdParameter(request, response, "doctorId");
    	if (doctorId == null) {
    	    return;
    	}

    	List<Doctor> doctors = doctorManager.findDoctorList(departmentId);

    	boolean doctorBelongsToDepartment = doctors.stream()
    	        .anyMatch(doctor -> doctorId.equals(doctor.getDoctorId()));

    	if (!doctorBelongsToDepartment) {
    	    response.sendError(
    	            HttpServletResponse.SC_BAD_REQUEST,
    	            "선택한 진료과에 해당 의사가 없습니다."
    	    );
    	    return;
    	}
    	
    	if (memberId == null) {
    	    response.sendError(HttpServletResponse.SC_UNAUTHORIZED, "로그인이 필요합니다.");
    	    return;
    	}


        java.util.Date reservationDate =
                parseReservationDate(request.getParameter("reservationDate"), response);

        if (reservationDate == null) {
            return;
        }

        GeneralMember member = new GeneralMember();
        member.setMemberId(memberId);

        Doctor doctor = new Doctor();
        doctor.setDoctorId(doctorId);

        Reservation reservation = new Reservation();
        reservation.setMember(member);
        reservation.setDoctor(doctor);
        reservation.setReservationDate(reservationDate);
        reservation.setStatus(ReservationStatus.RESERVED);

        int result = reservationManager.createReservation(reservation);

     // 등록 결과 처리
        if (result > 0) {
            // 성공 응답
            response.setContentType("application/json; charset=UTF-8");
            response.setCharacterEncoding("UTF-8");
            response.getWriter().write("{\"success\":true}");
            return;

        } else {
            // 실패 응답
            response.setStatus(HttpServletResponse.SC_BAD_REQUEST);
            response.setContentType("application/json; charset=UTF-8");
            response.setCharacterEncoding("UTF-8");
            response.getWriter().write(
                "{\"success\":false,\"message\":\"예약 등록에 실패했습니다.\"}"
            );
            
            return;
        }
    }

	// 3. 예약 목록
	private void listReservations(HttpServletRequest request, HttpServletResponse response)
			throws ServletException, IOException, SQLException {

		Long memberId = (Long) request.getSession().getAttribute("memberId");

		// 회원 예약 내역 조회
		List<Reservation> reservationList = reservationManager.findReservationsByMemberId(memberId);
		request.setAttribute("reservationList", reservationList); // 결과 전달

		// 세션에 저장된 취소 실패 메시지를 가져와 화면에 전달
		String errorMessage = (String) request.getSession().getAttribute("errorMessage");

		if (errorMessage != null) {
			request.setAttribute("errorMessage", errorMessage);
			request.getSession().removeAttribute("errorMessage");
		}

		// 예약 목록 화면으로 이동하기
		request.getRequestDispatcher("/WEB-INF/views/reservation/ReservationList.jsp").forward(request, response);
	}

    // 4. 예약 상세
    private void showReservationDetail(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException, SQLException {

        Long memberId = (Long) request.getSession().getAttribute("memberId");
        Long reservationId = parseIdParameter(request, response, "reservationId");

        if (reservationId == null) {
            return;
        }
        
        

        // 본인의 예약인지 확인 + 상세 조회
        Reservation reservation =
                reservationManager.findReservationById(reservationId, memberId);

        if (reservation == null) {
            response.sendError(HttpServletResponse.SC_NOT_FOUND);
            return;
        }
        request.setAttribute("reservation", reservation);

        // 예약 목록 화면으로 이동
        response.sendRedirect(
            request.getContextPath() + "/reservation?action=listReservations"
        );
    }

    // 5. 예약 변경 화면
    private void showUpdateForm(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException, SQLException {

        Long memberId = (Long) request.getSession().getAttribute("memberId");
        Long reservationId = parseIdParameter(request, response, "reservationId");

        if (reservationId == null) {
            return;
        }

        // 본인의 예약인지 확인 + 예약 정보 조회
        Reservation reservation =
                reservationManager.findReservationById(reservationId, memberId);

        // 예약 정보가 없거나 본인의 예약이 아닌 경우
        if (reservation == null) {
            response.sendError(HttpServletResponse.SC_NOT_FOUND);
            return;
        }

        // 변경 가능한 예약인지
        if (!reservation.isCancelable()) {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST);
            return;
        }

        // 예약한 의사 정보 및 휴진일 조회
        Doctor doctor = doctorManager.findDoctor(
            reservation.getDoctor().getDoctorId()
        );

        request.setAttribute("doctorOffs", doctor.getOffs());
        request.setAttribute("reservation", reservation);

        // 예약 변경 화면으로 이동하기
        request.getRequestDispatcher("/WEB-INF/views/reservation/ReservationUpdateForm.jsp")
        	.forward(request, response);
    }

    // 6. 예약 변경
    private void updateReservation(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException, SQLException {

        Long memberId = (Long) request.getSession().getAttribute("memberId");
        Long reservationId = parseIdParameter(request, response, "reservationId");

        if (reservationId == null) {
            return;
        }

        java.util.Date reservationDate =
                parseReservationDate(request.getParameter("reservationDate"), response);

        if (reservationDate == null) {
            return;
        }

        // 예약 변경 요청
        int result = reservationManager.updateReservation(
                reservationId, memberId, reservationDate);

        if (result > 0) {
            response.sendRedirect(
                    request.getContextPath() + "/reservation?action=listReservations");
        } else {
        	request.setAttribute("errorMessage", "예약 변경에 실패했습니다.");

        	Reservation reservation =
        	        reservationManager.findReservationById(reservationId, memberId);

        	if (reservation == null) {
        	    response.sendError(HttpServletResponse.SC_NOT_FOUND);
        	    return;
        	}

        	request.setAttribute("reservation", reservation);

        	request.getRequestDispatcher("/WEB-INF/views/reservation/ReservationUpdateForm.jsp")
            	.forward(request, response);
        }
    }

	// 7. 예약 취소
	private void cancelReservation(HttpServletRequest request, HttpServletResponse response)
			throws ServletException, IOException, SQLException {

		Long memberId = (Long) request.getSession().getAttribute("memberId");
		Long reservationId = parseIdParameter(request, response, "reservationId");

		if (reservationId == null) {
			return;
		}

		// 예약 취소 요청
		int result = reservationManager.cancelReservation(reservationId, memberId);

		if (result > 0) {
			response.sendRedirect(request.getContextPath() + "/reservation?action=listReservations");
		} else {
			// 취소 실패 메시지를 세션에 저장
			request.getSession().setAttribute("errorMessage", "예약 취소에 실패했습니다. 진료 24시간 전까지 취소할 수 있습니다.");

			// 예약 목록으로 이동
			response.sendRedirect(request.getContextPath() + "/reservation?action=listReservations");
		}
	}
    
    // 예약 일시 문자열을 Date 객체로 변환 -> 코드 단순화를 위해 추가함
    private java.util.Date parseReservationDate(
            String dateTime, HttpServletResponse response) throws IOException {

        if (dateTime == null || dateTime.trim().isEmpty()) {
            response.sendError(
                    HttpServletResponse.SC_BAD_REQUEST,
                    "예약 일시가 누락되었습니다."
            );
            return null;
        }

        java.text.SimpleDateFormat sdf =
                new java.text.SimpleDateFormat("yyyy-MM-dd'T'HH:mm");

        sdf.setLenient(false);

        try {
            java.text.ParsePosition position = new java.text.ParsePosition(0);
            java.util.Date date = sdf.parse(dateTime.trim(), position);

            if (date == null || position.getIndex() != dateTime.trim().length()) {
                response.sendError(
                        HttpServletResponse.SC_BAD_REQUEST,
                        "올바르지 않은 예약 일시입니다."
                );
                return null;
            }

            return date;

        } catch (IllegalArgumentException e) {
            response.sendError(
                    HttpServletResponse.SC_BAD_REQUEST,
                    "올바르지 않은 예약 일시입니다."
            );
            return null;
        }
    }
    
    // 요청 파라미터의 ID 검증
    private Long parseIdParameter(
            HttpServletRequest request,
            HttpServletResponse response,
            String parameterName) throws IOException {

        String value = request.getParameter(parameterName);

        // 파라미터 누락 또는 빈 값 검사
        if (value == null || value.trim().isEmpty()) {
            response.sendError(
                    HttpServletResponse.SC_BAD_REQUEST,
                    parameterName + "이(가) 누락되었습니다."
            );
            return null;
        }

        // 숫자 변환 검사
        try {
            Long id = Long.parseLong(value.trim());
            if (id <= 0) {
                response.sendError(
                        HttpServletResponse.SC_BAD_REQUEST,
                        parameterName + "은(는) 양수여야 합니다."
                );
                return null;
            }

            return id;

        } catch (NumberFormatException e) {
            response.sendError(
                    HttpServletResponse.SC_BAD_REQUEST,
                    parameterName + " 형식이 올바르지 않습니다."
            );
            return null;
        }
    }
    
 // 진료과별 의사 목록 조회
    private void findDoctorsByDepartment(
            HttpServletRequest request,
            HttpServletResponse response)
            throws ServletException, IOException, SQLException {

        Long deptId = parseIdParameter(request, response, "departmentId");
        if (deptId == null) {
            return;
        }

        List<Doctor> doctors = doctorManager.findDoctorList(deptId);

        response.setContentType("application/json; charset=UTF-8");
        response.setCharacterEncoding("UTF-8");

        StringBuilder json = new StringBuilder("[");
        for (int i = 0; i < doctors.size(); i++) {
            Doctor doctor = doctors.get(i);

            if (i > 0) {
                json.append(",");
            }

            json.append("{")
                .append("\"doctorId\":").append(doctor.getDoctorId()).append(",")
                .append("\"name\":\"").append(escapeJson(doctor.getName())).append("\"")
                .append("}");
        }
        json.append("]");

        response.getWriter().write(json.toString());
    }
    
 // 특정 의사의 특정 날짜에 이미 예약된 시간 조회
    private void findReservedTimes(
            HttpServletRequest request,
            HttpServletResponse response)
            throws IOException, SQLException {

        Long doctorId = parseIdParameter(request, response, "doctorId");

        if (doctorId == null) {
            return;
        }

        String dateString = request.getParameter("date");

        if (dateString == null || dateString.trim().isEmpty()) {
            response.sendError(
                    HttpServletResponse.SC_BAD_REQUEST,
                    "예약 날짜가 누락되었습니다."
            );
            return;
        }

        java.text.SimpleDateFormat sdf =
                new java.text.SimpleDateFormat("yyyy-MM-dd");

        sdf.setLenient(false);

        java.util.Date date;

        try {
            java.text.ParsePosition position =
                    new java.text.ParsePosition(0);

            date = sdf.parse(dateString.trim(), position);

            if (date == null ||
                    position.getIndex() != dateString.trim().length()) {
                response.sendError(HttpServletResponse.SC_BAD_REQUEST);
                return;
            }

        } catch (IllegalArgumentException e) {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST);
            return;
        }

        Long excludeReservationId = null;

        String reservationIdValue = request.getParameter("reservationId");

        if (reservationIdValue != null && !reservationIdValue.trim().isEmpty()) {
            try {
                excludeReservationId = Long.parseLong(reservationIdValue);

                if (excludeReservationId <= 0) {
                    response.sendError(HttpServletResponse.SC_BAD_REQUEST);
                    return;
                }

            } catch (NumberFormatException e) {
                response.sendError(HttpServletResponse.SC_BAD_REQUEST);
                return;
            }
        }

        List<String> reservedTimes =
                reservationManager.findReservedTimes(
                        doctorId, date, excludeReservationId);

        response.setContentType("application/json; charset=UTF-8");
        response.setCharacterEncoding("UTF-8");

        StringBuilder json = new StringBuilder("[");

        for (int i = 0; i < reservedTimes.size(); i++) {
            if (i > 0) {
                json.append(",");
            }

            json.append("\"")
                .append(escapeJson(reservedTimes.get(i)))
                .append("\"");
        }

        json.append("]");

        response.getWriter().write(json.toString());
    }

    private String escapeJson(String value) {
        if (value == null) {
            return "";
        }

        return value.replace("\\", "\\\\")
                    .replace("\"", "\\\"")
                    .replace("\n", "\\n")
                    .replace("\r", "\\r");
    }
    
 // 특정 의사의 휴진일 목록 조회
    private void findDoctorOffDates(
            HttpServletRequest request,
            HttpServletResponse response)
            throws IOException, SQLException {

        Long doctorId = parseIdParameter(request, response, "doctorId");
        if (doctorId == null) return;

        Doctor doctor = doctorManager.findDoctor(doctorId);

        if (doctor == null) {
            response.sendError(HttpServletResponse.SC_NOT_FOUND);
            return;
        }

        response.setContentType("application/json; charset=UTF-8");
        response.setCharacterEncoding("UTF-8");

        StringBuilder json = new StringBuilder("[");

        List<hospital.model.domain.DoctorOff> offs = doctor.getOffs();

        for (int i = 0; i < offs.size(); i++) {
            if (i > 0) json.append(",");

            java.text.SimpleDateFormat sdf =
                    new java.text.SimpleDateFormat("yyyy-MM-dd");

            json.append("\"")
                .append(sdf.format(offs.get(i).getOffDate()))
                .append("\"");
        }

        json.append("]");
        response.getWriter().write(json.toString());
    }
}
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<c:set var="ctx" value="${pageContext.request.contextPath}"/>
<!DOCTYPE html>
<html lang="ko">
<head>
  <jsp:include page="/WEB-INF/views/common/head.jsp">
    <jsp:param name="title" value="마이페이지"/>
  </jsp:include>
</head>
<body>
<jsp:include page="/WEB-INF/views/common/header.jsp"/>

<main class="page">
  <div class="container-xl">
    <div class="row g-4">

      <%-- 좌측 메뉴 --%>
      <aside class="col-md-3">
        <nav class="card-w side-nav">
          <div class="label">마이페이지</div>
          <a href="${ctx}/members/me" class="${mode == 'view' ? 'active' : ''}">내 정보</a>
          <a href="${ctx}/members/me/edit" class="${mode == 'edit' ? 'active' : ''}">정보 수정</a>
          <a href="${ctx}/reservation?action=listReservations">예약내역</a>
          <a href="${ctx}/members/me/withdraw" class="danger ${mode == 'withdraw' ? 'active' : ''}">회원 탈퇴</a>
        </nav>
      </aside>

      <section class="col-md-9">

        <c:if test="${not empty successMessage}">
          <div class="notice mb-3"><c:out value="${successMessage}"/></div>
        </c:if>
        <c:if test="${not empty errorMessage}">
          <div class="notice danger mb-3"><c:out value="${errorMessage}"/></div>
        </c:if>

        <%-- ================= 조회 모드 ================= --%>
        <c:if test="${mode == 'view'}">
          <div class="card-w mb-4">
            <h2 class="mb-3">회원 정보</h2>
            <div class="kv"><span>아이디</span><span><c:out value="${member.userId}"/></span></div>
            <div class="kv"><span>이름</span><span><c:out value="${member.name}"/></span></div>
            <div class="kv">
              <span>생년월일</span>
              <span><fmt:formatDate value="${member.birth}" pattern="yyyy.MM.dd"/></span>
            </div>
            <div class="kv"><span>연락처</span><span><c:out value="${empty member.phone ? '-' : member.phone}"/></span></div>
            <div class="kv"><span>이메일</span><span><c:out value="${empty member.email ? '-' : member.email}"/></span></div>
            <div class="kv">
              <span>가입일</span>
              <span><fmt:formatDate value="${member.createdAt}" pattern="yyyy.MM.dd"/></span>
            </div>
            <div class="mt-3">
              <a class="btn btn-line" href="${ctx}/members/me/edit">정보 수정</a>
            </div>
          </div>

          <div class="card-w mb-4">
            <h2 class="mb-3">최근 예약</h2>
            <c:choose>
              <c:when test="${empty recentReservations}">
                <p class="text-muted-w mb-0">예약 내역이 없습니다.</p>
              </c:when>
              <c:otherwise>
                <div class="card-w flush">
                  <table class="table table-w mb-0">
                    <thead>
                      <tr><th>예약 일시</th><th>담당 의사</th><th>상태</th></tr>
                    </thead>
                    <tbody>
                      <c:forEach var="r" items="${recentReservations}">
                        <tr>
                          <td><fmt:formatDate value="${r.reservationDate}" pattern="yyyy.MM.dd HH:mm"/></td>
                          <td><c:out value="${r.doctorName}"/></td>
                          <td>
                            <c:choose>
                              <c:when test="${r.status.name() == 'RESERVED'}"><span class="status s-wait">예약완료</span></c:when>
                              <c:when test="${r.status.name() == 'COMPLETED'}"><span class="status s-done">진료완료</span></c:when>
                              <c:when test="${r.status.name() == 'NOSHOW'}"><span class="status s-noshow">노쇼</span></c:when>
                              <c:otherwise><span class="status s-cancel">취소</span></c:otherwise>
                            </c:choose>
                          </td>
                        </tr>
                      </c:forEach>
                    </tbody>
                  </table>
                </div>
              </c:otherwise>
            </c:choose>
          </div>

          <div class="card-w">
            <h2 class="mb-3">최근 진료기록</h2>
            <c:choose>
              <c:when test="${empty recentRecords}">
                <p class="text-muted-w mb-0">진료기록이 없습니다.</p>
              </c:when>
              <c:otherwise>
                <div class="card-w flush">
                  <table class="table table-w mb-0">
                    <thead>
                      <tr><th>진료일</th><th>담당 의사</th><th>진단명</th></tr>
                    </thead>
                    <tbody>
                      <c:forEach var="rec" items="${recentRecords}">
                        <tr>
                          <td><fmt:formatDate value="${rec.recordDate}" pattern="yyyy.MM.dd"/></td>
                          <td><c:out value="${rec.doctorName}"/></td>
                          <td><c:out value="${rec.diagnosis}"/></td>
                        </tr>
                      </c:forEach>
                    </tbody>
                  </table>
                </div>
              </c:otherwise>
            </c:choose>
          </div>
        </c:if>

        <%-- ================= 정보 수정 모드 ================= --%>
        <c:if test="${mode == 'edit'}">
          <div class="card-w">
            <h2 class="mb-4">회원 정보 수정</h2>
            <form method="post" action="${ctx}/members/me">

              <div class="mb-3">
                <label class="form-label" for="userId">아이디</label>
                <input type="text" id="userId" class="form-control" value="${member.userId}" readonly>
                <div class="form-text">아이디는 변경할 수 없습니다.</div>
              </div>

              <div class="mb-3">
                <label class="form-label" for="name">이름</label>
                <input type="text" id="name" name="name" class="form-control"
                       maxlength="50" value="${fn:escapeXml(member.name)}" required>
              </div>

              <div class="mb-3">
                <label class="form-label" for="birth">생년월일</label>
                <input type="date" id="birth" name="birth" class="form-control"
                       value="<fmt:formatDate value='${member.birth}' pattern='yyyy-MM-dd'/>">
              </div>

              <div class="mb-3">
                <label class="form-label" for="phone">연락처</label>
                <input type="tel" id="phone" name="phone" class="form-control"
                       maxlength="20" value="${fn:escapeXml(member.phone)}">
              </div>

              <div class="mb-3">
                <label class="form-label" for="email">이메일</label>
                <input type="email" id="email" name="email" class="form-control"
                       maxlength="100" value="${fn:escapeXml(member.email)}">
              </div>

              <div class="mb-3">
                <label class="form-label" for="password">새 비밀번호</label>
                <input type="password" id="password" name="password" class="form-control"
                       autocomplete="new-password">
                <div class="form-text">변경하지 않으려면 비워 두세요. 입력 시 8자 이상이어야 합니다.</div>
              </div>

              <div class="mb-4">
                <label class="form-label" for="passwordConfirm">새 비밀번호 확인</label>
                <input type="password" id="passwordConfirm" name="passwordConfirm" class="form-control"
                       autocomplete="new-password">
              </div>

              <div class="d-flex gap-2">
                <button type="submit" class="btn btn-primary">저장</button>
                <a class="btn btn-line" href="${ctx}/members/me">취소</a>
              </div>
            </form>
          </div>
        </c:if>

        <%-- ================= 회원 탈퇴 모드 ================= --%>
        <c:if test="${mode == 'withdraw'}">
          <div class="card-w">
            <h2 class="mb-4">회원 탈퇴</h2>
            <div class="notice mb-4">
              탈퇴하면 계정으로 로그인할 수 없습니다. 진료 예정인 예약이 있으면 탈퇴할 수 없으니,
              먼저 예약을 취소해 주세요. 예약 및 진료기록은 병원 기록을 위해 보존됩니다.
            </div>

            <form id="withdrawForm" method="post" action="${ctx}/members/me/withdraw">
              <div class="mb-3">
                <label class="form-label" for="password">본인 확인 비밀번호 (선택)</label>
                <input type="password" id="password" name="password" class="form-control"
                       autocomplete="current-password">
                <div class="form-text">입력하면 비밀번호를 확인한 뒤 탈퇴를 진행합니다.</div>
              </div>

              <div class="form-check mb-4">
                <input class="form-check-input" type="checkbox" id="agree">
                <label class="form-check-label" for="agree">위 내용을 확인했으며 탈퇴에 동의합니다.</label>
              </div>

              <div class="d-flex gap-2">
                <button type="submit" class="btn btn-danger" id="btnWithdraw" disabled>회원 탈퇴</button>
                <a class="btn btn-line" href="${ctx}/members/me">취소</a>
              </div>
            </form>
          </div>
        </c:if>

      </section>
    </div>
  </div>
</main>

<script>
(function () {
  var agree = document.getElementById('agree');
  var btn = document.getElementById('btnWithdraw');
  if (agree && btn) {
    agree.addEventListener('change', function () {
      btn.disabled = !agree.checked;
    });
    document.getElementById('withdrawForm').addEventListener('submit', function (e) {
      if (!confirm('정말 탈퇴하시겠습니까?')) {
        e.preventDefault();
      }
    });
  }
})();
</script>
</body>
</html>
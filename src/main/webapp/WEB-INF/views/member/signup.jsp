<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<c:set var="ctx" value="${pageContext.request.contextPath}"/>
<jsp:useBean id="today" class="java.util.Date"/>
<fmt:formatDate value="${today}" pattern="yyyy-MM-dd" var="todayStr"/>
<!DOCTYPE html>
<html lang="ko">
<head>
  <jsp:include page="/WEB-INF/views/common/head.jsp">
    <jsp:param name="title" value="회원가입"/>
  </jsp:include>
</head>
<body>
<jsp:include page="/WEB-INF/views/common/header.jsp"/>

<main class="page">
  <div class="container-xl">
    <div class="card-w mx-auto" style="max-width:560px;">
      <h2 class="mb-4">회원가입</h2>

      <c:if test="${not empty errorMessage}">
        <div class="notice danger mb-3"><c:out value="${errorMessage}"/></div>
      </c:if>

      <form id="signupForm" method="post" action="${ctx}/members" novalidate>

        <div class="mb-3">
          <label class="form-label" for="userId">아이디</label>
          <div class="d-flex gap-2">
            <input type="text" id="userId" name="userId" class="form-control"
                   maxlength="50" value="${fn:escapeXml(userId)}" required>
            <button type="button" class="btn btn-line" id="btnIdCheck">중복 확인</button>
          </div>
          <div id="idResult" class="form-text"></div>
        </div>

        <div class="mb-3">
          <label class="form-label" for="password">비밀번호</label>
          <input type="password" id="password" name="password" class="form-control"
                 autocomplete="new-password" required>
          <div class="form-text">8자 이상 입력해 주세요.</div>
        </div>

        <div class="mb-3">
          <label class="form-label" for="passwordConfirm">비밀번호 확인</label>
          <input type="password" id="passwordConfirm" name="passwordConfirm" class="form-control"
                 autocomplete="new-password" required>
        </div>

        <div class="mb-3">
          <label class="form-label" for="name">이름</label>
          <input type="text" id="name" name="name" class="form-control"
                 maxlength="50" value="${fn:escapeXml(name)}" required>
        </div>

        <div class="mb-3">
          <label class="form-label" for="birth">생년월일</label>
          <input type="date" id="birth" name="birth" class="form-control"
                 max="${todayStr}" value="${fn:escapeXml(birth)}" required>
        </div>

        <div class="mb-3">
          <label class="form-label" for="phone">연락처</label>
          <input type="tel" id="phone" name="phone" class="form-control"
                 maxlength="20" placeholder="010-0000-0000" value="${fn:escapeXml(phone)}">
        </div>

        <div class="mb-4">
          <label class="form-label" for="email">이메일</label>
          <input type="email" id="email" name="email" class="form-control"
                 maxlength="100" value="${fn:escapeXml(email)}">
        </div>

        <div class="d-flex gap-2">
          <button type="submit" class="btn btn-primary flex-grow-1">가입하기</button>
          <a class="btn btn-line" href="${ctx}/login">로그인으로</a>
        </div>
      </form>
    </div>
  </div>
</main>

<script>
(function () {
  var ctx = '${ctx}';
  var userIdInput = document.getElementById('userId');
  var btnCheck = document.getElementById('btnIdCheck');
  var result = document.getElementById('idResult');
  var form = document.getElementById('signupForm');

  function showResult(message, ok) {
    result.textContent = message;
    result.className = 'form-text ' + (ok ? 'text-success' : 'text-danger');
  }

  // 아이디 중복 확인 (GET /members/idcheck → JSON {available, message})
  btnCheck.addEventListener('click', function () {
    var id = userIdInput.value.trim();
    if (id === '') {
      showResult('아이디를 입력해 주세요.', false);
      return;
    }
    fetch(ctx + '/members/idcheck?userId=' + encodeURIComponent(id))
      .then(function (res) { return res.json(); })
      .then(function (data) { showResult(data.message, data.available); })
      .catch(function () { showResult('중복 확인 중 오류가 발생했습니다.', false); });
  });

  // 아이디를 바꾸면 이전 확인 결과를 지운다
  userIdInput.addEventListener('input', function () {
    result.textContent = '';
    result.className = 'form-text';
  });

  // 제출 전 비밀번호 검사 (서버에서도 다시 검사함)
  form.addEventListener('submit', function (e) {
    var pw = document.getElementById('password').value;
    var pwc = document.getElementById('passwordConfirm').value;
    if (pw.length < 8) {
      e.preventDefault();
      alert('비밀번호는 8자 이상이어야 합니다.');
      return;
    }
    if (pw !== pwc) {
      e.preventDefault();
      alert('비밀번호 확인이 일치하지 않습니다.');
    }
  });
})();
</script>
</body>
</html>
<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<c:set var="ctx" value="${pageContext.request.contextPath}" />
<!DOCTYPE html>
<html lang="ko">
<head>
  <jsp:include page="/WEB-INF/views/common/head.jsp"><jsp:param name="title" value="증상으로 찾기" /></jsp:include>
</head>
<body>
<jsp:include page="/WEB-INF/views/common/header.jsp" />
<main class="page">
  <div class="container-xl">

    <div class="crumb"><a href="${ctx}/">홈</a> › 증상으로 찾기</div>

    <c:if test="${not empty errorMessage}">
      <div class="notice danger mb-3" role="alert"><c:out value="${errorMessage}" /></div>
    </c:if>

    <section class="hero" aria-labelledby="symTitle">
      <h1 id="symTitle" class="mb-2">어디가 불편하세요?</h1>
      <p class="mb-4">증상을 문장으로 적어 주시면 맞는 진료과를 찾아 드릴게요.</p>
      <form id="symptomForm" action="${ctx}/symptom" method="post" class="d-flex gap-2 mb-3">
        <input type="hidden" name="action" value="recommendDepartments">
        <label for="sym" class="visually-hidden">증상 입력</label>
        <input id="sym" name="symptom" class="form-control" maxlength="200" placeholder="예: 머리가 아프고 어지러워요" required>
        <button type="submit" class="btn btn-light text-nowrap">진료과 찾기</button>
      </form>
      <%-- 증상 추천은 POST라서, 칩을 누르면 입력칸에 증상을 넣고 폼을 전송 --%>
      <div class="quick-chips" aria-label="자주 찾는 증상">
        <a href="#" data-symptom="두통 어지러움">두통·어지러움</a>
        <a href="#" data-symptom="기침 발열">기침·발열</a>
        <a href="#" data-symptom="복통 설사">복통·설사</a>
        <a href="#" data-symptom="피부 발진">피부 발진</a>
        <a href="#" data-symptom="눈 충혈">눈 충혈</a>
        <a href="#" data-symptom="허리 통증">허리 통증</a>
      </div>
    </section>
  </div>
</main>
<script>
  document.querySelectorAll('[data-symptom]').forEach(function (chip) {
    chip.addEventListener('click', function (e) {
      e.preventDefault();
      var form = document.getElementById('symptomForm');
      form.elements.symptom.value = chip.dataset.symptom;
      form.submit();
    });
  });
</script>
</body>
</html>

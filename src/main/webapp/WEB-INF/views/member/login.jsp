<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<c:set var="ctx" value="${pageContext.request.contextPath}"/>

<!DOCTYPE html>
<html lang="ko">
<head>
  <jsp:include page="/WEB-INF/views/common/head.jsp">
    <jsp:param name="title" value="로그인"/>
  </jsp:include>
</head>
<body>
<jsp:include page="/WEB-INF/views/common/header.jsp"/>

<main class="page">
  <div class="container-xl">
    <div class="card-w auth-card">
      <h2 class="mb-4">로그인</h2>

      <c:if test="${not empty infoMessage}">
        <div class="notice mb-3"><c:out value="${infoMessage}"/></div>
      </c:if>
      <c:if test="${not empty errorMessage}">
        <div class="notice danger mb-3"><c:out value="${errorMessage}"/></div>
      </c:if>

      <form method="post" action="${ctx}/login">
        <div class="mb-3">
          <label class="form-label" for="userId">아이디</label>
          <input type="text" id="userId" name="userId" class="form-control"
                 maxlength="50" autocomplete="username" required
                 value="${fn:escapeXml(userId)}">
        </div>
        <div class="mb-4">
          <label class="form-label" for="password">비밀번호</label>
          <input type="password" id="password" name="password" class="form-control"
                 autocomplete="current-password" required>
        </div>
        <button type="submit" class="btn btn-primary w-100">로그인</button>
      </form>

      <p class="small-note mt-4 text-center">
        아직 회원이 아니신가요? <a href="${ctx}/members/new">회원가입</a>
      </p>
    </div>
  </div>
</main>
</body>
</html>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html>
<head>
    <title>사용자 시뮬레이션 로그인</title>
    <style>
        body { font-family: sans-serif; text-align: center; margin-top: 100px; }
        select { padding: 10px; width: 300px; font-size: 16px; margin-bottom: 20px; }
        .btn { padding: 10px 20px; font-size: 16px; background-color: #008CBA; color: white; border: none; cursor: pointer; }
    </style>
</head>
<body>
    <h2>전자결재 시스템 접속</h2>
    <p>테스트할 사용자를 선택하세요.</p>
    <form action="/appr/login" method="post">
        <select name="userId" required>
            <option value="">-- 사용자 선택 --</option>
            <c:forEach var="user" items="${users}">
                <option value="${user.userId}">${user.userNm} (${user.positionNm} / ${user.deptCd})</option>
            </c:forEach>
        </select>
        <br>
        <button type="submit" class="btn">접속하기</button>
    </form>
</body>
</html>

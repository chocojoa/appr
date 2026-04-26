<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html>
<head>
    <title>관리자 - 양식별 결재 규칙 관리</title>
    <style>
        body { font-family: sans-serif; padding: 20px; }
        table { border-collapse: collapse; width: 100%; margin-top: 20px; }
        th, td { border: 1px solid #ddd; padding: 8px; text-align: center; }
        th { background-color: #f2f2f2; }
        .btn { padding: 5px 10px; background-color: #f44336; color: white; border: none; cursor: pointer; border-radius: 4px; }
        .btn-add { background-color: #4CAF50; padding: 10px 15px; font-size:14px; }
        .form-group { margin-bottom: 15px; }
        .header { display: flex; justify-content: space-between; align-items: center; border-bottom: 1px solid #ddd; padding-bottom: 10px; margin-bottom: 20px; }
    </style>
</head>
<body>
    <div class="header">
        <h2>[관리자] 양식별 결재 규칙 관리</h2>
        <div>
            <a href="/appr/list" style="text-decoration:none; color:#008CBA; font-weight:bold;">메인으로 돌아가기</a>
        </div>
    </div>

    <div style="background-color:#f9f9f9; padding:20px; border:1px solid #ddd; border-radius:4px; margin-bottom:30px;">
        <h3>새로운 규칙 등록</h3>
        <form action="/admin/rules/add" method="post">
            <div class="form-group">
                <label style="display:inline-block; width:120px;">적용 양식:</label>
                <select name="formId" required>
                    <option value="">-- 양식 선택 --</option>
                    <c:forEach var="form" items="${forms}">
                        <option value="${form.formId}">${form.formNm}</option>
                    </c:forEach>
                </select>
            </div>
            <div class="form-group">
                <label style="display:inline-block; width:120px;">결재 순서:</label>
                <input type="number" name="appOrder" min="1" max="5" value="1" required style="width:60px;" /> 차
            </div>
            <div class="form-group">
                <label style="display:inline-block; width:120px;">결재자 유형:</label>
                <select name="approverType" required>
                    <option value="MY_DEPT_LEADER">기안자 소속 부서장</option>
                    <option value="PARENT_DEPT_LEADER">기안자 상위 부서장</option>
                </select>
            </div>
            <button type="submit" class="btn btn-add">등록하기</button>
        </form>
    </div>

    <h3>현재 등록된 결재 규칙 목록</h3>
    <table>
        <thead>
            <tr>
                <th>No (규칙ID)</th>
                <th>적용 양식</th>
                <th>결재 순서</th>
                <th>결재자 유형</th>
                <th>관리</th>
            </tr>
        </thead>
        <tbody>
            <c:forEach var="rule" items="${rules}">
                <tr>
                    <td>${rule.ruleId}</td>
                    <td>${rule.formNm}</td>
                    <td>${rule.appOrder}차</td>
                    <td>
                        <c:choose>
                            <c:when test="${rule.approverType == 'MY_DEPT_LEADER'}">기안자 소속 부서장</c:when>
                            <c:when test="${rule.approverType == 'PARENT_DEPT_LEADER'}">기안자 상위 부서장</c:when>
                            <c:otherwise>${rule.approverType}</c:otherwise>
                        </c:choose>
                    </td>
                    <td>
                        <form action="/admin/rules/delete" method="post" onsubmit="return confirm('이 규칙을 삭제하시겠습니까?');" style="margin:0;">
                            <input type="hidden" name="ruleId" value="${rule.ruleId}" />
                            <button type="submit" class="btn">삭제</button>
                        </form>
                    </td>
                </tr>
            </c:forEach>
            <c:if test="${empty rules}">
                <tr><td colspan="5">등록된 규칙이 없습니다.</td></tr>
            </c:if>
        </tbody>
    </table>
</body>
</html>

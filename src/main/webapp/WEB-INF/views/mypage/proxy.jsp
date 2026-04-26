<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html>
<head>
    <title>마이페이지 - 대결자 설정</title>
    <style>
        body { font-family: sans-serif; padding: 20px; }
        table { border-collapse: collapse; width: 100%; margin-top: 20px; }
        th, td { border: 1px solid #ddd; padding: 8px; text-align: center; }
        th { background-color: #f2f2f2; }
        .btn { padding: 5px 10px; background-color: #f44336; color: white; border: none; cursor: pointer; border-radius: 4px; }
        .btn-add { background-color: #4CAF50; padding: 10px 15px; font-size:14px; }
        .form-group { margin-bottom: 15px; }
        .header { display: flex; justify-content: space-between; align-items: center; border-bottom: 1px solid #ddd; padding-bottom: 10px; margin-bottom: 20px; }
        .status-y { color: green; font-weight: bold; }
        .status-n { color: #999; }
    </style>
</head>
<body>
    <div class="header">
        <h2>[마이페이지] 대결자(Proxy) 설정</h2>
        <div>
            <a href="/appr/list" style="text-decoration:none; color:#008CBA; font-weight:bold;">메인으로 돌아가기</a>
        </div>
    </div>

    <div style="background-color:#f9f9f9; padding:20px; border:1px solid #ddd; border-radius:4px; margin-bottom:30px;">
        <h3>새로운 대결자 등록</h3>
        <p style="font-size:13px; color:#666;">휴가, 출장 등의 사유로 결재가 불가능할 때 나를 대신하여 결재할 사람을 지정합니다.</p>
        <form action="/mypage/proxy/add" method="post">
            <div class="form-group">
                <label style="display:inline-block; width:120px;">대리인 선택:</label>
                <select name="proxyId" required>
                    <option value="">-- 대리인 선택 --</option>
                    <c:forEach var="user" items="${users}">
                        <!-- 본인은 선택 불가 -->
                        <c:if test="${user.userId != currentUser.userId}">
                            <option value="${user.userId}">${user.userNm} (${user.positionNm})</option>
                        </c:if>
                    </c:forEach>
                </select>
            </div>
            <div class="form-group">
                <label style="display:inline-block; width:120px;">시작일:</label>
                <input type="date" name="startDt" required />
            </div>
            <div class="form-group">
                <label style="display:inline-block; width:120px;">종료일:</label>
                <input type="date" name="endDt" required />
            </div>
            <button type="submit" class="btn btn-add">등록하기</button>
        </form>
    </div>

    <h3>나의 대결자 지정 내역</h3>
    <table>
        <thead>
            <tr>
                <th>No</th>
                <th>대리인 (Proxy)</th>
                <th>적용 시작일</th>
                <th>적용 종료일</th>
                <th>상태</th>
                <th>관리</th>
            </tr>
        </thead>
        <tbody>
            <c:forEach var="proxy" items="${proxies}">
                <tr>
                    <td>${proxy.configId}</td>
                    <td>${proxy.proxyNm}</td>
                    <td>${proxy.startDt}</td>
                    <td>${proxy.endDt}</td>
                    <td>
                        <c:if test="${proxy.useYn == 'Y'}"><span class="status-y">사용중</span></c:if>
                        <c:if test="${proxy.useYn == 'N'}"><span class="status-n">해제됨</span></c:if>
                    </td>
                    <td>
                        <c:if test="${proxy.useYn == 'Y'}">
                            <form action="/mypage/proxy/disable" method="post" onsubmit="return confirm('이 대결자 설정을 해제하시겠습니까?');" style="margin:0;">
                                <input type="hidden" name="configId" value="${proxy.configId}" />
                                <button type="submit" class="btn">해제</button>
                            </form>
                        </c:if>
                        <c:if test="${proxy.useYn == 'N'}">
                            -
                        </c:if>
                    </td>
                </tr>
            </c:forEach>
            <c:if test="${empty proxies}">
                <tr><td colspan="6">등록된 대결자 내역이 없습니다.</td></tr>
            </c:if>
        </tbody>
    </table>
</body>
</html>

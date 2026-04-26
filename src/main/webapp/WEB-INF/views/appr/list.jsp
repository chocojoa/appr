<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html>
<head>
    <title>결재 문서함</title>
    <style>
        table { border-collapse: collapse; width: 100%; margin-top: 20px; }
        th, td { border: 1px solid #ddd; padding: 8px; text-align: center; }
        th { background-color: #f2f2f2; }
        .btn { padding: 10px 15px; background-color: #4CAF50; color: white; text-decoration: none; border-radius: 4px; display: inline-block; }
        .tabs { margin-top: 20px; border-bottom: 2px solid #ddd; padding-bottom: 10px; }
        .tabs a { text-decoration: none; padding: 10px 20px; color: #666; font-weight: bold; border-radius: 4px 4px 0 0; }
        .tabs a.active { background-color: #008CBA; color: white; }
        .header { display: flex; justify-content: space-between; align-items: center; background-color: #f8f9fa; padding: 10px 20px; border-bottom: 1px solid #ddd; margin-bottom: 20px;}
        .user-info { font-weight: bold; }
        .btn-small { padding: 5px 10px; background-color: #f44336; color: white; text-decoration: none; border-radius: 4px; font-size: 12px; margin-left: 10px;}
    </style>
</head>
<body style="margin: 0; padding: 0 20px;">
    <div class="header">
        <h2>전자결재 시스템</h2>
        <div class="user-info">
            <c:if test="${currentUser != null}">
                현재 접속: <span style="color:#008CBA;">${currentUser.userNm} (${currentUser.positionNm})</span>
                <a href="/mypage/proxy" class="btn-small" style="background-color:#FF9800;">대결자 설정</a>
                <a href="/admin/rules" class="btn-small" style="background-color:#9C27B0;">결재 규칙 관리(Admin)</a>
                <a href="/appr/logout" class="btn-small" style="background-color:#f44336;">로그아웃</a>
            </c:if>
            <c:if test="${currentUser == null}">
                현재 접속: <span style="color:#f44336;">로그인 안됨</span>
                <a href="/appr/login" class="btn-small" style="background-color:#008CBA;">접속하기</a>
            </c:if>
        </div>
    </div>

    <a href="/appr/draft" class="btn">새 결재 기안</a>
    
    <div class="tabs">
        <a href="/appr/list?type=all" class="${currentType == 'all' ? 'active' : ''}">전체 문서함</a>
        <a href="/appr/list?type=draft" class="${currentType == 'draft' ? 'active' : ''}">기안 문서함</a>
        <a href="/appr/list?type=pending" class="${currentType == 'pending' ? 'active' : ''}">결재 대기함</a>
        <a href="/appr/list?type=done" class="${currentType == 'done' ? 'active' : ''}">결재 완료함</a>
    </div>
    
    <table>
        <thead>
            <tr>
                <th>문서번호</th>
                <th>양식</th>
                <th>제목</th>
                <th>기안자</th>
                <th>기안일시</th>
                <th>상태</th>
            </tr>
        </thead>
        <tbody>
            <c:forEach var="doc" items="${docList}">
                <tr>
                    <td><a href="/appr/detail?docId=${doc.docId}">${doc.docId}</a></td>
                    <td>${doc.formNm}</td>
                    <td style="text-align: left;"><a href="/appr/detail?docId=${doc.docId}">${doc.title}</a></td>
                    <td>${doc.drafterNm}</td>
                    <td>${doc.regDtStr}</td>
                    <td>${doc.docStatus}</td>
                </tr>
            </c:forEach>
        </tbody>
    </table>
</body>
</html>

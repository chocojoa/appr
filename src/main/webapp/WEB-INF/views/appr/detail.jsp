<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html>
<head>
    <title>결재 문서 상세</title>
    <style>
        body { font-family: sans-serif; }
        .section { margin-bottom: 30px; }
        table { border-collapse: collapse; width: 100%; }
        th, td { border: 1px solid #ddd; padding: 8px; }
        th { background-color: #f2f2f2; width: 150px; }
        .btn { padding: 5px 10px; cursor: pointer; }
        .btn-approve { background-color: #4CAF50; color: white; }
        .btn-reject { background-color: #f44336; color: white; }
        .form-group { margin-bottom: 15px; }
    </style>
</head>
<body>
    <h2>결재 문서 상세</h2>
    <a href="/appr/list">목록으로</a>
    <hr>
    
    <div class="section">
        <h3>문서 정보</h3>
        <table>
            <tr>
                <th>문서번호</th><td>${doc.docId}</td>
                <th>상태</th><td>${doc.docStatus}</td>
            </tr>
            <tr>
                <th>양식</th><td>${doc.formNm}</td>
                <th>기안자</th><td>${doc.drafterNm}</td>
            </tr>
            <tr>
                <th>제목</th><td colspan="3">${doc.title}</td>
            </tr>
            <tr>
                <th>내용</th><td colspan="3"><pre>${doc.content}</pre></td>
            </tr>
        </table>
    </div>

    <div class="section">
        <h3>결재선</h3>
        <table>
            <thead>
                <tr>
                    <th>순서</th>
                    <th>결재자</th>
                    <th>상태</th>
                    <th>의견</th>
                    <th>결재처리</th>
                </tr>
            </thead>
            <tbody>
                <c:forEach var="line" items="${appLines}">
                    <tr>
                        <td style="text-align:center;">${line.appOrder}</td>
                        <td style="text-align:center;">
                            ${line.approverNm} (${line.positionNm})
                            <c:if test="${line.isProxy == 'Y'}">
                                <br/><span style="color:#FF9800; font-size:11px;">▶ 대결: ${line.actualAppNm}</span>
                            </c:if>
                        </td>
                        <td style="text-align:center;">${line.appStatus}</td>
                        <td>${line.appComment}</td>
                        <td style="text-align:center;">
                            <!-- 결재 순서 제어 (내 차례인지 확인) -->
                            <c:if test="${line.appStatus == 'WAIT' && doc.docStatus != 'REJECT' && line.appOrder == currentAppOrder}">
                                <c:if test="${canApprove}">
                                    <form action="/appr/process" method="post" style="display:inline-block; text-align:left;">
                                        <input type="hidden" name="lineId" value="${line.lineId}" />
                                        <input type="hidden" name="docId" value="${doc.docId}" />
                                        <input type="hidden" name="actualAppId" value="${currentUser.userId}" />
                                        <input type="text" name="comment" placeholder="결재 의견 입력" style="width:150px;"/>
                                        <button type="submit" name="status" value="APPROVE" class="btn btn-approve">승인</button>
                                        <button type="submit" name="status" value="REJECT" class="btn btn-reject">반려</button>
                                    </form>
                                </c:if>
                                <c:if test="${!canApprove}">
                                    <span style="color:#999; font-size:12px;">결재 권한 없음</span>
                                </c:if>
                            </c:if>
                            <c:if test="${line.appStatus == 'WAIT' && line.appOrder != currentAppOrder}">
                                <span style="color:#999; font-size:12px;">대기중</span>
                            </c:if>
                        </td>
                    </tr>
                </c:forEach>
            </tbody>
        </table>
    </div>
</body>
</html>

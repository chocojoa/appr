<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html>
<head>
    <title>새 결재 기안</title>
    <style>
        body { font-family: sans-serif; }
        .form-group { margin-bottom: 15px; }
        label { display: inline-block; width: 100px; font-weight: bold; }
        input[type="text"], textarea, select { width: 400px; padding: 5px; }
        textarea { height: 100px; }
        .btn { padding: 10px 15px; background-color: #008CBA; color: white; border: none; cursor: pointer; }
        .dual-listbox { display: flex; align-items: center; gap: 10px; }
        .dual-listbox select { width: 170px; height: 150px; }
        .dual-listbox .btn-col { display: flex; flex-direction: column; gap: 5px; }
        .dual-listbox .btn-sm { padding: 5px; cursor: pointer; border: 1px solid #ccc; background: #f9f9f9; }
    </style>
</head>
<body>
    <h2>새 결재 기안 작성</h2>
    <a href="/appr/list">목록으로</a>
    <hr>

    <form action="/appr/draft" method="post">
        <div class="form-group">
            <label>기안자:</label>
            <c:if test="${currentUser != null}">
                <input type="text" value="${currentUser.userNm} (${currentUser.positionNm})" readonly style="background-color:#eee; border:1px solid #ccc;"/>
                <input type="hidden" name="drafterId" id="drafterId" value="${currentUser.userId}" />
            </c:if>
            <c:if test="${currentUser == null}">
                <select name="drafterId" id="drafterId" required onchange="fetchDefaultApprovers()">
                    <option value="">-- 기안자 선택 --</option>
                    <c:forEach var="user" items="${users}">
                        <option value="${user.userId}">${user.userNm} (${user.positionNm})</option>
                    </c:forEach>
                </select>
                <span style="color:red; font-size:12px;">※ 가급적 우측 상단 [사용자 전환]으로 로그인 후 진행하세요.</span>
            </c:if>
        </div>

        <div class="form-group">
            <label>양식 선택:</label>
            <select name="formId" id="formId" required onchange="fetchDefaultApprovers()">
                <option value="">-- 양식 선택 --</option>
                <c:forEach var="form" items="${forms}">
                    <option value="${form.formId}">${form.formNm}</option>
                </c:forEach>
            </select>
            <button type="button" class="btn" style="padding:5px 10px; font-size:12px; margin-left:10px; background-color:#FF9800;" onclick="fetchDefaultApprovers()">자동 결재선 불러오기</button>
        </div>

        <div class="form-group">
            <label>제목:</label>
            <input type="text" name="title" required />
        </div>

        <div class="form-group">
            <label>내용:</label>
            <textarea name="content"></textarea>
        </div>

        <div class="form-group">
            <label style="vertical-align: top;">결재선 지정:</label>
            <div style="display:inline-block; border: 1px solid #ccc; padding: 10px; width:520px;">
                <p style="margin-top:0; font-size:12px; color:#666;">※ 전체 임직원에서 결재자를 [추가]하고, 우측에서 [위/아래]로 순서를 변경하세요.</p>
                <div class="dual-listbox">
                    <div>
                        <div style="font-size:12px; font-weight:bold; margin-bottom:5px;">전체 임직원</div>
                        <select id="availApprovers" multiple>
                            <c:forEach var="user" items="${users}">
                                <option value="${user.userId}">${user.userNm} (${user.positionNm})</option>
                            </c:forEach>
                        </select>
                    </div>
                    <div class="btn-col">
                        <button type="button" class="btn-sm" onclick="addApprover()">추가 &gt;</button>
                        <button type="button" class="btn-sm" onclick="removeApprover()">&lt; 삭제</button>
                    </div>
                    <div>
                        <div style="font-size:12px; font-weight:bold; margin-bottom:5px;">지정된 결재선 (순서대로)</div>
                        <select id="selectedApprovers" name="approverIds" multiple>
                        </select>
                    </div>
                    <div class="btn-col">
                        <button type="button" class="btn-sm" onclick="moveUp()">▲ 위로</button>
                        <button type="button" class="btn-sm" onclick="moveDown()">▼ 아래로</button>
                    </div>
                </div>
            </div>
        </div>

        <button type="submit" class="btn">상신하기</button>
    </form>

    <script src="/js/draft.js"></script>
</body>
</html>

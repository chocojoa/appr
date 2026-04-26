# 데이터 흐름도

## 1. 전체 레이어 구조

```mermaid
flowchart TD
    subgraph Browser["브라우저 (JSP)"]
        UI_LIST["문서함\nlist.jsp"]
        UI_DRAFT["기안 작성\ndraft.jsp"]
        UI_DETAIL["문서 상세/결재\ndetail.jsp"]
        UI_ADMIN["결재규칙 관리\nadmin/rules.jsp"]
        UI_PROXY["대결자 설정\nmypage/proxy.jsp"]
    end

    subgraph Controller["Controller 계층"]
        C_APP["AppController\n/appr/**"]
        C_ADMIN["AdminController\n/admin/**"]
        C_MYPAGE["MyPageController\n/mypage/**"]
    end

    subgraph Service["Service 계층"]
        S_APP["AppService"]
    end

    subgraph Mapper["Mapper 계층 (MyBatis)"]
        M_APP["AppMapper\nAppMapper.xml"]
    end

    subgraph DB["Database (MySQL)"]
        T_USER["TB_USER"]
        T_DEPT["TB_DEPT"]
        T_FORM["TB_APP_FORM"]
        T_RULE["TB_FORM_RULE"]
        T_DOC["TB_APP_DOC"]
        T_LINE["TB_APP_LINE"]
        T_PROXY["TB_PROXY_CONFIG"]
    end

    UI_LIST <-->|HTTP GET /appr/list| C_APP
    UI_DRAFT <-->|HTTP GET/POST /appr/draft| C_APP
    UI_DETAIL <-->|HTTP GET/POST /appr/detail,process| C_APP
    UI_ADMIN <-->|HTTP GET/POST /admin/rules| C_ADMIN
    UI_PROXY <-->|HTTP GET/POST /mypage/proxy| C_MYPAGE

    C_APP --> S_APP
    C_ADMIN --> S_APP
    C_MYPAGE --> S_APP

    S_APP --> M_APP
    M_APP <--> T_USER & T_DEPT & T_FORM & T_RULE & T_DOC & T_LINE & T_PROXY
```

---

## 2. 기안(상신) 데이터 흐름

```mermaid
sequenceDiagram
    actor 기안자
    participant draft.jsp
    participant AppController
    participant AppService
    participant AppMapper
    participant DB

    기안자->>draft.jsp: GET /appr/draft (기안 폼 요청)
    draft.jsp->>AppController: 양식목록, 사용자목록 요청
    AppController->>AppService: getFormList(), getUserList()
    AppService->>AppMapper: selectFormList(), selectUserList()
    AppMapper->>DB: SELECT TB_APP_FORM, TB_USER
    DB-->>draft.jsp: 양식목록, 임직원목록 렌더링

    기안자->>draft.jsp: 양식 선택 (onchange)
    draft.jsp->>AppController: GET /appr/api/default-approvers?formId=&drafterId=
    AppController->>AppService: getDefaultApprovers(formId, drafterId)
    AppService->>AppMapper: selectFormRuleByFormId(formId)
    AppMapper->>DB: SELECT TB_FORM_RULE WHERE FORM_ID=?
    AppService->>AppMapper: selectDeptCdByUserId(drafterId)
    AppMapper->>DB: SELECT DEPT_CD FROM TB_USER
    loop 각 규칙 처리
        AppService->>AppMapper: selectLeaderIdByDeptCd / selectParentDeptCdByDeptCd
        AppMapper->>DB: SELECT TB_DEPT
    end
    AppService-->>draft.jsp: List&lt;UserDto&gt; (자동 결재자 목록)
    Note over draft.jsp: 결재선 박스에 자동 채움<br/>(기안자 본인 제외, 중복 제외)

    기안자->>draft.jsp: 제목/내용 입력 후 [상신하기]
    draft.jsp->>AppController: POST /appr/draft (docDto + approverIds[])
    AppController->>AppService: draft(docDto, approverIds)
    AppService->>AppMapper: insertDoc(docDto) → DOC_STATUS='WAIT'
    AppMapper->>DB: INSERT TB_APP_DOC
    loop approverIds 순서대로
        AppService->>AppMapper: insertAppLine(lineDto) → APP_STATUS='WAIT'
        AppMapper->>DB: INSERT TB_APP_LINE (APP_ORDER=1,2,3...)
    end
    AppController-->>기안자: redirect /appr/list
```

---

## 3. 결재 처리 데이터 흐름

```mermaid
sequenceDiagram
    actor 결재자
    participant detail.jsp
    participant AppController
    participant AppService
    participant AppMapper
    participant DB

    결재자->>detail.jsp: GET /appr/detail?docId=
    AppController->>AppService: getDocDetail(docId), getAppLine(docId)
    AppService->>AppMapper: selectDocById, selectAppLineByDocId
    AppMapper->>DB: JOIN TB_APP_DOC, TB_APP_LINE, TB_USER(원결재자), TB_USER(실제결재자)

    Note over AppController: currentAppOrder 계산<br/>(APP_STATUS='WAIT'인 최소 APP_ORDER)
    AppController->>AppService: canApprove(currentUserId, approverId)
    AppService->>AppMapper: checkProxy(currentUserId, approverId)
    AppMapper->>DB: SELECT TB_PROXY_CONFIG WHERE NOW() BETWEEN START_DT AND END_DT

    detail.jsp-->>결재자: 결재선 표시 (내 차례이면 승인/반려 버튼 노출)

    결재자->>detail.jsp: 의견 입력 후 [승인] 또는 [반려]
    detail.jsp->>AppController: POST /appr/process (lineId, docId, status, comment, actualAppId)
    AppController->>AppService: processApproval(...)

    AppService->>AppMapper: selectAppLineByDocId(docId)
    Note over AppService: actualAppId ≠ approverId이면 IS_PROXY='Y'

    AppService->>AppMapper: updateAppLineStatus(lineDto)
    AppMapper->>DB: UPDATE TB_APP_LINE SET APP_STATUS, ACTUAL_APP_ID, IS_PROXY, PROCESS_DT

    alt 반려(REJECT)
        AppService->>AppMapper: updateDocStatus → DOC_STATUS='REJECT'
    else 승인(APPROVE) - 잔여 WAIT 있음
        AppService->>AppMapper: updateDocStatus → DOC_STATUS='ING'
    else 승인(APPROVE) - 모두 완료
        AppService->>AppMapper: updateDocStatus → DOC_STATUS='DONE'
    end

    AppController-->>결재자: redirect /appr/detail?docId=
```

---

## 4. 자동 결재선 도출 로직

```mermaid
flowchart TD
    A([getDefaultApprovers 호출\nformId, drafterId]) --> B[TB_FORM_RULE 조회\n양식별 규칙 목록]
    B --> C[기안자의 DEPT_CD 조회\nTB_USER]
    C --> D{규칙 순서대로 반복}

    D -->|MY_DEPT_LEADER| E[TB_DEPT.LEADER_ID 조회\n소속 부서장]
    D -->|PARENT_DEPT_LEADER| F[TB_DEPT.PARENT_DEPT_CD 조회]
    F --> G{상위부서 존재?}
    G -->|없음| H[스킵]
    G -->|있음| I[상위부서의 LEADER_ID 조회]

    E --> J{기안자 본인인가?}
    I --> J
    J -->|예| K[스킵 - 자기결재 방지]
    J -->|아니오| L{이미 목록에 있는가?}
    L -->|예| M[스킵 - 중복 방지]
    L -->|아니오| N[결재자 목록에 추가]

    H --> D
    K --> D
    M --> D
    N --> D

    D -->|모든 규칙 처리 완료| O([List&lt;UserDto&gt; 반환])
```

---

## 5. 대결(Proxy) 판단 흐름

```mermaid
flowchart TD
    A([결재 대기함 조회\n또는 결재 권한 체크]) --> B{현재 사용자 ==\n원 결재자?}
    B -->|Yes| C[결재 가능]
    B -->|No| D[TB_PROXY_CONFIG 조회\nPROXY_ID=현재사용자\nABSENTEE_ID=원결재자\nNOW BETWEEN START_DT AND END_DT\nUSE_YN='Y']
    D --> E{활성 대결 설정\n존재?}
    E -->|Yes| C
    E -->|No| F[결재 불가]

    C --> G[처리 시 ACTUAL_APP_ID=현재사용자\nIS_PROXY='Y' 기록]
```

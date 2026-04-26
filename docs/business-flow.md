# 전자결재 업무 흐름도

## 1. 전체 업무 흐름 (역할별)

```mermaid
flowchart TD
    subgraph 기안자
        A1([시작]) --> A2[로그인\n/appr/login]
        A2 --> A3[기안 작성\n/appr/draft]
        A3 --> A4[양식 선택]
        A4 --> A5[자동 결재선 불러오기\n또는 수동 지정]
        A5 --> A6[제목/내용 입력]
        A6 --> A7[상신\nPOST /appr/draft]
        A7 --> A8[문서함에서 진행상태 확인\n/appr/list?type=draft]
    end

    subgraph 결재자
        B1([결재 대기함 확인\n/appr/list?type=pending]) --> B2{대기 문서 있음?}
        B2 -->|없음| B1
        B2 -->|있음| B3[문서 상세 조회\n/appr/detail]
        B3 --> B4{결재 권한 있음?\n본인 or 대결 설정}
        B4 -->|없음| B5[조회만 가능]
        B4 -->|있음| B6[의견 입력]
        B6 --> B7{결재 판단}
        B7 -->|승인| B8[승인 처리\nAPP_STATUS=APPROVE]
        B7 -->|반려| B9[반려 처리\nAPP_STATUS=REJECT]
        B8 --> B10{마지막 결재자?}
        B10 -->|아니오| B11[다음 결재자에게\n차례 넘어감\nDOC_STATUS=ING]
        B10 -->|예| B12[문서 최종 완료\nDOC_STATUS=DONE]
        B9 --> B13[문서 전체 반려\nDOC_STATUS=REJECT]
    end

    subgraph 대결자_설정
        C1[마이페이지\n/mypage/proxy] --> C2[대리인 지정\n+ 부재 기간 설정]
        C2 --> C3[TB_PROXY_CONFIG 저장\nUSE_YN=Y]
        C3 --> C4[부재 기간 중\n대리인 결재 대기함에 자동 노출]
    end

    subgraph 관리자
        D1[결재규칙 관리\n/admin/rules] --> D2{규칙 조작}
        D2 -->|추가| D3[양식 + 순서 + 결재자유형 등록\nTB_FORM_RULE INSERT]
        D2 -->|삭제| D4[규칙 삭제\nTB_FORM_RULE DELETE]
        D3 & D4 --> D5[이후 기안 시\n자동 결재선에 반영]
    end

    A7 -.->|문서 생성 후\n결재 차례 할당| B1
```

---

## 2. 결재 상태 전이도

```mermaid
stateDiagram-v2
    direction LR

    [*] --> WAIT : 기안자 상신\ninsertDoc

    WAIT --> ING : 1차 결재자 승인\n(다음 결재자 존재)
    WAIT --> DONE : 1차 결재자 승인\n(단독 결재선)
    WAIT --> REJECT : 1차 결재자 반려

    ING --> ING : 중간 결재자 승인\n(다음 결재자 존재)
    ING --> DONE : 마지막 결재자 승인
    ING --> REJECT : 중간 결재자 반려

    DONE --> [*]
    REJECT --> [*]
```

---

## 3. 화면 간 이동 흐름

```mermaid
flowchart LR
    LOGIN["/appr/login\n로그인"] -->|로그인 성공| LIST

    LIST["/appr/list\n문서함\n전체·기안·대기·완료"] -->|새 기안| DRAFT
    LIST -->|문서 클릭| DETAIL

    DRAFT["/appr/draft\n기안 작성"] -->|상신 완료| LIST

    DETAIL["/appr/detail\n문서 상세 + 결재 처리"] -->|승인/반려| DETAIL
    DETAIL -->|목록으로| LIST

    LIST -->|우측 상단| PROXY["/mypage/proxy\n대결자 설정"]
    LIST -->|우측 상단| RULES["/admin/rules\n결재규칙 관리"]
    LIST -->|우측 상단| LOGIN

    PROXY -->|메인으로| LIST
    RULES -->|메인으로| LIST
```

---

## 4. 샘플 데이터 기준 결재 시나리오

```mermaid
sequenceDiagram
    participant 박사원 as 박사원 (기안자)
    participant 이팀장 as 이팀장 (1차 결재)
    participant 최과장 as 최과장 (이팀장 대결자)
    participant 김대표 as 김대표 (2차 결재)

    Note over 박사원,김대표: [시나리오 1] 연차신청서 - 정상 완료 (DOC-20260420-001)
    박사원->>이팀장: 연차신청서 상신
    이팀장->>이팀장: 승인 → DOC_STATUS=DONE

    Note over 박사원,김대표: [시나리오 2] 지출결의서 - 진행 중 (DOC-20260420-002)
    박사원->>이팀장: 지출결의서 상신 (2단계 결재선)
    이팀장->>이팀장: 1차 승인 → DOC_STATUS=ING
    김대표-->>김대표: 2차 결재 대기 중 (WAIT)

    Note over 박사원,김대표: [시나리오 3] 연차신청서 - 대결 상황 (DOC-20260420-003)
    박사원->>이팀장: 연차신청서 상신
    Note over 이팀장,최과장: 이팀장 부재 설정\n(2026-04-01 ~ 04-30)
    최과장->>최과장: 대결로 결재 대기함에 노출
    최과장->>최과장: 대결 승인 → IS_PROXY='Y'\nACTUAL_APP_ID=USER_CHOI
```

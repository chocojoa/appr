# DB 테이블 관계도 (ERD)

```mermaid
erDiagram

    TB_USER {
        varchar USER_ID PK "사번"
        varchar USER_NM "이름"
        varchar DEPT_CD FK "소속부서코드"
        varchar POSITION_NM "직급명"
    }

    TB_DEPT {
        varchar DEPT_CD PK "부서코드"
        varchar DEPT_NM "부서명"
        varchar PARENT_DEPT_CD FK "상위부서코드"
        varchar LEADER_ID FK "부서장 사번"
    }

    TB_APP_FORM {
        varchar FORM_ID PK "양식ID"
        varchar FORM_NM "양식명"
        varchar DESCRIPTION "설명"
    }

    TB_FORM_RULE {
        int RULE_ID PK "규칙ID (AUTO)"
        varchar FORM_ID FK "양식ID"
        int APP_ORDER "결재순서"
        varchar APPROVER_TYPE "결재자유형"
    }

    TB_APP_DOC {
        varchar DOC_ID PK "문서번호"
        varchar FORM_ID FK "양식ID"
        varchar DRAFTER_ID FK "기안자 사번"
        varchar TITLE "제목"
        longtext CONTENT "본문"
        varchar DOC_STATUS "문서상태"
        datetime REG_DT "기안일시"
    }

    TB_APP_LINE {
        bigint LINE_ID PK "결재선ID (AUTO)"
        varchar DOC_ID FK "문서번호"
        varchar APPROVER_ID FK "원 결재자 사번"
        varchar ACTUAL_APP_ID FK "실제 결재자 사번"
        int APP_ORDER "결재순서"
        varchar APP_STATUS "결재상태"
        char IS_PROXY "대결여부 Y/N"
        datetime PROCESS_DT "처리일시"
        varchar APP_COMMENT "결재의견"
    }

    TB_PROXY_CONFIG {
        int CONFIG_ID PK "설정ID (AUTO)"
        varchar ABSENTEE_ID FK "부재자 사번"
        varchar PROXY_ID FK "대리인 사번"
        datetime START_DT "시작일시"
        datetime END_DT "종료일시"
        char USE_YN "사용여부 Y/N"
    }

    TB_DEPT ||--o{ TB_DEPT : "상위부서 (자기참조)"
    TB_DEPT ||--o{ TB_USER : "소속"
    TB_DEPT ||--o| TB_USER : "부서장"

    TB_APP_FORM ||--o{ TB_FORM_RULE : "양식별 결재규칙"
    TB_APP_FORM ||--o{ TB_APP_DOC : "양식으로 기안"

    TB_USER ||--o{ TB_APP_DOC : "기안자"
    TB_APP_DOC ||--o{ TB_APP_LINE : "결재선 구성"

    TB_USER ||--o{ TB_APP_LINE : "원 결재자 (APPROVER_ID)"
    TB_USER ||--o{ TB_APP_LINE : "실제 결재자 (ACTUAL_APP_ID)"

    TB_USER ||--o{ TB_PROXY_CONFIG : "부재자 (ABSENTEE_ID)"
    TB_USER ||--o{ TB_PROXY_CONFIG : "대리인 (PROXY_ID)"
```

## 주요 상태값

### TB_APP_DOC.DOC_STATUS
| 값 | 설명 |
|----|------|
| `WAIT` | 기안 후 첫 번째 결재자 미처리 상태 |
| `ING` | 1명 이상 승인, 다음 결재자 대기 중 |
| `DONE` | 모든 결재선 승인 완료 |
| `REJECT` | 결재선 중 1명이라도 반려 |

### TB_APP_LINE.APP_STATUS
| 값 | 설명 |
|----|------|
| `WAIT` | 아직 처리 전 (내 차례가 아닐 수도 있음) |
| `APPROVE` | 승인 |
| `REJECT` | 반려 |

### TB_FORM_RULE.APPROVER_TYPE
| 값 | 설명 |
|----|------|
| `MY_DEPT_LEADER` | 기안자 소속 부서장 (TB_DEPT.LEADER_ID) |
| `PARENT_DEPT_LEADER` | 소속 부서의 상위 부서장 |

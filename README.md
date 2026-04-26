# 전자결재 시스템 (Electronic Approval System)

Spring Boot + JSP + MyBatis + MySQL 기반의 전자결재 흐름을 학습하기 위한 샘플 프로젝트입니다.  
기안 → 결재선 지정 → 순차 승인/반려 → 대결(Proxy) 처리까지의 핵심 업무 흐름을 구현합니다.

---

## 기술 스택

| 구분 | 기술 |
|------|------|
| Language | Java 21 |
| Framework | Spring Boot 4.0.5 |
| View | JSP + JSTL (Jakarta) |
| Persistence | MyBatis 4.0.1 |
| Database | MySQL 8.0 |
| Migration | Flyway |
| Build | Gradle |

---

## 주요 기능

- **로그인 / 세션 관리** — 사용자 선택 로그인, HandlerInterceptor 기반 접근 제어
- **기안 작성** — 양식 선택, 자동 결재선 불러오기, 수동 결재선 지정
- **결재 처리** — 순차 승인 / 반려, 문서 상태 자동 전이 (WAIT → ING → DONE / REJECT)
- **대결 (Proxy)** — 부재자 설정 시 대리인 결재 대기함 노출 및 대결 처리
- **결재 규칙 관리** — 양식별 자동 결재선 규칙 등록 (소속 부서장, 상위 부서장)
- **문서함** — 전체 / 기안 / 결재대기 / 완료 탭 조회

---

## 결재 상태 흐름

```
기안자 상신
    └─ WAIT
         ├─ 1차 결재자 승인 (단독) ──────────────► DONE
         ├─ 1차 결재자 승인 (다음 결재자 있음) ──► ING ──► DONE
         └─ 결재자 반려 ───────────────────────────────► REJECT
```

---

## 시작하기

### 사전 요구사항

- JDK 21+
- MySQL 8.0+
- Gradle (또는 Wrapper 사용)

### 1. 데이터베이스 생성

```sql
CREATE DATABASE appr CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
CREATE USER 'your_db_username'@'localhost' IDENTIFIED BY 'your_db_password';
GRANT ALL PRIVILEGES ON appr.* TO 'your_db_username'@'localhost';
FLUSH PRIVILEGES;
```

### 2. 설정 파일 확인

`src/main/resources/application.yaml`에서 DB 접속 정보를 환경에 맞게 수정하세요.

```yaml
spring:
  datasource:
    url: jdbc:mysql://localhost:3306/appr?useSSL=false&allowPublicKeyRetrieval=true&serverTimezone=UTC
    username: your_db_username
    password: 'your_db_password'
```

### 3. 실행

```bash
./gradlew bootRun
```

서버 기동 시 Flyway가 자동으로 테이블을 생성하고 샘플 데이터를 삽입합니다.

### 4. 접속

```
http://localhost:8080/appr/login
```

---

## 샘플 사용자

| 사번 | 이름 | 직급 | 부서 |
|------|------|------|------|
| USER_PARK | 박사원 | 사원 | 개발팀 |
| USER_TEAM | 이팀장 | 팀장 | 개발팀 (부서장) |
| USER_CHOI | 최과장 | 과장 | 개발팀 |
| USER_CEO | 김대표 | 대표이사 | 본사 (부서장) |

> 비밀번호 없이 사용자를 선택해 로그인합니다. 샘플 학습 목적의 구현입니다.

---

## 샘플 시나리오

| 문서 ID | 양식 | 내용 | 상태 |
|---------|------|------|------|
| DOC-20260420-001 | 연차 신청서 | 박사원 기안 → 이팀장 승인 완료 | DONE |
| DOC-20260420-002 | 지출 결의서 | 박사원 기안 → 이팀장 1차 승인 → 김대표 대기 중 | ING |
| DOC-20260420-003 | 연차 신청서 | 박사원 기안 → 이팀장 부재 → 최과장 대결 대기 | WAIT |

---

## 프로젝트 구조

```
src/
├── main/
│   ├── java/com/lollipop/appr/
│   │   ├── config/          # Flyway, LoginInterceptor, WebConfig
│   │   ├── controller/      # AppController, AdminController, MyPageController
│   │   ├── dto/             # AppDocDto, AppLineDto, UserDto 등
│   │   ├── mapper/          # MyBatis Mapper 인터페이스
│   │   └── service/         # AppService
│   ├── resources/
│   │   ├── db/migration/    # Flyway SQL (V1__init.sql)
│   │   ├── mapper/          # MyBatis XML (AppMapper.xml)
│   │   └── application.yaml
│   └── webapp/
│       ├── js/              # 외부 JS 파일 (draft.js)
│       └── WEB-INF/views/   # JSP 뷰 (appr/, admin/, mypage/)
└── docs/
    ├── erd.md               # ERD (Mermaid)
    ├── data-flow.md         # 데이터 흐름도 (Mermaid)
    └── business-flow.md     # 업무 흐름도 (Mermaid)
```

---

## 화면 구성

| URL | 설명 |
|-----|------|
| `/appr/login` | 로그인 (사용자 선택) |
| `/appr/list` | 문서함 (전체 / 기안 / 결재대기 / 완료) |
| `/appr/draft` | 새 결재 기안 작성 |
| `/appr/detail?docId=` | 문서 상세 및 결재 처리 |
| `/admin/rules` | 결재 규칙 관리 |
| `/mypage/proxy` | 대결자 설정 |

---

## 데이터베이스 구조

7개 테이블로 구성됩니다. 상세 ERD는 [docs/erd.md](docs/erd.md)를 참고하세요.

| 테이블 | 설명 |
|--------|------|
| TB_USER | 사용자 마스터 |
| TB_DEPT | 부서 마스터 (계층 구조) |
| TB_APP_FORM | 결재 양식 마스터 |
| TB_FORM_RULE | 양식별 자동 결재선 규칙 |
| TB_APP_DOC | 결재 문서 마스터 |
| TB_APP_LINE | 결재선 (순서별 결재자 및 상태) |
| TB_PROXY_CONFIG | 대결자 설정 |

-- 1. 사용자 정보
CREATE TABLE TB_USER (
    USER_ID VARCHAR(50) NOT NULL COMMENT '사번 (PK)',
    USER_NM VARCHAR(50) NOT NULL COMMENT '이름',
    DEPT_CD VARCHAR(50) COMMENT '소속부서코드',
    POSITION_NM VARCHAR(50) COMMENT '직급명 (예: 대리, 과장)',
    PRIMARY KEY (USER_ID)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='사용자 마스터';

-- 2. 부서 정보
CREATE TABLE TB_DEPT (
    DEPT_CD VARCHAR(50) NOT NULL COMMENT '부서코드 (PK)',
    DEPT_NM VARCHAR(100) NOT NULL COMMENT '부서명',
    PARENT_DEPT_CD VARCHAR(50) COMMENT '상위부서코드',
    LEADER_ID VARCHAR(50) COMMENT '부서장 사번 (TB_USER)',
    PRIMARY KEY (DEPT_CD)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='부서 마스터';

-- 3. 결재 양식
CREATE TABLE TB_APP_FORM (
    FORM_ID VARCHAR(50) NOT NULL COMMENT '양식 ID (예: LEAVE_01)',
    FORM_NM VARCHAR(100) NOT NULL COMMENT '양식명 (예: 휴가신청서)',
    DESCRIPTION VARCHAR(255) COMMENT '양식 설명',
    PRIMARY KEY (FORM_ID)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='결재 양식 마스터';

-- 4. 양식별 기본 결재선 규칙 (자동 생성용)
CREATE TABLE TB_FORM_RULE (
    RULE_ID INT AUTO_INCREMENT NOT NULL COMMENT '규칙 고유번호',
    FORM_ID VARCHAR(50) NOT NULL COMMENT '양식 ID',
    APP_ORDER INT NOT NULL COMMENT '결재 순서',
    APPROVER_TYPE VARCHAR(50) NOT NULL COMMENT '결재자 유형 (예: MY_DEPT_LEADER, PARENT_DEPT_LEADER)',
    PRIMARY KEY (RULE_ID)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='양식별 기본 결재 규칙';

-- 5. 결재 문서 마스터
CREATE TABLE TB_APP_DOC (
    DOC_ID VARCHAR(50) NOT NULL COMMENT '문서 번호 (예: 20260420-001)',
    FORM_ID VARCHAR(50) NOT NULL COMMENT '양식 ID',
    DRAFTER_ID VARCHAR(50) NOT NULL COMMENT '기안자 사번',
    TITLE VARCHAR(200) NOT NULL COMMENT '제목',
    CONTENT LONGTEXT COMMENT '본문 데이터',
    DOC_STATUS VARCHAR(20) NOT NULL DEFAULT 'WAIT' COMMENT '문서 상태 (WAIT:대기, ING:진행중, DONE:완료, REJECT:반려)',
    REG_DT DATETIME DEFAULT CURRENT_TIMESTAMP COMMENT '기안일시',
    PRIMARY KEY (DOC_ID)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='결재 문서 마스터';

-- 6. 결재선 상세 (트랜잭션 핵심)
CREATE TABLE TB_APP_LINE (
    LINE_ID BIGINT AUTO_INCREMENT NOT NULL COMMENT '결재선 ID',
    DOC_ID VARCHAR(50) NOT NULL COMMENT '문서 번호',
    APPROVER_ID VARCHAR(50) NOT NULL COMMENT '원 결재자 사번',
    ACTUAL_APP_ID VARCHAR(50) COMMENT '실제 결재자 사번 (대결 시 기록)',
    APP_ORDER INT NOT NULL COMMENT '결재 순서',
    APP_STATUS VARCHAR(20) NOT NULL DEFAULT 'WAIT' COMMENT '결재 상태 (WAIT, APPROVE, REJECT)',
    IS_PROXY CHAR(1) DEFAULT 'N' COMMENT '대결 여부 (Y/N)',
    PROCESS_DT DATETIME COMMENT '처리일시',
    APP_COMMENT VARCHAR(500) COMMENT '결재 의견',
    PRIMARY KEY (LINE_ID)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='결재선 상세 이력';

-- 7. 대결(부재) 설정
CREATE TABLE TB_PROXY_CONFIG (
    CONFIG_ID INT AUTO_INCREMENT NOT NULL COMMENT '설정 ID',
    ABSENTEE_ID VARCHAR(50) NOT NULL COMMENT '부재자 사번',
    PROXY_ID VARCHAR(50) NOT NULL COMMENT '대리인 사번',
    START_DT DATETIME NOT NULL COMMENT '시작일시',
    END_DT DATETIME NOT NULL COMMENT '종료일시',
    USE_YN CHAR(1) DEFAULT 'Y' COMMENT '사용 여부',
    PRIMARY KEY (CONFIG_ID)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='대결 설정 마스터';


-- ==========================================
-- 1. 부서 및 사용자 기초 데이터 세팅
-- ==========================================

-- 부서 정보 (본사, 개발팀)
INSERT INTO TB_DEPT (DEPT_CD, DEPT_NM, PARENT_DEPT_CD, LEADER_ID) VALUES 
('D_100', '본사', NULL, 'USER_CEO'),         -- 본사 (최상위)
('D_200', '개발팀', 'D_100', 'USER_TEAM');   -- 개발팀 (상위: 본사, 부서장: 이팀장)

-- 사용자 정보
INSERT INTO TB_USER (USER_ID, USER_NM, DEPT_CD, POSITION_NM) VALUES 
('USER_CEO', '김대표', 'D_100', '대표이사'),
('USER_TEAM', '이팀장', 'D_200', '팀장'),
('USER_CHOI', '최과장', 'D_200', '과장'),
('USER_PARK', '박사원', 'D_200', '사원');

-- ==========================================
-- 2. 시스템 설정 데이터 (양식, 규칙, 대결)
-- ==========================================

-- 결재 양식
INSERT INTO TB_APP_FORM (FORM_ID, FORM_NM, DESCRIPTION) VALUES 
('FORM_LEAVE', '연차 신청서', '개인 연차 및 반차 신청용'),
('FORM_EXPENSE', '지출 결의서', '법인카드 및 개인 비용 청구용');

-- 양식별 결재선 규칙 (자동 지정용)
-- 1) 연차 신청서: 소속 부서장 1명만 결재하면 끝
INSERT INTO TB_FORM_RULE (FORM_ID, APP_ORDER, APPROVER_TYPE) VALUES 
('FORM_LEAVE', 1, 'MY_DEPT_LEADER');

-- 2) 지출 결의서: 1차 소속 부서장 -> 2차 상위 부서장(본사 대표)
INSERT INTO TB_FORM_RULE (FORM_ID, APP_ORDER, APPROVER_TYPE) VALUES 
('FORM_EXPENSE', 1, 'MY_DEPT_LEADER'),
('FORM_EXPENSE', 2, 'PARENT_DEPT_LEADER');

-- 대결(Proxy) 설정: 이팀장이 휴가중이라 최과장이 대리 결재를 하도록 설정
INSERT INTO TB_PROXY_CONFIG (ABSENTEE_ID, PROXY_ID, START_DT, END_DT, USE_YN) VALUES 
('USER_TEAM', 'USER_CHOI', '2026-04-01 00:00:00', '2026-04-30 23:59:59', 'Y');

-- ==========================================
-- 3. 결재 진행 시나리오 데이터
-- ==========================================

-- [시나리오 1] 연차 신청서 (기안자: 박사원 / 상태: 완료)
-- 박사원이 기안했고, 이팀장이 결재 완료한 문서
INSERT INTO TB_APP_DOC (DOC_ID, FORM_ID, DRAFTER_ID, TITLE, CONTENT, DOC_STATUS, REG_DT) VALUES 
('DOC-20260420-001', 'FORM_LEAVE', 'USER_PARK', '4월 25일 연차 신청합니다.', '개인 사정으로 연차 신청합니다.', 'DONE', '2026-04-20 09:00:00');

-- 시나리오 1의 결재선 (이팀장이 정상적으로 승인함)
INSERT INTO TB_APP_LINE (DOC_ID, APPROVER_ID, ACTUAL_APP_ID, APP_ORDER, APP_STATUS, IS_PROXY, PROCESS_DT, APP_COMMENT) VALUES 
('DOC-20260420-001', 'USER_TEAM', 'USER_TEAM', 1, 'APPROVE', 'N', '2026-04-20 10:00:00', '푹 쉬고 오세요.');


-- [시나리오 2] 지출 결의서 (기안자: 박사원 / 상태: 진행중)
-- 이팀장은 승인했고, 김대표가 결재 대기중인 문서
INSERT INTO TB_APP_DOC (DOC_ID, FORM_ID, DRAFTER_ID, TITLE, CONTENT, DOC_STATUS, REG_DT) VALUES 
('DOC-20260420-002', 'FORM_EXPENSE', 'USER_PARK', '도서 구입비 청구', '스프링 부트 서적 구입 (35,000원)', 'ING', '2026-04-20 11:00:00');

-- 시나리오 2의 결재선 (1차 승인, 2차 대기)
INSERT INTO TB_APP_LINE (DOC_ID, APPROVER_ID, ACTUAL_APP_ID, APP_ORDER, APP_STATUS, IS_PROXY, PROCESS_DT, APP_COMMENT) VALUES 
('DOC-20260420-002', 'USER_TEAM', 'USER_TEAM', 1, 'APPROVE', 'N', '2026-04-20 11:30:00', '승인합니다.'),
('DOC-20260420-002', 'USER_CEO', NULL, 2, 'WAIT', 'N', NULL, NULL);


-- [시나리오 3] 연차 신청서 - 대결 상황 (기안자: 박사원 / 상태: 대기중)
-- 방금 기안됨. 원래 이팀장이 결재해야 하지만 대결 설정으로 인해 최과장 화면에 보여야 함.
INSERT INTO TB_APP_DOC (DOC_ID, FORM_ID, DRAFTER_ID, TITLE, CONTENT, DOC_STATUS, REG_DT) VALUES 
('DOC-20260420-003', 'FORM_LEAVE', 'USER_PARK', '5월 2일 연차 신청', '어린이날 행사 참석용', 'WAIT', '2026-04-20 14:00:00');

-- 시나리오 3의 결재선 (아직 아무도 승인 안 한 대기 상태)
INSERT INTO TB_APP_LINE (DOC_ID, APPROVER_ID, ACTUAL_APP_ID, APP_ORDER, APP_STATUS, IS_PROXY, PROCESS_DT, APP_COMMENT) VALUES 
('DOC-20260420-003', 'USER_TEAM', NULL, 1, 'WAIT', 'N', NULL, NULL);
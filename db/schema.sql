-- PIT LANE 게시판 전체 스키마 (Oracle 11g 이상)
-- 빈 DB에 처음 설치할 때 이 파일 하나만 실행하면 됩니다.
-- 이미 테이블이 있는 DB에서는 실행하지 마세요. (기존 테이블을 지우거나 바꾸는 문장은 없습니다.)
-- 상품과 장바구니는 DB를 사용하지 않습니다. (catalog.jspf, 세션)

-- 1. 회원
CREATE TABLE members (
    member_id   VARCHAR2(30) PRIMARY KEY,
    member_name VARCHAR2(50) NOT NULL,
    passwd      VARCHAR2(64) NOT NULL,                      -- SHA-256 해시
    reg_date    TIMESTAMP DEFAULT SYSTIMESTAMP NOT NULL
);

-- 2. 문의 게시판 (답글, 첨부파일 포함)
-- 원본 생성문이 프로젝트에 없어 코드에서 쓰는 컬럼을 기준으로 작성했습니다.
CREATE TABLE board (
    num              NUMBER PRIMARY KEY,
    writer           VARCHAR2(50) NOT NULL,
    passwd           VARCHAR2(30) NOT NULL,                 -- 글 수정·삭제용 비밀번호
    subject          VARCHAR2(200) NOT NULL,
    content          VARCHAR2(4000) NOT NULL,
    readCnt          NUMBER DEFAULT 0 NOT NULL,
    ref              NUMBER NOT NULL,                       -- 글 묶음 번호
    ref_step         NUMBER DEFAULT 0 NOT NULL,             -- 묶음 안의 순서
    ref_level        NUMBER DEFAULT 0 NOT NULL,             -- 0: 문의, 1 이상: 답글
    reg_date         TIMESTAMP DEFAULT SYSTIMESTAMP NOT NULL,
    ip               VARCHAR2(45),
    org_file_name    VARCHAR2(255),
    stored_file_name VARCHAR2(255),
    file_size        NUMBER(19) DEFAULT 0 NOT NULL,
    secret           NUMBER(1) DEFAULT 0 NOT NULL CONSTRAINT ck_board_secret CHECK (secret IN (0, 1)), -- 1: 비밀글
    member_id        VARCHAR2(30) CONSTRAINT fk_board_member REFERENCES members(member_id) ON DELETE SET NULL -- 작성자 아이디
);
CREATE SEQUENCE board_seq START WITH 1 INCREMENT BY 1 NOCACHE NOCYCLE;

-- 3. 댓글
CREATE TABLE board_comment (
    comment_id NUMBER PRIMARY KEY,
    board_num  NUMBER NOT NULL,
    member_id  VARCHAR2(30) NOT NULL,
    writer     VARCHAR2(50) NOT NULL,
    content    VARCHAR2(1000) NOT NULL,
    reg_date   TIMESTAMP DEFAULT SYSTIMESTAMP NOT NULL,
    ip         VARCHAR2(45),
    CONSTRAINT fk_board_comment_board
        FOREIGN KEY (board_num) REFERENCES board(num) ON DELETE CASCADE,
    CONSTRAINT fk_board_comment_member
        FOREIGN KEY (member_id) REFERENCES members(member_id)
);
CREATE SEQUENCE board_comment_seq START WITH 1 INCREMENT BY 1 NOCACHE NOCYCLE;

-- 4. 관리자
CREATE TABLE inquiry_admin (
    member_id VARCHAR2(30) PRIMARY KEY REFERENCES members(member_id) ON DELETE CASCADE
);

-- 5. 문의 공식 답변
CREATE TABLE inquiry_answer (
    board_num  NUMBER PRIMARY KEY REFERENCES board(num) ON DELETE CASCADE,
    author_id  VARCHAR2(30) NOT NULL REFERENCES members(member_id),
    body       CLOB NOT NULL,
    updated_at TIMESTAMP DEFAULT SYSTIMESTAMP NOT NULL,
    revision   NUMBER DEFAULT 1 NOT NULL
);

-- 6. 관리자 지정: 사이트에서 회원가입한 뒤 아이디를 바꿔 실행하세요.
-- INSERT INTO inquiry_admin(member_id) VALUES ('관리자아이디');
-- COMMIT;

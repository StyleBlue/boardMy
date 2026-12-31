-- 비밀글 기능: 이미 설치된 DB에 한 번만 실행하세요. (새 설치는 schema.sql에 포함)
-- 이전 글은 모두 공개 글로 남고 member_id는 비어 있습니다.
-- 회원이 삭제되면 member_id를 비워, 같은 아이디로 다시 가입한 사람이 비밀글을 볼 수 없게 합니다.
ALTER TABLE board ADD (
    secret    NUMBER(1) DEFAULT 0 NOT NULL CONSTRAINT ck_board_secret CHECK (secret IN (0, 1)),
    member_id VARCHAR2(30) CONSTRAINT fk_board_member REFERENCES members(member_id) ON DELETE SET NULL
);

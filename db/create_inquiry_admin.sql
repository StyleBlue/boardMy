CREATE TABLE inquiry_admin (
    member_id VARCHAR2(30) PRIMARY KEY REFERENCES members(member_id) ON DELETE CASCADE
);
CREATE TABLE inquiry_answer (
    board_num NUMBER PRIMARY KEY REFERENCES board(num) ON DELETE CASCADE,
    author_id VARCHAR2(30) NOT NULL REFERENCES members(member_id),
    body CLOB NOT NULL,
    updated_at TIMESTAMP DEFAULT SYSTIMESTAMP NOT NULL,
    revision NUMBER DEFAULT 1 NOT NULL
);
INSERT INTO inquiry_admin(member_id) VALUES ('koziro');
COMMIT;

DECLARE
BEGIN
    EXECUTE IMMEDIATE '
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
        )';
EXCEPTION
    WHEN OTHERS THEN
        IF SQLCODE != -955 THEN
            RAISE;
        END IF;
END;
/

DECLARE
BEGIN
    EXECUTE IMMEDIATE '
        CREATE SEQUENCE board_comment_seq
        START WITH 1
        INCREMENT BY 1
        NOCACHE
        NOCYCLE';
EXCEPTION
    WHEN OTHERS THEN
        IF SQLCODE != -955 THEN
            RAISE;
        END IF;
END;
/

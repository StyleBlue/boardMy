package spring.mvc.boardMy.dao;

import java.nio.charset.StandardCharsets;
import java.util.*;
import javax.sql.DataSource;
import org.springframework.dao.DataIntegrityViolationException;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.jdbc.datasource.DataSourceTransactionManager;
import org.springframework.jdbc.datasource.lookup.JndiDataSourceLookup;
import org.springframework.transaction.TransactionStatus;
import org.springframework.transaction.support.TransactionCallback;
import org.springframework.transaction.support.TransactionTemplate;
import spring.mvc.boardMy.util.PasswordUtil;

public final class MemberStore {
    public static final int PAGE_SIZE = 15;
    public enum Removal { DONE, HAS_COMMENTS, BLOCKED }

    private final JdbcTemplate db;
    private final TransactionTemplate tx;
    private static final String AUTH = "EXISTS (SELECT 1 FROM inquiry_admin WHERE member_id=?)";
    private static final String NOT_ADMIN = "NOT EXISTS (SELECT 1 FROM inquiry_admin x WHERE x.member_id=members.member_id)";
    private static final String COLUMNS = "m.member_id,m.member_name,m.reg_date,"
        + "(SELECT COUNT(*) FROM inquiry_admin a WHERE a.member_id=m.member_id) is_admin,"
        + "(SELECT COUNT(*) FROM board_comment c WHERE c.member_id=m.member_id) comment_count";
    private static final String MATCH = " WHERE (INSTR(LOWER(m.member_id),LOWER(?))>0 OR INSTR(LOWER(m.member_name),LOWER(?))>0)";

    public MemberStore() {
        this(new JndiDataSourceLookup().getDataSource("java:comp/env/jdbc/Oracle11g"));
    }

    public MemberStore(DataSource source) {
        db = new JdbcTemplate(source);
        tx = new TransactionTemplate(new DataSourceTransactionManager(source));
    }

    public int count(String keyword) {
        return keyword.isEmpty() ? db.queryForObject("SELECT COUNT(*) FROM members m", Integer.class)
            : db.queryForObject("SELECT COUNT(*) FROM members m" + MATCH, Integer.class, keyword, keyword);
    }

    public List<Map<String,Object>> list(String keyword, int page) {
        List<Object> args = new ArrayList<>();
        if (!keyword.isEmpty()) args.addAll(Arrays.asList(keyword, keyword));
        args.add((page-1)*PAGE_SIZE+1);
        args.add(page*PAGE_SIZE);
        return db.queryForList("SELECT * FROM (SELECT " + COLUMNS
            + ",ROW_NUMBER() OVER (ORDER BY m.reg_date DESC,m.member_id) rn FROM members m"
            + (keyword.isEmpty() ? "" : MATCH) + ") WHERE rn BETWEEN ? AND ? ORDER BY rn", args.toArray());
    }

    public Map<String,Object> detail(String id) {
        List<Map<String,Object>> rows = db.queryForList("SELECT " + COLUMNS + " FROM members m WHERE m.member_id=?", id);
        return rows.isEmpty() ? null : rows.get(0);
    }

    /** members.member_name is VARCHAR2(50) in bytes, so Korean names take three bytes a character. */
    public static boolean validName(String name) {
        return name != null && !name.trim().isEmpty() && name.trim().getBytes(StandardCharsets.UTF_8).length <= 50;
    }

    /** Login trims the password, so surrounding spaces would never match. */
    public static boolean validPassword(String password) {
        return password != null && password.equals(password.trim()) && password.length() >= 8 && password.length() <= 64;
    }

    public boolean rename(String admin, String id, String name) {
        return validName(name)
            && db.update("UPDATE members SET member_name=? WHERE member_id=? AND " + AUTH, name.trim(), id, admin) == 1;
    }

    public boolean resetPassword(String admin, String id, String password) {
        return validPassword(password)
            && db.update("UPDATE members SET passwd=? WHERE member_id=? AND " + NOT_ADMIN + " AND " + AUTH,
                PasswordUtil.sha256(password), id, admin) == 1;
    }

    public Removal remove(final String admin, final String id, final boolean withComments) {
        try {
            return tx.execute(new TransactionCallback<Removal>() {
                @Override
                public Removal doInTransaction(TransactionStatus status) {
                    int comments = db.queryForObject("SELECT COUNT(*) FROM board_comment WHERE member_id=?", Integer.class, id);
                    if (comments > 0 && !withComments) return Removal.HAS_COMMENTS;
                    if (comments > 0) db.update("DELETE FROM board_comment WHERE member_id=?", id);
                    if (db.update("DELETE FROM members WHERE member_id=? AND " + NOT_ADMIN + " AND " + AUTH, id, admin) == 1)
                        return Removal.DONE;
                    status.setRollbackOnly();
                    return Removal.BLOCKED;
                }
            });
        } catch (DataIntegrityViolationException referenced) {
            return Removal.BLOCKED;
        }
    }
}

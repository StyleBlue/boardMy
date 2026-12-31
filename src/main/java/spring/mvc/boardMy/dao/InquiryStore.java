package spring.mvc.boardMy.dao;

import java.util.*;
import javax.sql.DataSource;
import org.springframework.dao.DuplicateKeyException;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.jdbc.datasource.lookup.JndiDataSourceLookup;
import spring.mvc.boardMy.dto.BoardDTO;

public final class InquiryStore {
    private final JdbcTemplate db;
    private static final String FROM = " FROM board b LEFT JOIN inquiry_answer a ON a.board_num=b.num WHERE b.ref_level=0 ";
    private static final String AUTH = "EXISTS (SELECT 1 FROM inquiry_admin WHERE member_id=?)";

    public InquiryStore() {
        this(new JndiDataSourceLookup().getDataSource("java:comp/env/jdbc/Oracle11g"));
    }

    public InquiryStore(DataSource source) {
        db = new JdbcTemplate(source);
    }

    public boolean isAdmin(String member) {
        return member != null && db.queryForObject("SELECT COUNT(*) FROM inquiry_admin WHERE member_id=?", Integer.class, member) == 1;
    }

    public Map<Integer,Boolean> statuses(List<BoardDTO> posts) {
        Map<Integer,Boolean> result = new HashMap<>();
        if (posts == null || posts.isEmpty()) return result;
        List<Integer> ids = new ArrayList<>();
        for (BoardDTO post : posts) ids.add(post.getNum());
        String marks = String.join(",", Collections.nCopies(ids.size(), "?"));
        for (Integer id : db.queryForList("SELECT board_num FROM inquiry_answer WHERE board_num IN (" + marks + ")", Integer.class, ids.toArray()))
            result.put(id, true);
        return result;
    }

    public Map<String,Object> detail(int id) {
        List<Map<String,Object>> rows = db.queryForList("SELECT b.num,b.writer,b.subject,b.content,b.reg_date,b.org_file_name,b.secret,"
            + "a.body,a.updated_at,NVL(a.revision,0) revision" + FROM + "AND b.num=?",id);
        return rows.isEmpty() ? null : rows.get(0);
    }

    public Map<String,Object> counts() {
        return db.queryForMap("SELECT COUNT(*) total,COUNT(a.board_num) done_count" + FROM);
    }

    public List<Map<String,Object>> list(String filter, int page) {
        String condition = "open".equals(filter) ? "AND a.board_num IS NULL " :
            "done".equals(filter) ? "AND a.board_num IS NOT NULL " : "";
        return db.queryForList("SELECT * FROM (SELECT b.num,b.writer,b.subject,b.reg_date,b.secret,a.revision,"
            + "ROW_NUMBER() OVER (ORDER BY b.num DESC) rn" + FROM + condition + ") WHERE rn BETWEEN ? AND ? ORDER BY rn",
            (page-1)*15+1,page*15);
    }

    public boolean save(String member, int id, int revision, String body) {
        if (body == null || body.trim().isEmpty() || body.length() > 2000 || revision < 0) return false;
        if (revision > 0) {
            return db.update("UPDATE inquiry_answer SET body=?,author_id=?,updated_at=SYSTIMESTAMP,revision=revision+1 "
                + "WHERE board_num=? AND revision=? AND " + AUTH, body,member,id,revision,member) == 1;
        }
        try {
            return db.update("INSERT INTO inquiry_answer(board_num,author_id,body) SELECT num,?,? FROM board "
                + "WHERE num=? AND ref_level=0 AND " + AUTH, member,body,id,member) == 1;
        } catch (DuplicateKeyException stale) {
            return false;
        }
    }
}
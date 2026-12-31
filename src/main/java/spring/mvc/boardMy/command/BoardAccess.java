package spring.mvc.boardMy.command;

import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpSession;
import javax.sql.DataSource;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import spring.mvc.boardMy.dao.InquiryStore;
import spring.mvc.boardMy.dto.BoardDTO;

/** Only the author and the inquiry admins may open a secret post. */
@Service
public class BoardAccess {
	public static final String DENIED_VIEW = "/board/secretDenied";

	private final InquiryStore inquiries;

	@Autowired
	public BoardAccess(DataSource dataSource) {
		inquiries = new InquiryStore(dataSource);
	}

	public String memberId(HttpServletRequest req) {
		HttpSession session = req.getSession(false);
		return session == null ? null : (String) session.getAttribute("loginMemberId");
	}

	public boolean isAdmin(String memberId) {
		return inquiries.isAdmin(memberId);
	}

	public boolean denies(BoardDTO post, HttpServletRequest req) {
		if (post == null || !post.isSecret()) {
			return false;
		}
		String memberId = memberId(req);
		return !isAuthor(post, memberId) && !isAdmin(memberId);
	}

	/** Same rule for a list, with the admin lookup done once by the caller. */
	public static boolean denies(BoardDTO post, String memberId, boolean admin) {
		return post.isSecret() && !admin && !isAuthor(post, memberId);
	}

	private static boolean isAuthor(BoardDTO post, String memberId) {
		return memberId != null && memberId.equals(post.getMember_id());
	}
}

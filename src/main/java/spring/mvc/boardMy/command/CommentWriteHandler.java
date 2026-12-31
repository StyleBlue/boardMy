package spring.mvc.boardMy.command;

import java.io.UnsupportedEncodingException;
import java.net.URLEncoder;
import java.sql.Timestamp;
import java.util.Map;

import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpSession;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.dao.DataAccessException;
import org.springframework.stereotype.Service;
import org.springframework.ui.Model;

import spring.mvc.boardMy.dao.BoardDAO;
import spring.mvc.boardMy.dto.CommentDTO;

@Service("commentwritehandler")
public class CommentWriteHandler implements CommandHandler {

	@Autowired
	private BoardDAO bdao;

	@Autowired
	BoardAccess access;

	@Override
	public String execute(Model m) {
		Map<String, Object> map = m.asMap();
		HttpServletRequest req = (HttpServletRequest) map.get("request");
		HttpSession session = req.getSession(false);

		int num = parseInt(req.getParameter("num"), 0);
		int pageNum = parseInt(req.getParameter("pageNum"), 1);
		int number = parseInt(req.getParameter("number"), 0);
		String returnUrl = buildReturnUrl(num, pageNum, number);

		if (session == null || session.getAttribute("loginMemberId") == null) {
			return "redirect:loginForm?returnUrl=" + encode(returnUrl);
		}

		if (access.denies(bdao.getArticle(num), req)) {
			return BoardAccess.DENIED_VIEW;
		}

		String content = safe(req.getParameter("content"));
		if (num <= 0 || content.isEmpty()) {
			return "redirect:" + returnUrl + "&commentError=empty&skipRead=true";
		}

		CommentDTO commentDto = new CommentDTO();
		commentDto.setBoard_num(num);
		commentDto.setMember_id(String.valueOf(session.getAttribute("loginMemberId")));
		commentDto.setWriter(String.valueOf(session.getAttribute("loginMemberName")));
		commentDto.setContent(content);
		commentDto.setReg_date(new Timestamp(System.currentTimeMillis()));
		commentDto.setIp(req.getRemoteAddr());

		try {
			bdao.insertComment(commentDto);
			return "redirect:" + returnUrl + "&skipRead=true";
		} catch (DataAccessException e) {
			return "redirect:" + returnUrl + "&commentError=unavailable&skipRead=true";
		}
	}

	private int parseInt(String value, int defaultValue) {
		if (value == null || value.trim().isEmpty()) {
			return defaultValue;
		}
		try {
			return Integer.parseInt(value);
		} catch (NumberFormatException e) {
			return defaultValue;
		}
	}

	private String safe(String value) {
		return value == null ? "" : value.trim();
	}

	private String buildReturnUrl(int num, int pageNum, int number) {
		return "contentForm?num=" + num + "&pageNum=" + pageNum + "&number=" + number;
	}

	private String encode(String value) {
		try {
			return URLEncoder.encode(value, "UTF-8");
		} catch (UnsupportedEncodingException e) {
			return "list";
		}
	}
}

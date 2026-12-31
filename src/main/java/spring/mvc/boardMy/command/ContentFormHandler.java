package spring.mvc.boardMy.command;

import java.io.UnsupportedEncodingException;
import java.net.URLEncoder;
import java.util.Collections;
import java.util.List;
import java.util.Map;

import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpSession;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.dao.DataAccessException;
import org.springframework.stereotype.Service;
import org.springframework.ui.Model;

import spring.mvc.boardMy.dao.BoardDAO;
import spring.mvc.boardMy.dto.BoardDTO;
import spring.mvc.boardMy.dto.CommentDTO;

@Service("contentformhandler")
public class ContentFormHandler implements CommandHandler {

	@Autowired
	BoardDAO bdao;

	@Autowired
	BoardAccess access;
	
	@Override
	public String execute(Model m) {
		Map<String, Object> map = m.asMap();
		HttpServletRequest req = (HttpServletRequest) map.get("request");
		HttpSession session = req.getSession(false);
		
		int num = Integer.parseInt(req.getParameter("num"));
		int pageNum = Integer.parseInt(req.getParameter("pageNum"));
		int number = Integer.parseInt(req.getParameter("number"));

		if (session == null || session.getAttribute("loginMemberId") == null) {
			String returnUrl = "contentForm?num=" + num + "&pageNum=" + pageNum + "&number=" + number;
			return "redirect:loginForm?returnUrl=" + encode(returnUrl);
		}

		if (access.denies(bdao.getArticle(num), req)) {
			return BoardAccess.DENIED_VIEW;
		}

		if (!"true".equals(req.getParameter("skipRead"))) {
			bdao.addReadCnt(num);
		}
		BoardDTO bdto = bdao.getArticle(num);
		List<CommentDTO> commentDtos = Collections.emptyList();
		boolean commentFeatureReady = true;
		
		try {
			commentDtos = bdao.getComments(num);
		} catch (DataAccessException e) {
			commentFeatureReady = false;
		}
		
		m.addAttribute("num", num);
		m.addAttribute("pageNum", pageNum);
		m.addAttribute("bdto", bdto);
		m.addAttribute("number", number);
		m.addAttribute("commentDtos", commentDtos);
		m.addAttribute("commentError", req.getParameter("commentError"));
		m.addAttribute("commentFeatureReady", commentFeatureReady);
		
		return "/board/contentForm";
	}

	private String encode(String value) {
		try {
			return URLEncoder.encode(value, "UTF-8");
		} catch (UnsupportedEncodingException e) {
			return "list";
		}
	}
}
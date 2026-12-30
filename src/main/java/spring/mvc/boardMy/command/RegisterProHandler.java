package spring.mvc.boardMy.command;

import java.io.UnsupportedEncodingException;
import java.net.URLEncoder;
import java.sql.Timestamp;
import java.util.Map;

import javax.servlet.http.HttpServletRequest;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.ui.Model;

import spring.mvc.boardMy.dao.MemberDAO;
import spring.mvc.boardMy.dto.MemberDTO;
import spring.mvc.boardMy.util.PasswordUtil;

@Service("registerprohandler")
public class RegisterProHandler implements CommandHandler {

	@Autowired
	private MemberDAO mdao;

	@Override
	public String execute(Model m) {
		Map<String, Object> map = m.asMap();
		HttpServletRequest req = (HttpServletRequest) map.get("request");
		String memberId = safe(req.getParameter("member_id"));
		String memberName = safe(req.getParameter("member_name"));
		String passwd = safe(req.getParameter("passwd"));
		String passwdConfirm = safe(req.getParameter("passwd_confirm"));
		String returnUrl = safe(req.getParameter("returnUrl"));

		if (memberId.isEmpty() || memberName.isEmpty() || passwd.isEmpty() || passwdConfirm.isEmpty()) {
			m.addAttribute("returnUrl", returnUrl);
			m.addAttribute("member_id", memberId);
			m.addAttribute("member_name", memberName);
			m.addAttribute("error", "모든 항목을 입력하세요.");
			return "/member/registerForm";
		}
		if (!passwd.equals(passwdConfirm)) {
			m.addAttribute("returnUrl", returnUrl);
			m.addAttribute("member_id", memberId);
			m.addAttribute("member_name", memberName);
			m.addAttribute("error", "비밀번호가 일치하지 않습니다.");
			return "/member/registerForm";
		}
		if (mdao.idCheck(memberId) > 0) {
			m.addAttribute("returnUrl", returnUrl);
			m.addAttribute("member_id", memberId);
			m.addAttribute("member_name", memberName);
			m.addAttribute("error", "이미 사용 중인 아이디입니다.");
			return "/member/registerForm";
		}

		MemberDTO mdto = new MemberDTO();
		mdto.setMember_id(memberId);
		mdto.setMember_name(memberName);
		mdto.setPasswd(PasswordUtil.sha256(passwd));
		mdto.setReg_date(new Timestamp(System.currentTimeMillis()));
		mdao.insert(mdto);

		// A guest who signed up while adding to the cart goes to the main page after login.
		if ("/shop?pending=1".equals(returnUrl)) {
			returnUrl += "&next=home";
		}

		return "redirect:loginForm?registered=1" + (returnUrl.isEmpty() ? "" : "&returnUrl=" + encode(returnUrl));
	}

	private String encode(String value) {
		try {
			return URLEncoder.encode(value, "UTF-8");
		} catch (UnsupportedEncodingException e) {
			throw new IllegalStateException("UTF-8 not available", e);
		}
	}

	private String safe(String value) {
		return value == null ? "" : value.trim();
	}
}
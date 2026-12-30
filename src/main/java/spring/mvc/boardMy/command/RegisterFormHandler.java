package spring.mvc.boardMy.command;

import javax.servlet.http.HttpServletRequest;

import org.springframework.stereotype.Service;
import org.springframework.ui.Model;

@Service("registerformhandler")
public class RegisterFormHandler implements CommandHandler {
	@Override
	public String execute(Model m) {
		HttpServletRequest req = (HttpServletRequest) m.asMap().get("request");
		m.addAttribute("returnUrl", req.getParameter("returnUrl"));
		return "/member/registerForm";
	}
}
package hospital.filter;

import java.io.IOException;

import hospital.controller.AuthController;
import hospital.model.domain.MemberRole;
import jakarta.servlet.FilterChain;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebFilter;
import jakarta.servlet.http.HttpFilter;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

@WebFilter("/admin/*")
public class AdminFilter extends HttpFilter{
	@Override
	protected void doFilter(HttpServletRequest request, HttpServletResponse response, FilterChain chain)throws IOException, ServletException{
		HttpSession session = request.getSession(false);
		
		if(session == null || AuthController.getLoginMemberId(session) ==  null){
			response.sendRedirect(request.getContextPath() + "/login" );
			return;
		}
		
		if(session.getAttribute(AuthController.SESSION_ROLE) != MemberRole.ADMIN) {
			response.sendRedirect(request.getContextPath() + "/" );
			return;
		}
		chain.doFilter(request, response);
				
	}
}

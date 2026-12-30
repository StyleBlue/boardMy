<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" import="spring.mvc.boardMy.dao.InquiryStore,spring.mvc.boardMy.dao.MemberStore,java.net.URLEncoder,java.util.*" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%
response.setHeader("Cache-Control","no-store");
response.setHeader("X-Frame-Options","DENY");
String base = request.getContextPath() + "/admin/members";
String member = (String)session.getAttribute("loginMemberId");
if (member == null) {
    response.sendRedirect(request.getContextPath() + "/loginForm?returnUrl=admin/members");
    return;
}
if (!new InquiryStore().isAdmin(member)) {
    response.sendError(403);
    return;
}
String token = (String)session.getAttribute("inquiryToken");
if (token == null) {
    token = UUID.randomUUID().toString();
    session.setAttribute("inquiryToken",token);
}
MemberStore store = new MemberStore();
String keyword = request.getParameter("q") == null ? "" : request.getParameter("q").trim();
String id = request.getParameter("id");
int current;
try {
    current = request.getParameter("p") == null ? 1 : Integer.parseInt(request.getParameter("p"));
    if (current < 1 || current > 1000000 || keyword.length() > 50) throw new NumberFormatException();
} catch (NumberFormatException invalid) {
    response.sendError(400);
    return;
}
if ("POST".equals(request.getMethod())) {
    if (!token.equals(request.getParameter("token"))) {
        response.sendError(403);
        return;
    }
    String action = request.getParameter("action");
    String done = null, problem = null;
    if (id == null) {
        response.sendError(400);
        return;
    } else if ("rename".equals(action)) {
        String name = request.getParameter("name");
        if (!MemberStore.validName(name)) problem = "이름을 입력해 주세요. 한글은 16자까지 가능합니다.";
        else if (store.rename(member,id,name)) {
            if (id.equals(member)) session.setAttribute("loginMemberName",name.trim());
            done = "renamed";
        } else problem = "회원 정보가 변경되었습니다. 다시 확인해 주세요.";
    } else if ("password".equals(action)) {
        String password = request.getParameter("password");
        if (!MemberStore.validPassword(password)) problem = "비밀번호는 앞뒤 공백 없이 8~64자로 입력해 주세요.";
        else if (store.resetPassword(member,id,password)) done = "password";
        else problem = "관리자 계정의 비밀번호는 여기서 바꿀 수 없습니다.";
    } else if ("delete".equals(action)) {
        MemberStore.Removal result = store.remove(member,id,"yes".equals(request.getParameter("withComments")));
        if (result == MemberStore.Removal.DONE) {
            response.sendRedirect(base + "?done=deleted");
            return;
        }
        problem = result == MemberStore.Removal.HAS_COMMENTS
            ? "작성한 댓글이 있습니다. 댓글도 함께 삭제하는 데 동의해 주세요."
            : "삭제할 수 없는 회원입니다. 관리자이거나 공식 답변을 작성한 계정입니다.";
    } else {
        response.sendError(400);
        return;
    }
    if (done != null) {
        response.sendRedirect(base + "?id=" + URLEncoder.encode(id,"UTF-8") + "&done=" + done);
        return;
    }
    response.setStatus(409);
    request.setAttribute("problem",problem);
}
if (id != null) {
    Map<String,Object> person = store.detail(id);
    if (person == null) {
        response.sendError(404);
        return;
    }
    request.setAttribute("person",person);
} else {
    request.setAttribute("rows",store.list(keyword,current));
}
request.setAttribute("total",store.count(keyword));
request.setAttribute("keyword",keyword);
request.setAttribute("current",current);
request.setAttribute("pageSize",MemberStore.PAGE_SIZE);
request.setAttribute("base",base);
request.setAttribute("adminPage","members");
%>
<!doctype html>
<html lang="ko">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>회원 관리 | PIT LANE</title>
<link rel="stylesheet" href="${pageContext.request.contextPath}/resources/inquiries.css">
</head>
<body>
<%@ include file="WEB-INF/views/adminMenu.jspf" %>
<main>
<c:choose>
<c:when test="${empty person}">
<h1>회원 관리</h1>
<c:if test="${param.done == 'deleted'}"><p role="status">회원을 삭제했습니다.</p></c:if>
<form class="search" method="get" action="${base}">
<input type="search" name="q" maxlength="50" aria-label="아이디 또는 이름" placeholder="아이디 또는 이름" value="<c:out value='${keyword}'/>">
<button>검색</button>
<span>${empty keyword ? '전체 회원' : '검색 결과'} <b>${total}</b>명</span>
</form>
<section>
<c:if test="${empty rows}"><p>해당하는 회원이 없습니다.</p></c:if>
<c:forEach var="item" items="${rows}">
<c:url var="link" value="/admin/members"><c:param name="id" value="${item.MEMBER_ID}"/></c:url>
<a class="ticket" href="<c:out value='${link}'/>">
<span class="state ${item.IS_ADMIN > 0 ? '' : 'done'}">${item.IS_ADMIN > 0 ? '관리자' : '회원'}</span>
<strong><c:out value="${item.MEMBER_NAME}"/> <small class="sub"><c:out value="${item.MEMBER_ID}"/></small></strong>
<span>댓글 ${item.COMMENT_COUNT}개</span>
<time><fmt:formatDate value="${item.REG_DATE}" pattern="yyyy.MM.dd HH:mm"/></time>
</a>
</c:forEach>
</section>
<div class="pages">
<c:if test="${current > 1}"><c:url var="prev" value="/admin/members"><c:param name="q" value="${keyword}"/><c:param name="p" value="${current-1}"/></c:url><a href="<c:out value='${prev}'/>">← 이전</a></c:if>
<c:if test="${current*pageSize < total}"><c:url var="next" value="/admin/members"><c:param name="q" value="${keyword}"/><c:param name="p" value="${current+1}"/></c:url><a href="<c:out value='${next}'/>">다음 →</a></c:if>
</div>
</c:when>
<c:otherwise>
<a href="${base}">← 회원 목록</a>
<h1><c:out value="${person.MEMBER_NAME}"/></h1>
<c:if test="${not empty problem}"><p role="alert"><c:out value="${problem}"/></p></c:if>
<c:if test="${empty problem and param.done == 'renamed'}"><p role="status">이름을 변경했습니다.</p></c:if>
<c:if test="${empty problem and param.done == 'password'}"><p role="status">비밀번호를 재설정했습니다.</p></c:if>
<c:url var="self" value="/admin/members"><c:param name="id" value="${person.MEMBER_ID}"/></c:url>
<section class="detail">
<time>아이디 <b><c:out value="${person.MEMBER_ID}"/></b> · ${person.IS_ADMIN > 0 ? '관리자' : '일반 회원'} · 댓글 ${person.COMMENT_COUNT}개 · 가입 <fmt:formatDate value="${person.REG_DATE}" pattern="yyyy.MM.dd HH:mm"/></time>
<form method="post" action="<c:out value='${self}'/>">
<input type="hidden" name="token" value="${sessionScope.inquiryToken}">
<input type="hidden" name="action" value="rename">
<h2><label for="name">이름</label></h2>
<div class="actions"><input id="name" name="name" required maxlength="50" value="<c:out value='${person.MEMBER_NAME}'/>"><button>이름 변경</button></div>
<time>이미 작성한 글과 댓글의 작성자 이름은 바뀌지 않습니다.</time>
</form>
<c:choose>
<c:when test="${person.IS_ADMIN > 0}">
<p>관리자 계정은 이 화면에서 비밀번호를 재설정하거나 삭제할 수 없습니다.</p>
</c:when>
<c:otherwise>
<form method="post" action="<c:out value='${self}'/>">
<input type="hidden" name="token" value="${sessionScope.inquiryToken}">
<input type="hidden" name="action" value="password">
<h2><label for="password">비밀번호 재설정</label></h2>
<div class="actions"><input id="password" type="password" name="password" required minlength="8" maxlength="64" autocomplete="new-password" placeholder="새 비밀번호 (8자 이상)"><button>재설정</button></div>
</form>
<form method="post" action="<c:out value='${self}'/>" onsubmit="return confirm('이 회원을 삭제할까요? 되돌릴 수 없습니다.')">
<input type="hidden" name="token" value="${sessionScope.inquiryToken}">
<input type="hidden" name="action" value="delete">
<h2>회원 삭제</h2>
<c:if test="${person.COMMENT_COUNT > 0}"><label><input type="checkbox" name="withComments" value="yes" required> 작성한 댓글 ${person.COMMENT_COUNT}개도 함께 삭제합니다.</label></c:if>
<div class="actions"><time>작성한 게시글은 남습니다. 삭제는 되돌릴 수 없습니다.</time><button>회원 삭제</button></div>
</form>
</c:otherwise>
</c:choose>
</section>
</c:otherwise>
</c:choose>
</main>
</body>
</html>

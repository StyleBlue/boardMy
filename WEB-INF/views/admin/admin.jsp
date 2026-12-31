<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" import="spring.mvc.boardMy.dao.InquiryStore,java.util.*" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%
response.setHeader("Cache-Control","no-store");
response.setHeader("X-Frame-Options","DENY");
String member = (String)session.getAttribute("loginMemberId");
if (member == null) {
    response.sendRedirect(request.getContextPath() + "/loginForm?returnUrl=admin");
    return;
}
InquiryStore store = new InquiryStore();
if (!store.isAdmin(member)) {
    response.sendError(403);
    return;
}
String token = (String)session.getAttribute("inquiryToken");
if (token == null) {
    token = UUID.randomUUID().toString();
    session.setAttribute("inquiryToken",token);
}
String filter = request.getParameter("filter");
if (!"open".equals(filter) && !"done".equals(filter)) filter = "all";
int id, current, revision;
try {
    id = request.getParameter("id") == null ? 0 : Integer.parseInt(request.getParameter("id"));
    current = request.getParameter("p") == null ? 1 : Integer.parseInt(request.getParameter("p"));
    revision = request.getParameter("revision") == null ? 0 : Integer.parseInt(request.getParameter("revision"));
    if (current < 1 || current > 1000000 || id < 0) throw new NumberFormatException();
} catch (NumberFormatException invalid) {
    response.sendError(400);
    return;
}
if ("POST".equals(request.getMethod())) {
    if (!token.equals(request.getParameter("token"))) {
        response.sendError(403);
        return;
    }
    String body = request.getParameter("body");
    if (body == null || body.trim().isEmpty() || body.length() > 2000) {
        request.setAttribute("problem","답변을 1~2,000자로 입력해 주세요.");
    } else if (store.save(member,id,revision,body.trim())) {
        response.sendRedirect(request.getContextPath() + "/admin?id=" + id + "&saved=1");
        return;
    } else {
        response.setStatus(409);
        request.setAttribute("problem","문의나 답변이 변경되었습니다. 최신 내용을 확인한 후 다시 작성해 주세요.");
    }
}
if (id > 0) {
    Map<String,Object> inquiry = store.detail(id);
    if (inquiry == null) {
        response.sendError(404);
        return;
    }
    request.setAttribute("inquiry",inquiry);
} else {
    request.setAttribute("rows",store.list(filter,current));
}
request.setAttribute("stats",store.counts());
request.setAttribute("filter",filter);
request.setAttribute("current",current);
request.setAttribute("adminPage","inquiries");
%>
<!doctype html>
<html lang="ko">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>문의 관리 | PIT LANE</title>
<link rel="stylesheet" href="${pageContext.request.contextPath}/resources/inquiries.css">
</head>
<body>
<%@ include file="../adminMenu.jspf" %>
<main>
<c:set var="waiting" value="${stats.TOTAL - stats.DONE_COUNT}"/>
<c:set var="queue" value="${pageContext.request.contextPath}/admin?filter=${filter}&amp;p=${current}"/>
<c:choose>
<c:when test="${empty inquiry}">
<h1>문의 관리</h1>
<div class="tabs">
<a href="${pageContext.request.contextPath}/admin" aria-current="${filter == 'all'}">전체 문의 <b>${stats.TOTAL}</b></a>
<a href="?filter=open" aria-current="${filter == 'open'}">답변 대기 <b>${waiting}</b></a>
<a href="?filter=done" aria-current="${filter == 'done'}">답변 완료 <b>${stats.DONE_COUNT}</b></a>
</div>
<section>
<c:if test="${empty rows}"><p>해당하는 문의가 없습니다.</p></c:if>
<c:forEach var="item" items="${rows}">
<a class="ticket" href="${queue}&amp;id=${item.NUM}">
<span class="state ${empty item.REVISION ? '' : 'done'}">${empty item.REVISION ? '답변 대기' : '답변 완료'}</span>
<strong><c:if test="${item.SECRET == 1}"><span role="img" aria-label="비밀글">🔒</span> </c:if><c:out value="${item.SUBJECT}"/></strong>
<span><c:out value="${item.WRITER}"/></span>
<time><fmt:formatDate value="${item.REG_DATE}" pattern="yyyy.MM.dd HH:mm"/></time>
</a>
</c:forEach>
</section>
<div class="pages">
<c:if test="${current > 1}"><a href="?filter=${filter}&amp;p=${current-1}">← 이전</a></c:if>
<c:if test="${current*15 < (filter == 'open' ? waiting : (filter == 'done' ? stats.DONE_COUNT : stats.TOTAL))}">
<a href="?filter=${filter}&amp;p=${current+1}">다음 →</a></c:if>
</div>
</c:when>
<c:otherwise>
<a href="${queue}">← 문의 목록</a>
<h1>문의 #${inquiry.NUM}</h1>
<section class="detail">
<h2><c:if test="${inquiry.SECRET == 1}"><span role="img" aria-label="비밀글">🔒</span> </c:if><c:out value="${inquiry.SUBJECT}"/></h2>
<time><c:out value="${inquiry.WRITER}"/> · <fmt:formatDate value="${inquiry.REG_DATE}" pattern="yyyy.MM.dd HH:mm"/></time>
<p><c:out value="${inquiry.CONTENT}"/></p>
<c:if test="${not empty inquiry.ORG_FILE_NAME}"><a href="${pageContext.request.contextPath}/download?num=${inquiry.NUM}">첨부파일 · <c:out value="${inquiry.ORG_FILE_NAME}"/></a></c:if>
<form method="post" action="${queue}&amp;id=${inquiry.NUM}">
<input type="hidden" name="token" value="${sessionScope.inquiryToken}">
<input type="hidden" name="revision" value="${inquiry.REVISION}">
<h2><label for="answer">공식 답변</label></h2>
<c:if test="${not empty inquiry.UPDATED_AT}"><time>마지막 저장 · <fmt:formatDate value="${inquiry.UPDATED_AT}" pattern="yyyy.MM.dd HH:mm"/></time></c:if>
<c:if test="${param.saved == '1' and empty problem and inquiry.REVISION > 0}"><p role="status">고객 게시판에 답변을 게시했습니다.</p></c:if>
<c:if test="${not empty problem}"><p role="alert"><c:out value="${problem}"/></p></c:if>
<textarea id="answer" name="body" required maxlength="2000" rows="9" placeholder="고객에게 전달할 답변을 작성하세요."><c:out value="${inquiry.BODY}"/></textarea>
<div class="actions"><time>${inquiry.SECRET == 1 ? '비밀글 작성자에게만 공개됩니다' : '게시판 회원에게 공개됩니다'} · 최대 2,000자</time>
<button>${inquiry.REVISION > 0 ? '답변 수정' : '답변 등록'}</button></div>
</form>
</section>
</c:otherwise>
</c:choose>
</main>
</body>
</html>
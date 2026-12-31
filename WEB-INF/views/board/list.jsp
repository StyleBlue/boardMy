<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="spring.mvc.boardMy.dao.InquiryStore,spring.mvc.boardMy.dto.BoardDTO,java.util.List" %>
<%
InquiryStore inquiries = new InquiryStore();
request.setAttribute("answered", inquiries.statuses((List<BoardDTO>)request.getAttribute("dtos")));
request.setAttribute("canManage", inquiries.isAdmin((String)session.getAttribute("loginMemberId")));
%>
<!DOCTYPE html>
<html>
<head>
<meta name="viewport" content="width=device-width, initial-scale=1">
<%@ include file="setting.jsp" %>
<link rel="stylesheet" href="<c:url value='/resources/siteMenu.css' />">
<style>
body {
  margin: 0;
  padding: 0;
  font-family: "Malgun Gothic", Arial, sans-serif;
  background:
    linear-gradient(rgba(255,255,255,0.85), rgba(255,255,255,0.85)),
    url("${pageContext.request.contextPath}/resources/imgs/bg_spring.jpg") no-repeat center center fixed;
  background-size: cover;
}

.answer-state {display:inline-block; padding:5px 9px; border-radius:6px; background:#fff1dd; color:#904008; font-size:13px}
.answer-state.done {background:#e0f6ed;color:#08614d}
.board-wrap {
  width: 900px;
  background: rgba(255, 255, 255, 0.95);
  border-radius: 12px;
  box-shadow: 0 8px 25px rgba(0,0,0,0.15);
  padding: 30px;
}

.board-header {
  position: relative;
  min-height: 120px;
  margin-bottom: 12px;
}

.board-title {
  display: flex;
  position: relative;
  isolation: isolate;
  align-items: center;
  box-sizing: border-box;
  min-height: 192px;
  overflow: hidden;
  padding: 32px 44px;
  border-radius: 12px;
  background: #123a28;
  color: #fff;
  text-align: left;
}

.board-title img {
  position: absolute;
  inset: 0;
  z-index: -2;
  width: 100%;
  height: 100%;
  object-fit: cover;
}

.board-title::before {
  position: absolute;
  inset: 0;
  z-index: -1;
  background: linear-gradient(90deg, rgba(5, 29, 18, 0.88), transparent 73%);
  content: "";
}

.board-title h1 {
  margin: 0;
  font-size: clamp(32px, 5vw, 52px);
  font-weight: 800;
  letter-spacing: -0.055em;
}

.search-box {
  text-align: center;
  margin: 18px 0 10px;
}

.search-box select,
.search-box input {
  height: 32px;
  border: 1px solid #cfcfcf;
  border-radius: 6px;
  padding: 0 8px;
  font-family: inherit;
}

.search-box input {
  width: 260px;
}

.search-box button {
  height: 32px;
  border: 0;
  border-radius: 6px;
  background: #2f6b2f;
  color: #fff;
  padding: 0 14px;
  cursor: pointer;
}

table {
  width: 100%;
  border-collapse: collapse;
  margin-top: 15px;
}

th {
  background: #f7f7f7;
  height: 35px;
  border: 1px solid #ddd;
}

td {
  height: 32px;
  border: 1px solid #eee;
  padding: 5px;
  text-align: center;
}

td.subject-cell {
  text-align: center;
  padding: 5px 12px;
}

a {
  text-decoration: none;
  color: #333;
}

a:hover {
  color: #4CAF50;
  font-weight: bold;
}

.subject-link {
  display: inline-flex;
  align-items: center;
  justify-content: center;
  gap: 2px;
}

.subject-wrap {
  display: inline-flex;
  align-items: center;
}
</style>
</head>
<body>
<c:set var="menuPage" value="/list" />
<%@ include file="../siteMenu.jspf" %>
	<center style="margin-top: 20px;">
		<div class="board-wrap">
			<div class="board-header">
				<div class="board-title">
					<img src="${pageContext.request.contextPath}/resources/imgs/inquiry-banner.png" alt="">
					<h1>고객 문의</h1>
				</div>
			</div>

			<div style="color: black; text-align: left;">&#xAE00;&#xBAA9;&#xB85D; (&#xAE00;&#xAC1C;&#xC218;:<b>${cnt}</b>)</div>

			<div class="search-box">
				<form action="${pageContext.request.contextPath}/list" method="get">
					<select name="searchType">
						<option value="subject" ${searchType == 'subject' ? 'selected' : ''}>&#xC81C;&#xBAA9;</option>
						<option value="writer" ${searchType == 'writer' ? 'selected' : ''}>&#xC791;&#xC131;&#xC790;</option>
						<option value="content" ${searchType == 'content' ? 'selected' : ''}>&#xB0B4;&#xC6A9;</option>
					</select>
					<input type="text" name="keyword" value="<c:out value='${keyword}'/>" placeholder="&#xAC80;&#xC0C9;&#xC5B4;&#xB97C; &#xC785;&#xB825;&#xD574; &#xC8FC;&#xC138;&#xC694;.">
					<button type="submit">&#xAC80;&#xC0C9;</button>
					<c:if test="${searching}">
						<button type="button" onclick="window.location='list'">&#xCD08;&#xAE30;&#xD654;</button>
					</c:if>
				</form>
			</div>

			<table>
				<tr>
					<th colspan="6" align="right" style="height: 25px;">
						<c:if test="${canManage}"><a href="admin">문의 관리 ↗</a>　</c:if>
                        <c:if test="${empty sessionScope.loginMemberId}">
							<a href="loginForm?returnUrl=writeForm">문의하기</a>
						</c:if>
						<c:if test="${not empty sessionScope.loginMemberId}">
							<a href="writeForm">문의하기</a>
						</c:if>
					</th>
				</tr>
				<tr>
					<th style="width: 50px;">&#xBC88;&#xD638;</th>
					<th style="width: 460px;">&#xC81C;&#xBAA9;</th>
					<th style="width: 80px;">&#xC791;&#xC131;&#xC790;</th>
					<th style="width: 130px;">&#xC791;&#xC131;&#xC77C;</th>
					<th style="width: 70px;">&#xC870;&#xD68C;&#xC218;</th>
					<th style="width: 110px;">답변 상태</th>
				</tr>

				<c:if test="${cnt > 0}">
					<c:forEach var="article" items="${dtos}">
						<tr>
							<td>${number}<c:set var="number" value="${number - 1}" /></td>
							<td class="subject-cell">
								<c:url var="detailUrl" value="/contentForm">
									<c:param name="num" value="${article.num}" />
									<c:param name="pageNum" value="${pageNum}" />
									<c:param name="number" value="${number + 1}" />
								</c:url>
								<c:url var="loginDetailUrl" value="/loginForm">
									<c:param name="returnUrl" value="contentForm?num=${article.num}&pageNum=${pageNum}&number=${number + 1}" />
								</c:url>
								<div class="subject-wrap" style="margin-left:${article.ref_level * 28}px;">
									<a class="subject-link" href="${empty sessionScope.loginMemberId ? loginDetailUrl : detailUrl}">
										<c:if test="${article.ref_level > 0}">
											<img src="${project}imgs/re.gif" border="0" width="20" height="15" />
											<span>RE : </span>
										</c:if>
										<c:if test="${article.secret}"><span role="img" aria-label="비밀글">🔒</span></c:if>
										<span><c:out value="${article.subject}"/></span>
										<c:if test="${article.readCnt > 10}">
											<img src="${project}imgs/hot.gif" border="0" width="20" height="15" />
										</c:if>
									</a>
								</div>
							</td>
							<td><c:out value="${article.writer}"/></td>
							<td><fmt:formatDate type="both" pattern="yyyy-MM-dd HH:mm" value="${article.reg_date}" /></td>
							<td>${article.readCnt}</td>
							<td>
                                <c:if test="${article.ref_level == 0}">
                                    <span class="answer-state ${answered[article.num] ? 'done' : ''}">${answered[article.num] ? '답변 완료' : '답변 대기'}</span>
                                </c:if>
                            </td>
						</tr>
					</c:forEach>
				</c:if>

				<c:if test="${cnt == 0}">
					<tr>
						<td colspan="6" align="center" style="height: 40px;">&#xAC80;&#xC0C9; &#xACB0;&#xACFC;&#xAC00; &#xC5C6;&#xC2B5;&#xB2C8;&#xB2E4;.</td>
					</tr>
				</c:if>
			</table>
			
			<div style="color:black; margin-top: 10px;">
				<c:if test="${cnt > 0}">
					<c:if test="${startPage > pageBlock}">
						<a href="${pageContext.request.contextPath}/list?pageNum=1${searchQuery}">[&#xCC98;&#xC74C;]</a>
						<a href="${pageContext.request.contextPath}/list?pageNum=${startPage - pageBlock}${searchQuery}">[&#xC774;&#xC804;]</a>
					</c:if>
					<c:forEach var="i" begin="${startPage}" end="${endPage}">
						<c:if test="${i == currentPage}">
							<b>[${i}]</b>
						</c:if>
						<c:if test="${i != currentPage}">
							<a href="${pageContext.request.contextPath}/list?pageNum=${i}${searchQuery}">[${i}]</a>
						</c:if>
					</c:forEach>
					<c:if test="${pageCount > endPage}">
						<a href="${pageContext.request.contextPath}/list?pageNum=${startPage + pageBlock}${searchQuery}">[&#xB2E4;&#xC74C;]</a>
						<a href="${pageContext.request.contextPath}/list?pageNum=${pageCount}${searchQuery}">[&#xB9C8;&#xC9C0;&#xB9C9;]</a>
					</c:if>
				</c:if>
			</div>
		</div>
	</center>
</body>
</html>

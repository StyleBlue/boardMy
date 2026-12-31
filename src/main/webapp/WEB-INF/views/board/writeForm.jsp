<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>

<!DOCTYPE html>
<html lang="ko">
<head>
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>문의 작성 | PIT LANE</title>
<%@ include file="setting.jsp"%>
<link rel="stylesheet" href="${pageContext.request.contextPath}/resources/siteMenu.css">
<style>
body {margin:0;padding:0;color:#171d2a;background:#f4f5f8;font:15px Arial,"Malgun Gothic",sans-serif}
main {max-width:680px;margin:32px auto;background:white;padding:clamp(16px,4vw,40px);border-radius:16px}
h2 {color:#171d2a;margin:0 0 12px}
p {color:#626876;line-height:1.7}
table {width:100%;border:0;font:inherit}
th,td {padding:12px 0;border:0;background:white;color:#171d2a}
th:first-child:not([colspan]) {width:26%;text-align:left}
main .input {width:100% !important;box-sizing:border-box;padding:10px;font:inherit;height:auto;border:1px solid #d5dbe4;border-radius:7px}
main .inputButton {width:auto;height:auto;padding:12px 18px;border:0;border-radius:8px;cursor:pointer;background:#eef0f3;color:#151821;font:bold 14px Arial}
main input[type=submit] {background:#ce301e;color:white}
</style>
</head>
<body onload="writeFocus()">
	<c:set var="menuPage" value="/list"/>
    <%@ include file="../siteMenu.jspf" %>
    <main>
    <h2>${num == 0 ? '고객 문의 작성' : '일반 답글 작성'}</h2>
    <p>비밀글이 아니면 다른 회원도 볼 수 있습니다. 연락처나 주문번호 등 개인정보는 적지 마세요.</p>
	<form name="writeform" action="writePro" method="post" enctype="multipart/form-data" onsubmit="return writeCheck()">
		<input type="hidden" name="num" value="${num}">
		<input type="hidden" name="ref" value="${ref}">
		<input type="hidden" name="ref_step" value="${ref_step}">
		<input type="hidden" name="ref_level" value="${ref_level}">
		
		<table>
			<tr>
				<th>작성자</th>
				<td>
					<input class="input" type="text" name="writer" maxlength="20" style="float:left; width:110px; background:#f4f4f4;" value="<c:out value='${sessionScope.loginMemberName}'/>" readonly>
				</td>
			</tr>
			<tr>
				<th>게시글 비밀번호</th>
				<td>
					<input class="input" type="password" name="passwd" maxlength="10" style="float:left; width:110px;">
				</td>
			</tr>
			<tr>
				<th>제목</th>
				<td>
					<input class="input" type="text" name="subject" maxlength="50" style="float:left; width:260px;">
				</td>
			</tr>
			<tr>
				<th>내용</th>
				<td>
					<textarea class="input" rows="10" cols="38" name="content" required></textarea>
				</td>
			</tr>
			<c:if test="${num == 0}">
			<tr>
				<th>공개 설정</th>
				<td>
					<label><input type="checkbox" name="secret" value="1"> 🔒 비밀글 (작성자와 관리자만 볼 수 있습니다)</label>
				</td>
			</tr>
			</c:if>
			<tr>
				<th>첨부파일</th>
				<td>
					<input class="input" type="file" name="uploadFile" style="float:left; width:260px;">
				</td>
			</tr>
			<tr>
				<th colspan="2">
					<input class="inputButton" type="submit" value="${num == 0 ? '문의 등록' : '답글 등록'}">
					<input class="inputButton" type="reset" value="취소">
					<input class="inputButton" type="button" value="목록" onclick="window.location='${pageContext.request.contextPath}/list';">
				</th>
			</tr>
		</table>
	</form>
</main>
</body>
</html>
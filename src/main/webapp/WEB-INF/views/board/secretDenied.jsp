<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<% response.setStatus(403); %>
<!DOCTYPE html>
<html lang="ko">
<head>
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>비밀글 | PIT LANE</title>
<%@ include file="setting.jsp"%>
<link rel="stylesheet" href="${pageContext.request.contextPath}/resources/siteMenu.css">
<style>
body {margin:0;padding:0;color:#171d2a;background:#f4f5f8;font:15px Arial,"Malgun Gothic",sans-serif}
main {max-width:680px;margin:32px auto;background:white;padding:40px;border-radius:16px;text-align:center}
main p {color:#626876;line-height:1.7}
main a {display:inline-block;padding:12px 18px;border-radius:8px;background:#ce301e;color:white;text-decoration:none}
</style>
</head>
<body>
<c:set var="menuPage" value="/list"/>
<%@ include file="../siteMenu.jspf" %>
<main>
<h2>🔒 비밀글입니다</h2>
<p>작성자와 관리자만 볼 수 있으며, 답글은 쓸 수 없습니다.</p>
<a href="${pageContext.request.contextPath}/list">문의 게시판으로</a>
</main>
</body>
</html>

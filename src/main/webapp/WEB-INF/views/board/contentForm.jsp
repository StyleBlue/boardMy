<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>

<%@ page import="spring.mvc.boardMy.dao.InquiryStore,spring.mvc.boardMy.dto.BoardDTO" %>
<%
BoardDTO inquiryPost = (BoardDTO)request.getAttribute("bdto");
if (inquiryPost != null && inquiryPost.getRef_level() == 0) {
    InquiryStore inquiries = new InquiryStore();
    request.setAttribute("official", inquiries.detail(inquiryPost.getNum()));
    request.setAttribute("canManage", inquiries.isAdmin((String)session.getAttribute("loginMemberId")));
}
%>
<!DOCTYPE html>
<html>
<head>
<%@ include file="setting.jsp" %>
<title>문의 상세 | PIT LANE</title>
<link rel="stylesheet" href="${pageContext.request.contextPath}/resources/siteMenu.css">
<style>
body {
  margin: 0;
  padding: 0;
  font-family: "Malgun Gothic", Arial, sans-serif;
  background: linear-gradient(180deg, #f7fbf2 0%, #eef4ff 100%);
}
.detail-wrap {
  color:#171d2a;
  font-size:15px;
  width: 920px;
  margin: 20px auto 80px;
  background: #fff;
  border-radius: 18px;
  box-shadow: 0 18px 40px rgba(30, 60, 90, 0.12);
  padding: 32px;
}
table {
  width: 100%;
  border-collapse: collapse;
  border: 1px solid #222;
}
th, td {
  border: 1px solid #222;
  padding: 14px;
}
th {
  width: 140px;
  background: #f8faf7;
}
.action-row {
  text-align: center;
  padding-top: 18px;
}
.action-row input {
  margin: 0 4px;
  padding: 10px 16px;
  border: 0;
  border-radius: 10px;
  background: #2f6b2f;
  color: #fff;
  cursor: pointer;
}
.action-row input.secondary {
  background: #7a8592;
}
.comment-section {
  margin-top: 34px;
}
.comment-section h3 {
  margin-bottom: 14px;
}
.comment-box {
  border: 1px solid #e6ebf0;
  border-radius: 14px;
  padding: 18px;
  margin-bottom: 12px;
  background: #fcfdff;
}
.comment-meta {
  display: flex;
  justify-content: space-between;
  color: #58606b;
  font-size: 14px;
  margin-bottom: 8px;
}
.comment-body {
  white-space: pre-wrap;
  line-height: 1.6;
  color: #222;
}
.comment-form {
  border: 1px solid #dce6d9;
  border-radius: 16px;
  background: #f9fcf7;
  padding: 18px;
}
.comment-form textarea {
  width: 100%;
  min-height: 110px;
  box-sizing: border-box;
  border: 1px solid #cfd8cc;
  border-radius: 12px;
  padding: 12px;
  font-family: inherit;
}
.comment-form .row {
  display: flex;
  justify-content: space-between;
  align-items: center;
  margin-bottom: 10px;
}
.comment-form button,
.login-link {
  display: inline-block;
  padding: 10px 16px;
  border: 0;
  border-radius: 10px;
  background: #2f6b2f;
  color: #fff;
  text-decoration: none;
  cursor: pointer;
}
.empty-message,
.error-message,
.info-message {
  padding: 14px;
  border-radius: 12px;
}
.empty-message {
  background: #f6f7f9;
  color: #666;
}
.error-message {
  background: #fff1f1;
  color: #c23737;
  margin-bottom: 10px;
}
.info-message {
  background: #eef4ff;
  color: #33507a;
  margin-bottom: 10px;
}
</style>
</head>
<body>
<c:set var="menuPage" value="/list" />
<%@ include file="../siteMenu.jspf" %>
<div class="detail-wrap">
  <h2>문의 상세</h2>
  <table>
    <tr>
      <th>글번호</th>
      <td>${number}</td>
      <th>조회수</th>
      <td align="center">${bdto.readCnt}</td>
    </tr>
    <tr>
      <th>작성자</th>
      <td align="center"><c:out value="${bdto.writer}"/></td>
      <th>작성일</th>
      <td><fmt:formatDate type="both" pattern="yyyy-MM-dd HH:mm" value="${bdto.reg_date}" /></td>
    </tr>
    <tr>
      <th>제목</th>
      <td colspan="3"><c:out value="${bdto.subject}"/></td>
    </tr>
    <tr>
      <th>내용</th>
      <td colspan="3" style="white-space: pre-wrap; line-height: 1.7;"><c:out value="${bdto.content}"/></td>
    </tr>
    <tr>
      <th>첨부파일</th>
      <td colspan="3">
        <c:if test="${not empty bdto.org_file_name}">
          <a href="download?num=${bdto.num}"><c:out value="${bdto.org_file_name}"/></a>
          (<fmt:formatNumber value="${bdto.file_size}" pattern="#,##0" /> bytes)
        </c:if>
        <c:if test="${empty bdto.org_file_name}">
          없음
        </c:if>
      </td>
    </tr>
  </table>

  <c:if test="${not empty official}">
    <section style="margin-top:24px;padding:22px;background:#f1f8f5;border-left:4px solid #187657;color:#163a31;font-size:15px">
      <strong>고객센터 공식 답변</strong>
      <c:choose>
        <c:when test="${official.REVISION > 0}">
          · <fmt:formatDate value="${official.UPDATED_AT}" pattern="yyyy-MM-dd HH:mm"/>
          <p style="white-space:pre-wrap;overflow-wrap:anywhere;line-height:1.7"><c:out value="${official.BODY}"/></p>
        </c:when>
        <c:otherwise><p>답변 대기 중입니다.</p></c:otherwise>
      </c:choose>
      <c:if test="${canManage}"><a href="admin?id=${bdto.num}">관리자 답변 작성·수정 ↗</a></c:if>
    </section>
  </c:if>
  <div class="action-row">
    <input type="button" value="글수정" onclick="window.location='modifyForm?num=${bdto.num}&pageNum=${pageNum}'">
    <input type="button" value="글삭제" onclick="window.location='deleteForm?num=${bdto.num}&pageNum=${pageNum}'">
    <input type="button" value="일반 답글쓰기" onclick="window.location='writeForm?num=${bdto.num}&ref=${bdto.ref}&ref_step=${bdto.ref_step}&ref_level=${bdto.ref_level}'">
    <input type="button" class="secondary" value="목록" onclick="window.location='list?pageNum=${pageNum}'">
  </div>

  <div class="comment-section">
    <h3>댓글</h3>

    <c:if test="${commentError == 'empty'}">
      <div class="error-message">댓글 내용을 입력해 주세요.</div>
    </c:if>
    <c:if test="${commentError == 'unavailable'}">
      <div class="error-message">댓글 기능이 아직 준비되지 않았습니다. 관리자에게 댓글 테이블 생성이 필요한 상태입니다.</div>
    </c:if>
    <c:if test="${commentFeatureReady == false}">
      <div class="info-message">댓글 테이블이 아직 생성되지 않아 댓글 영역은 임시로 비활성화되어 있습니다.</div>
    </c:if>

    <c:if test="${commentFeatureReady and empty commentDtos}">
      <div class="empty-message">아직 등록된 댓글이 없습니다.</div>
    </c:if>

    <c:if test="${commentFeatureReady}">
      <c:forEach var="comment" items="${commentDtos}">
        <div class="comment-box">
          <div class="comment-meta">
            <strong><c:out value="${comment.writer}"/></strong>
            <span><fmt:formatDate type="both" pattern="yyyy-MM-dd HH:mm" value="${comment.reg_date}" /></span>
          </div>
          <div class="comment-body"><c:out value="${comment.content}" default="내용 없음" /></div>
        </div>
      </c:forEach>
    </c:if>

    <c:if test="${commentFeatureReady and not empty sessionScope.loginMemberId}">
      <form class="comment-form" action="commentWrite" method="post">
        <input type="hidden" name="num" value="${bdto.num}">
        <input type="hidden" name="pageNum" value="${pageNum}">
        <input type="hidden" name="number" value="${number}">
        <div class="row">
          <strong>${sessionScope.loginMemberName}님으로 댓글 작성</strong>
          <button type="submit">댓글 등록</button>
        </div>
        <textarea name="content" placeholder="댓글을 입력해 주세요."></textarea>
      </form>
    </c:if>

    <c:if test="${commentFeatureReady and empty sessionScope.loginMemberId}">
      <div class="comment-form">
        <div style="margin-bottom:10px;">댓글은 로그인한 회원만 작성할 수 있습니다.</div>
        <a class="login-link" href="loginForm?returnUrl=contentForm%3Fnum%3D${bdto.num}%26pageNum%3D${pageNum}%26number%3D${number}">로그인하고 댓글 쓰기</a>
      </div>
    </c:if>
  </div>
</div>
</body>
</html>
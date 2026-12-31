<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" import="java.util.*" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ include file="../catalog.jspf" %>
<%
// /order buys the whole cart, /order?id=..&qty=.. buys one product and leaves the cart alone.
response.setHeader("Cache-Control", "no-store");
String root = request.getContextPath();
String id = request.getParameter("id");
String qty = request.getParameter("qty");
Map<String,Integer> items = new HashMap<String,Integer>();
if (id != null) {
    boolean known = false;
    for (Car car : cars) if (car.id.equals(id)) known = true;
    if (!known) {
        response.sendError(404);
        return;
    }
    if (qty == null || !qty.matches("[1-9][0-9]?")) {
        response.sendError(400);
        return;
    }
    items.put(id, Integer.valueOf(qty));
}
if (session.getAttribute("loginMemberId") == null) {
    String back = id == null ? "/order" : "/order?id=" + id + "&qty=" + qty;
    response.sendRedirect(root + "/loginForm?returnUrl=" + java.net.URLEncoder.encode(back, "UTF-8"));
    return;
}
if (id == null) {
    Map<String,Integer> cart = (Map<String,Integer>) session.getAttribute("miniCart");
    if (cart == null || cart.isEmpty()) {
        response.sendRedirect(root + "/shop");
        return;
    }
    items = cart;
}
int total = 0;
%>
<!doctype html>
<html lang="ko">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>구매하기 | PIT LANE</title>
<link rel="stylesheet" href="<%=root%>/resources/siteMenu.css">
<link rel="stylesheet" href="<%=root%>/resources/shop.css">
</head>
<body>
<c:set var="menuPage" value="/order"/>
<%@ include file="../siteMenu.jspf" %>
<main>
<a class="back" href="<%=root%>/shop<%=id == null ? "" : "?id=" + id%>">← <%=id == null ? "장바구니로" : "상품으로"%></a>
<h1>구매하기</h1>
<section>
<p>주문자: <c:out value="${sessionScope.loginMemberName}"/></p>
<%
for (Car car : cars) {
    if (!items.containsKey(car.id)) continue;
    int n = items.get(car.id);
    total += n * car.price;
%>
<div class="row">
<a href="<%=root%>/shop?id=<%=car.id%>"><img src="<%=root%>/resources/mini4wd/<%=car.id%>.jpg" alt=""><span><%=car.name%><small>개당 <%=won(car.price)%></small></span></a>
<span><%=n%>개</span>
<b><%=won(n * car.price)%></b>
</div>
<% } %>
<div class="line">총 결제 예정 금액 <strong><%=won(total)%></strong></div>
<p>결제 기능은 준비 중입니다. 아직 주문이 접수되거나 결제되지 않습니다.</p>
</section>
<footer>표시 가격은 체험용입니다.</footer>
</main>
</body>
</html>

<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" import="java.util.*" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ include file="../catalog.jspf" %>
<%!
private static void saveCart(HttpSession session, Map<String,Integer> cart) {
    int count = 0;
    for (int n : cart.values()) count += n;
    session.setAttribute("miniCart",cart);
    session.setAttribute("cartCount",count);
}
%>
<%
response.setHeader("Cache-Control", "no-store");
String id = request.getParameter("id");
Car selected = null;
for (Car car : cars) if (car.id.equals(id)) selected = car;
if (id != null && selected == null) {
    response.sendError(404);
    return;
}
boolean loggedIn = session.getAttribute("loginMemberId") != null;
String root = request.getContextPath();
String shopUrl = root + "/shop";
String loginUrl = root + "/loginForm?returnUrl=" + java.net.URLEncoder.encode(selected == null ? "/shop" : "/shop?id=" + id, "UTF-8");
if (!loggedIn && "POST".equals(request.getMethod())) {
    // Remember the chosen item so it can be added once the guest has logged in or signed up.
    String guestToken = (String) session.getAttribute("cartToken");
    String guestQty = request.getParameter("qty");
    if (selected != null && "add".equals(request.getParameter("action")) && guestQty != null && guestQty.matches("[1-9][0-9]?")
            && guestToken != null && guestToken.equals(request.getParameter("token"))) {
        session.setAttribute("pendingCart", new String[] {id, guestQty});
        loginUrl = root + "/loginForm?returnUrl=" + java.net.URLEncoder.encode("/shop?pending=1", "UTF-8");
    }
    response.sendRedirect(loginUrl);
    return;
}
Map<String,Integer> cart;
String token;
synchronized (session) {
    token = (String) session.getAttribute("cartToken");
    if (token == null) {
        token = UUID.randomUUID().toString();
        session.setAttribute("cartToken", token);
    }
    cart = (Map<String,Integer>) session.getAttribute("miniCart");
    if (cart == null) cart = new HashMap<String,Integer>();
    if (loggedIn && "GET".equals(request.getMethod()) && "1".equals(request.getParameter("pending"))) {
        String[] pending = (String[]) session.getAttribute("pendingCart");
        session.removeAttribute("pendingCart");
        boolean over = false;
        if (pending != null) {
            cart = new HashMap<String,Integer>(cart);
            int n = Integer.parseInt(pending[1]) + (cart.containsKey(pending[0]) ? cart.get(pending[0]) : 0);
            over = n > 99;
            if (!over) {
                cart.put(pending[0],n);
                saveCart(session,cart);
            }
        }
        response.sendRedirect(over ? shopUrl + "?limit=1" : "home".equals(request.getParameter("next")) ? root + "/" : shopUrl);
        return;
    }
    if ("POST".equals(request.getMethod())) {
        if (!token.equals(request.getParameter("token"))) {
            response.sendError(403);
            return;
        }
        String action = request.getParameter("action");
        String qty = request.getParameter("qty");
        if (selected == null || !("add".equals(action) || "update".equals(action) || "remove".equals(action))) {
            response.sendError(400);
            return;
        }
        cart = new HashMap<String,Integer>(cart);
        if ("remove".equals(action)) {
            cart.remove(id);
        } else {
            if (qty == null || !qty.matches("[1-9][0-9]?")) {
                response.sendError(400);
                return;
            }
            int n = Integer.parseInt(qty);
            if ("add".equals(action) && cart.containsKey(id)) n += cart.get(id);
            if (n > 99) {
                response.sendRedirect(shopUrl + "?limit=1");
                return;
            }
            cart.put(id,n);
        }
        saveCart(session,cart);
        response.sendRedirect(shopUrl);
        return;
    }
}
pageContext.setAttribute("menuPage", selected == null ? "/shop" : "/shop?id=" + id);
%>
<!doctype html>
<html lang="ko">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title><%=selected == null ? "장바구니" : selected.name%> | PIT LANE</title>
<link rel="stylesheet" href="<%=root%>/resources/siteMenu.css">
<link rel="stylesheet" href="<%=root%>/resources/shop.css">
</head>
<body>
<%@ include file="../siteMenu.jspf" %>
<main>
<a class="back" href="<%=root%>/#catalog">← 상품목록으로</a>
<% if (selected != null) { %>
<article>
<img src="<%=root%>/resources/mini4wd/<%=id%>.jpg" alt="<%=selected.name%>">
<div>
<small>TAMIYA MINI 4WD PRO　/　NO. <%=id%></small>
<h1><%=selected.name%></h1>
<p><%=selected.model%></p>
<strong><%=won(selected.price)%></strong>
<dl>
<dt>제품 유형</dt><dd>1/32 조립식 미니카</dd>
<dt>섀시</dt><dd>MA · 사륜구동</dd>
<dt>전원</dt><dd>AA 건전지 2개 (별매)</dd>
</dl>
<form method="post" action="<%=shopUrl%>">
<input type="hidden" name="token" value="<%=token%>">
<input type="hidden" name="id" value="<%=id%>">
<div class="line">
<label>수량 <input type="number" name="qty" min="1" max="99" value="1" required></label>
<output><%=won(selected.price)%></output>
</div>
<button name="action" value="add"><%=loggedIn ? "장바구니에 담기" : "로그인하고 장바구니에 담기"%></button>
</form>
<a class="source" href="https://www.tamiya.com/english/products/<%=id%>/index.html">타미야 공식 제품 정보 ↗</a>
</div>
</article>
<script>
const quantity = document.querySelector('[name=qty]');
quantity.oninput = () => {
  document.querySelector('output').textContent = quantity.validity.valid
    ? (<%=selected.price%> * quantity.valueAsNumber).toLocaleString('ko-KR') + '원' : '수량을 확인해 주세요';
};
</script>
<% } else { %>
<h1>장바구니</h1>
<% if (request.getParameter("limit") != null) { %>
<p role="alert">상품별 최대 수량은 99개입니다. 추가하려던 수량은 반영되지 않았습니다.</p>
<% } %>
<section>
<% if (!loggedIn) { %>
<p>장바구니는 로그인한 회원만 이용할 수 있습니다.</p>
<a class="login" href="<%=loginUrl%>">로그인</a>
<% } else if (cart.isEmpty()) { %>
<p>장바구니가 비어 있습니다.</p>
<% } else {
    int total = 0;
    for (Car car : cars) {
        if (!cart.containsKey(car.id)) continue;
        int n = cart.get(car.id);
        total += n * car.price;
%>
<form method="post" action="<%=shopUrl%>" class="row">
<input type="hidden" name="token" value="<%=token%>">
<input type="hidden" name="id" value="<%=car.id%>">
<a href="<%=shopUrl%>?id=<%=car.id%>"><img src="<%=root%>/resources/mini4wd/<%=car.id%>.jpg" alt=""><span><%=car.name%><small>개당 <%=won(car.price)%></small></span></a>
<div>
<input type="number" aria-label="<%=car.name%> 수량" name="qty" min="1" max="99" required value="<%=n%>">
<button name="action" value="update">변경</button>
<button name="action" value="remove" formnovalidate>삭제</button>
</div>
<b><%=won(n * car.price)%></b>
</form>
<% } %>
<div class="line">총 상품 금액 <strong><%=won(total)%></strong></div>
<% } %>
</section>
<% } %>
<footer>표시 가격은 체험용입니다. 장바구니는 현재 세션 동안 유지됩니다.</footer>
</main>
</body>
</html>

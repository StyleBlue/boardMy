<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ include file="../catalog.jspf" %>
<!doctype html>
<html lang="ko">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>미니카 상품목록 | PIT LANE</title>
<link rel="stylesheet" href="<c:url value='/resources/siteMenu.css' />">
<style>
*{box-sizing:border-box}
body{margin:0;background:#f5f6f8;color:#151821;font:16px Arial,"Malgun Gothic",sans-serif}
main{width:min(1160px,92%);margin:auto}
.bar,.controls,footer{display:flex;align-items:center;gap:20px}
a{color:inherit;text-decoration:none}
h2 span{color:#d82919}
.hero{position:relative;isolation:isolate;overflow:hidden;margin:28px 0 40px;border-radius:20px;background:linear-gradient(113deg,#161922 46%,#ef3823 46%,#ef3823 47%,#fff 47%);color:white;padding:44px 5%}
.hero:before{content:"";position:absolute;right:0;top:0;width:21%;height:100%;background:repeating-conic-gradient(#0001 0 25%,transparent 0 50%) 0 0/54px 54px;transform:skew(-22deg);z-index:-2}
.hero img{position:absolute;right:2%;top:5%;width:45%;height:90%;object-fit:contain;mix-blend-mode:multiply;z-index:-1}
small{font:bold 12px Arial;letter-spacing:1.5px;color:#ffcb39}
h1{font:italic 1000 clamp(44px,6vw,80px)/1 Arial;margin:16px 0 8px;letter-spacing:-2px;max-width:45%}
p{margin:0;color:#d0d3da;font-size:14px}
.controls{margin-top:32px;gap:12px;font:bold 13px Arial}
button{cursor:pointer;background:transparent;color:white;border:1px solid #71747d;border-radius:50%;width:38px;height:38px;font-size:20px}
button:hover{background:#343944}
.bar,footer{justify-content:space-between}
h2{font-size:25px;letter-spacing:-1px;margin:0}
input{border:1px solid #ced1da;border-radius:9px;padding:13px 16px;width:250px;font:inherit;font-size:14px}
section{display:grid;grid-template-columns:repeat(3,1fr);gap:20px;margin:20px 0 40px}
.card{background:white;padding:22px;border:1px solid #e3e5ea;border-radius:16px;transition:.2s}
.card:hover,.card:focus-visible{transform:translateY(-4px);box-shadow:0 10px 22px #15182112}
.card small{color:#747985;letter-spacing:1px}
.card img{display:block;width:100%;height:clamp(150px,16vw,205px);object-fit:contain;margin:8px 0 18px}
h3{border-top:1px solid #eee;margin:0 0 8px;padding-top:18px;font-size:20px}
h3:after{content:"↗";float:right;color:#d82919}
.card p,footer,#empty{color:#626876;font-size:13px}
footer{border-top:1px solid #ddd;padding:24px 0 40px}
@media(max-width:850px){section{grid-template-columns:repeat(2,1fr)}}
@media(max-width:630px){
.hero{padding:24px 6% 205px;background:linear-gradient(170deg,#161922 48%,#ef3823 48% 49%,#fff 49%);margin:16px 0 26px}
.hero img{top:auto;bottom:2%;height:40%;width:96%}
h1{max-width:100%}.controls{margin-top:14px}.bar,footer{align-items:stretch;flex-direction:column;gap:12px}
input{width:100%}section{gap:10px}.card{padding:12px}.card img{height:26vw;margin:4px 0 8px}h3{font-size:15px;padding-top:12px}.card p,.card small{font-size:11px}
}
</style>
</head>
<body>
<c:set var="menuPage" value="/" />
<%@ include file="../siteMenu.jspf" %>
<main>
<div class="hero">
<a id="feature" href="${pageContext.request.contextPath}/shop?id=18646">
<small>TAMIYA &nbsp; / &nbsp; MINI 4WD PRO</small>
<h1 aria-live="polite">DCR-01</h1>
<p>1/32 스케일 · MA 섀시 · AA 건전지 2개</p>
<img src="${pageContext.request.contextPath}/resources/mini4wd/18646.jpg" alt="DCR-01">
</a>
<div class="controls"><button aria-label="이전 상품">←</button><span>01 / <%=String.format("%02d", cars.length)%></span><button aria-label="다음 상품">→</button></div>
</div>
<div class="bar" id="catalog"><h2>미니카 상품목록 <span><%=cars.length%></span></h2>
<input type="search" aria-label="상품 검색" placeholder="모델명 또는 품번 검색"></div>
<section aria-label="상품목록">
<% for (Car car : cars) { %>
<a class="card" href="${pageContext.request.contextPath}/shop?id=<%=car.id%>" data-model="<%=car.model%>">
<small>NO. <%=car.id%></small>
<img src="${pageContext.request.contextPath}/resources/mini4wd/<%=car.id%>.jpg" alt="<%=car.model%>">
<h3><%=car.name%></h3><p>MA 섀시 · AA 건전지 2개</p>
<strong style="display:block;margin-top:12px"><%=won(car.price)%></strong>
</a>
<% } %>
</section>
<p id="empty" hidden>검색 결과가 없습니다. 다른 모델명이나 품번을 입력해 주세요.</p>
<footer><span>제품 사진 및 사양 © TAMIYA, INC.</span><span>조립식 키트 · 건전지 별도 구매</span></footer>
</main>
<script>
const cards = [...document.querySelectorAll('.card')];
const feature = document.querySelector('#feature');
let current = 0;
document.querySelectorAll('.controls button').forEach((button,i) => {
  button.onclick = () => {
    current = (current + (i ? 1 : -1) + cards.length) % cards.length;
    const card = cards[current];
    feature.href = card.href;
    feature.querySelector('h1').textContent = card.dataset.model;
    feature.querySelector('h1').style.fontSize = card.dataset.model.length > 10 ? 'clamp(24px,3.2vw,42px)' : '';
    feature.querySelector('img').src = card.querySelector('img').src;
    feature.querySelector('img').alt = card.dataset.model;
    document.querySelector('.controls span').textContent = [current + 1, cards.length].map(n => String(n).padStart(2,"0")).join(" / ");
  };
});
const normalize = value => value.toLowerCase().replace(/[\s-]/g,'');
document.querySelector('input').oninput = event => {
  let count = 0;
  cards.forEach(card => {
    card.hidden = !normalize(card.textContent + card.dataset.model).includes(normalize(event.target.value));
    if (!card.hidden) count++;
  });
  document.querySelector('h2 span').textContent = count;
  document.querySelector('#empty').hidden = count !== 0;
};
</script>
</body>
</html>

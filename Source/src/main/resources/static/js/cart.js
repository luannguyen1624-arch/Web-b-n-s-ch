function getCart(){ try { return JSON.parse(localStorage.getItem('cart')||'[]'); } catch(e){ return []; } }
function saveCart(items){ localStorage.setItem('cart', JSON.stringify(items)); }
function showToast(text){
  let el = document.querySelector('.toast');
  if(!el){ el = document.createElement('div'); el.className = 'toast'; el.setAttribute('role','status'); document.body.appendChild(el); }
  el.textContent = text;
  el.classList.add('is-visible');
  clearTimeout(el._timer);
  el._timer = setTimeout(()=>el.classList.remove('is-visible'), 2400);
}
function addToCart(productId, name, price, image){
  const items = getCart();
  const found = items.find(i=>i.productId===productId);
  if(found) found.quantity += 1; else items.push({productId,name,price,image,quantity:1});
  saveCart(items); renderCartCount(); showToast('Đã thêm ' + name + ' vào giỏ hàng.');
}
function renderCartCount(){
  const c = getCart().reduce((s,i)=>s+i.quantity,0);
  document.querySelectorAll('#cartCount').forEach(e=>e.textContent=c);
}
document.addEventListener('DOMContentLoaded', renderCartCount);

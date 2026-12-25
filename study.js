// The cards to study while the desk is off. Their content is in cards.js: still pictures, one rule per card.
const STUDY=(()=>{let n=0;const show=k=>{n=(k+CARDS.length)%CARDS.length;const s=document.createElement('section');s.className='card';s.innerHTML=CARDS[n].html;document.getElementById('cards').replaceChildren(s);
  document.querySelectorAll('.sheet').forEach((b,i)=>b.setAttribute('aria-pressed',i===n))};return{show,move:v=>show(n+v),names:CARDS.map(s=>s.name)}})();

// The notepad: write whenever you like; the assistant takes a snapshot when it finishes a job.
// A page cannot write to disk: it "downloads" the sheet into the folder open.sh gives this Firefox, and notepad.py picks it up. With window.SAVE (the demo) nothing is downloaded.
const NOTE=(()=>{
  const el=(t,id,x)=>{const e=document.createElement(t);if(id)e.id=id;if(x)e.textContent=x;return e};
  const side=el('aside','note'),sheet=el('textarea','sheet'),title=el('h2'),taken=el('details','taken'),summary=el('summary'),list=el('div');
  sheet.placeholder=T.placeholder;sheet.setAttribute('aria-label',T.notepad);sheet.spellcheck=false;
  title.append(el('i'),el('span','',T.notepad));taken.append(summary,list);taken.hidden=true;side.append(title,sheet,taken);document.querySelector('main').after(side);document.body.classList.add('note');
  let seen=0,ready=false,timer=0,sent=0,shown=0;
  // One small light instead of words. Ring: saving. On: something has not been read yet. Off: all read.
  const SAYS={save:T.saving,unread:T.unread,clear:T.allRead};
  const setLight=x=>{document.body.dataset.note=x;title.title=SAYS[x]};setLight('clear');
  function save(){clearTimeout(timer);timer=0;if(!ready)return;sent=Math.max(Date.now(),sent+1);
    const data={at:sent,text:sheet.value,seen};if(window.SAVE)return SAVE(data);
    const u=URL.createObjectURL(new Blob([JSON.stringify(data)],{type:'application/octet-stream'}));
    const a=el('a');a.href=u;a.download='notepad.json';a.click();setTimeout(()=>URL.revokeObjectURL(u),20000)}
  sheet.addEventListener('input',()=>{setLight('save');clearTimeout(timer);timer=setTimeout(save,1200)});
  sheet.addEventListener('blur',()=>{if(timer)save()});
  // Removes the lines already taken, only if still identical, without moving the caret.
  function strip(text,caret,lines){const v=text.split('\n');
    for(const r of lines){const i=v.findIndex(x=>x.trim()===r);if(i<0)continue;
      const start=v.slice(0,i).join('\n').length+(i?1:0),len=v[i].length+1;v.splice(i,1);
      if(caret>start)caret=Math.max(start,caret-len)}
    const t=v.join('\n');return[t.trim()?t:'',Math.min(caret,t.length)]}
  function receive(d){if(!d)return;
    if(!ready){sheet.value=[d.text,sheet.value].filter(Boolean).join('\n');seen=d.seen;sent=d.at;ready=true}
    const mine=d.taken.filter(p=>p.n>seen);
    if(mine.length){let t=sheet.value,c=sheet.selectionStart;mine.forEach(p=>[t,c]=strip(t,c,p.lines));sheet.value=t;sheet.setSelectionRange(c,c);seen=mine.at(-1).n;save()}
    else if(!timer)setLight(d.at<sent?'save':sheet.value.trim()?'unread':'clear');
    const f=d.taken.at(-1),sig=f?f.n:0;taken.hidden=!f;if(!f||sig===shown)return;shown=sig;     // redraw only when it changes
    const clock=p=>new Date(p.at*1000).toLocaleTimeString(T.lang,{hour:'2-digit',minute:'2-digit'});summary.textContent=T.readAt+' '+clock(f);
    list.replaceChildren(...d.taken.slice(-5).reverse().flatMap(p=>[el('b','',clock(p)),...p.lines.map(r=>el('p','',r))]))}
  const show=()=>{document.body.classList.add('note');dispatchEvent(new Event('resize'));sheet.focus()};
  const toggle=()=>{if(!document.body.classList.contains('note'))return show();sheet.blur();document.body.classList.remove('note');dispatchEvent(new Event('resize'))};
  return{receive,show,toggle,sheet,strip}})();

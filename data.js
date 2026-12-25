// MADE-UP data, to try the desk. In real use a program rewrites this file every few seconds (see README).
// The page reads it again every 3 seconds; the lines below also pretend to be whoever reads the notepad, after about ten seconds.
window.DEMO??={start:Math.floor(Date.now()/1000),sheet:{at:1,text:'',seen:0},taken:[]};
window.SAVE??=d=>{DEMO.sheet=d};
(()=>{const s=DEMO.sheet,lines=s.text.split('\n').map(r=>r.trim()).filter(Boolean),done=DEMO.taken.at(-1)?.n??0;
  if(lines.length&&s.seen>=done&&Date.now()-s.at>9000)DEMO.taken.push({n:done+1,at:Date.now()/1000,lines})})();
DATA({at:Date.now()/1000,who:{
  gesicht:[{title:'Quote for the bakery',text:'Shall I send it as it is?',state:'asks',since:DEMO.start-7800},{title:'Invoice',text:'',state:'later'}],
  ercole:[{title:'Holiday photos',text:'',state:'ready'}],
  brando:[{title:'Booking app',text:'',state:'working'},{title:'New icon',text:'',state:'ready'}],
  epsilon:[{title:'Reading voice',text:'Slower, or like this?',state:'asks',since:DEMO.start-720}],
  blanc:[{title:'Evening radio',text:'',state:'working'}],
  north:[{title:'Nightly backup',text:'',state:'working'},{title:'Hallway light bulb',text:'',state:'later'}]},
  note:{...DEMO.sheet,taken:DEMO.taken}});

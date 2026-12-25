// Sample cards. Put your own here: still boxes, one rule in one line.
const CARDS=[{name:'Connections',html:`
<h1>From any device to the computer at home</h1>
<p class="rule"><b style="color:#a9dbf0">Termux</b> is the door. <b style="color:#b9dcae">The VPN</b> is the tunnel. <b style="color:#f0957b">mosh</b> is the thread. <b style="color:#f0c9a6">tmux</b> is the room.</p>
<div class="box plain" style="left:64px;top:190px;width:420px;height:420px"><b>Device</b><p>A phone or a tablet, away from home</p></div>
<div class="box green" style="left:482px;top:190px;width:524px;height:420px;border-radius:0"><b>The VPN</b><p>The private network between the devices. Without it, the thread cannot pass.</p></div>
<div class="box plain" style="left:1004px;top:190px;width:852px;height:420px"><b>Computer</b><p>Switched on, at home</p></div>
<div class="box blue" style="left:92px;top:300px;width:364px;height:282px"><b>Termux</b><p>The app that opens a terminal, a place to type commands.</p></div>
<div class="box sand" style="left:1044px;top:282px;width:784px;height:300px"><b>tmux</b><p>The room called “home”. It stays open even when nobody is looking.</p></div>
<div class="box ember" style="left:1092px;top:386px;width:708px;height:168px"><b>The program</b><p>What has to be still open on the way back.</p></div>
<svg><path d="M478 430H1070" stroke="#cf5a3a" stroke-width="7"/><path d="M1066 415l24 15-24 15zM482 415l-24 15 24 15z" fill="#cf5a3a"/><g fill="#f0957b" font-size="22"><text x="508" y="412">← answers</text><text x="978" y="412" text-anchor="end">commands →</text></g></svg>
<div class="label" style="left:508px;top:452px;width:460px"><b style="color:#f0957b">mosh</b>The thread from here to there. If the line drops it waits, then picks up again.</div>
<div class="command">
<div class="blue" style="left:64px;width:380px"><code style="font-family:inherit">In Termux</code><p>One line to type</p></div>
<div class="ember" style="left:508px;width:420px"><code>mosh</code><p>Runs the thread</p></div>
<div class="plain" style="left:1004px;width:270px"><code>user@computer</code><p>Who connects, and where</p></div>
<div class="plain" style="left:1306px;width:150px"><code>--</code><p>From here on, it is for the computer</p></div>
<div class="sand" style="left:1488px;width:368px"><code>tmux attach -t home</code><p>Enters the open room called home</p></div>
</div>
<div class="cases">
<div style="left:64px;width:380px"><b>Termux closed</b>The room stays on and the program keeps going.</div>
<div style="left:508px;width:420px"><b>The line drops</b>The thread waits. As soon as it is back, the room is there again.</div>
<div style="left:1004px;width:270px"><b>Computer restarted</b>The room closes and has to be opened again.</div>
<div style="left:1306px;width:250px"><b>Leave, keep it on</b><kbd>Ctrl</kbd> <kbd>b</kbd> then <kbd>d</kbd></div>
<div style="left:1588px;width:268px"><b>Read further up</b><kbd>Ctrl</kbd> <kbd>b</kbd> then <kbd>[</kbd><br>To go back: <kbd>q</kbd></div>
</div>`},
{name:'How to use it',html:`
<h1>How to use the desk</h1><p class="rule">The <b>lamp</b> lights only what matters. The rest stays dim.</p>
<div class="columns">${[
['Keys','#cf5a3a','#3a1c13','#f0957b',[['1, 2, 3…','Opens an assistant.'],['← →','Moves along the open windows.'],['Esc','Goes to the hub, and back.']]],
['Notepad','#e1b38c','#33251a','#f0c9a6',[['N','Goes to the sheet, which saves itself.'],['Light on','Something has not been read yet.'],['Drawer','At the bottom: what has been read.']]],
['Lights','#a6ca9b','#1b2a1d','#b9dcae',[['Key lit','An assistant is waiting for an answer.'],['Key dark','Nothing is needed.'],['Red cable','Runs to the window in use.']]]
].map(([t,b,f,c,l])=>`<div class="col" style="--b:${b};--f:${f};--t:${c}"><b>${t}</b>${l.map(([n,p])=>`<div class="cell"><b style="color:#f3eadf">${n}</b><p>${p}</p></div>`).join('')}</div>`).join('')}</div>`}];

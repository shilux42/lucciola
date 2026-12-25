// Every word on screen, one block per language. Choose with CONFIG.lang (config.js); missing words fall back to English.
// To add a language, copy the "en" block, change its code and translate it. CONFIG.text replaces single words.
const WORDS={
en:{lang:'en-GB',lamp:'Turn on the desk',lightUp:'Turn on',turnOff:'Turn off',quit:'Quit',close:'Close',
  notes:'Notes',notepad:'Notepad',placeholder:'Write whenever you like, one thing per line.',saving:'Saving',unread:'Saved, not read yet',allRead:'Nothing to read',readAt:'Read at',
  noData:'Waiting for data.',stale:'No fresh data',nothing:'Nothing needs you.',count:n=>!n?'Nothing needs you.':n===1?'One thing needs you.':n+' things need you.',
  working:'Working on',ready:'Ready to start',later:'Waiting for something else',readOnly:'Read only for now',readOnlyLabel:'read only',
  waiting:(t,least)=>'Waiting for '+(least?'more than ':'')+t,time:(d,h,m)=>d?d+(d>1?' days':' day'):h?h+' h'+(m?' '+m+' min':''):m?m+' min':'less than a minute',
  help:n=>'← → move · 1…'+n+' open · N notes · Esc hub and back'},
it:{lang:'it',lamp:'Accendi la scrivania',lightUp:'Accendi',turnOff:'Spegni',quit:'Esci',close:'Chiudi',
  notes:'Note',notepad:'Blocco note',placeholder:'Scrivi quando vuoi, una cosa per riga.',saving:'Sto salvando',unread:'Salvato, non ancora letto',allRead:'Niente da leggere',readAt:'Letto alle',
  noData:'Aspetto i dati.',stale:'Dati fermi: non sono aggiornati',nothing:'Niente ti aspetta.',count:n=>!n?'Niente ti aspetta.':n===1?'Una cosa aspetta te.':n+' cose aspettano te.',
  working:'Ci sta lavorando',ready:'Si può cominciare',later:'In attesa di altro',readOnly:'Per ora qui si legge soltanto',readOnlyLabel:'sola lettura',
  waiting:(t,least)=>'Aspetta da '+(least?'più di ':'')+t,time:(d,h,m)=>d?d+(d>1?' giorni':' giorno'):h?h+' h'+(m?' '+m+' min':''):m?m+' min':'meno di un minuto',
  help:n=>'← → scorri · 1…'+n+' apri · N note · Esc centro e ritorno'},
};
const T={...WORDS.en,...WORDS[CONFIG.lang],...CONFIG.text};

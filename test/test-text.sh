#!/bin/bash
# Every language has the same words as English; an unknown one falls back to English. Needs node.
cd "$(dirname "$0")/.." && node -e '
const src=require("fs").readFileSync("text.js","utf8"),load=c=>new Function("CONFIG",src+";return{WORDS,T}")(c),{WORDS}=load({});
const same=(a,b)=>JSON.stringify(a)===JSON.stringify(b),kinds=o=>Object.keys(o).sort().map(k=>k+":"+typeof o[k]);let n=0;
const ok=(what,v)=>{if(!v){console.log("FAILED  "+what);process.exit(1)}n++;console.log("ok      "+what)};
for(const l in WORDS)ok(l+" is complete",same(kinds(WORDS[l]),kinds(WORDS.en)));
ok("chosen language",load({lang:"it"}).T.quit==="Esci");ok("unknown language is English",load({lang:"xx"}).T.quit==="Quit");
ok("single words can be replaced",load({lang:"it",text:{quit:"Via"}}).T.quit==="Via");console.log(n+" passed")'

const fs = require("fs");
const assert = require("assert");
const html = fs.readFileSync(__dirname + "/../assets/index.html", "utf8");
const script = html.match(/<script>([\s\S]*)<\/script>/)[1];
function makeEl(id){
  const el = {id:id||"",value:"",textContent:"",className:"",style:{},children:[],listeners:{},
    appendChild(c){this.children.push(c);return c;},
    removeChild(c){this.children=this.children.filter(x=>x!==c);},
    addEventListener(ev,fn){this.listeners[ev]=fn;},
    scrollIntoView(){}, select(){}};
  let inner="";
  Object.defineProperty(el,"innerHTML",{get(){return inner;},set(v){inner=v;}});
  return el;
}
const els={};
const store={};
global.document={getElementById:id=>els[id]||(els[id]=makeEl(id)),
  createElement:()=>makeEl(""),body:makeEl("body"),execCommand:()=>true};
global.localStorage={getItem:k=>store[k]||null,setItem:(k,v)=>{store[k]=v;}};
global.window={scrollTo(){}};
global.confirm=()=>true;
els.tutorial=makeEl("tutorial"); els.tutorial.className="hidden";
new Function(script + `
;global.__api={get state(){return state;},loadSample,clearSample,markBillPaid,closeTutorial,
  showTab,renderAll,exportCsv,txnsToCsv,netWorthByCurrency,handleBackPress};`)();
const api=global.__api;
let n=0; const ok=(c,m)=>{assert(c,m);n++;};
ok(els.tutorial.className==="", "tutorial opens on first empty launch");
ok(els.tutorialSheet.innerHTML.includes("Welcome to Cashbook"), "tutorial welcome");
api.closeTutorial();
ok(els.tabHome.innerHTML.includes("Start with your first account"), "empty home prompt");
api.loadSample();
ok(api.state.accounts.length===3, "sample accounts");
ok(els.tabHome.innerHTML.includes("Net worth"), "home net worth after sample");
ok(els.tabHome.innerHTML.includes("Cash flow this month"), "home cash flow");
ok(els.tabPlan.innerHTML.includes("Monthly budgets"), "plan budgets");
ok(els.tabPlan.innerHTML.includes("Sample emergency fund"), "plan goal");
ok(els.tabReports.innerHTML.includes("Net worth history"), "reports history");
ok(api.netWorthByCurrency(api.state).BHD.net===3235, "sample net worth maths");
const bill=api.state.bills[0], before=api.state.txns.length;
api.markBillPaid(bill.id);
ok(api.state.txns.length===before+1, "mark paid creates transaction");
api.exportCsv();
ok(api.txnsToCsv(api.state).includes("Sample salary"), "csv export content");
ok(store.christeen_finance_state && JSON.parse(store.christeen_finance_state).accounts.length===3, "state persisted");
api.clearSample();
ok(api.state.accounts.length===0 && api.state.txns.length===0, "sample cleared cleanly");
ok(api.handleBackPress()===false, "back on home closes app");
api.showTab("plan");
ok(api.handleBackPress()===true, "back from plan goes home");
ok(html.includes("color-scheme:light") && html.includes("--bg:#ffffff") && html.includes("--surface:#ffffff") && html.includes("--blue:#1a73e8") && html.includes("--blue2:#4285f4"), "white mild blue theme");
ok(html.includes("linear-gradient(135deg,#e8f0fe 0%,#f8fbff 58%,#ffffff 100%)"), "light blue white hero");
ok(html.includes("nav button.on{background:linear-gradient(135deg,#1a73e8,#4285f4);color:#ffffff"), "mild blue active nav white text");
ok(html.includes('class="qinc"') && html.includes(".quick .qinc{background:var(--incomesoft);color:var(--income)"), "soft green income action");
ok(!html.includes("color-scheme:dark") && !html.includes("#05070d") && !html.includes("#101827") && !html.includes("#02040a"), "black dark theme removed");
ok(!html.includes("--green") && !html.includes("--gold") && !html.includes("--mint"), "green gold theme removed");
ok(html.includes('class="fab"') && html.includes("fabdisc"), "raised add button");
ok((html.match(/<svg/g)||[]).length>=6, "svg icons in nav and header");
api.loadSample();
ok(els.tabHome.innerHTML.includes("card hero"), "hero net worth card");
ok(els.tabHome.innerHTML.includes("quick"), "quick actions");
ok(els.tabAccounts.innerHTML.includes('class="ico '), "account icon circles");
ok(els.tabPlan.innerHTML.includes('class="ring"'), "budget and goal rings");
api.showTab("add");
ok(els.navAdd.className.includes("fab") && els.navAdd.className.includes("on"), "fab class kept when active");
api.clearSample();
console.log(n + " DOM checks passed");

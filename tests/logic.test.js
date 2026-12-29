const fs = require("fs");
const assert = require("assert");
const html = fs.readFileSync(__dirname + "/../assets/index.html", "utf8");
const logic = html.match(/\/\*LOGIC START\*\/([\s\S]*?)\/\*LOGIC END\*\//)[1];
const DEBT_TYPES = {Card:1, Loan:1, "Other debt":1};
eval(logic);
let n = 0;
function eq(a,b,msg){ assert.deepStrictEqual(a,b,msg); n++; }

const state = {
  accounts:[
    {id:"cash",name:"Cash",type:"Cash",currency:"BHD",opening:100},
    {id:"bank",name:"Bank",type:"Bank",currency:"BHD",opening:1000},
    {id:"card",name:"Card",type:"Card",currency:"BHD",opening:-200},
    {id:"eur",name:"Euro bank",type:"Bank",currency:"EUR",opening:500}
  ],
  txns:[
    {id:"1",type:"income",amount:900,currency:"BHD",accountId:"bank",category:"Salary",date:"2026-12-01"},
    {id:"2",type:"expense",amount:60,currency:"BHD",accountId:"cash",category:"Food",date:"2026-12-05"},
    {id:"3",type:"expense",amount:40,currency:"BHD",accountId:"card",category:"Food",date:"2026-12-06"},
    {id:"4",type:"transfer",amount:100,amountIn:240,currency:"BHD",fromId:"bank",toId:"eur",category:"Transfer",date:"2026-12-07"},
    {id:"5",type:"transfer",amount:100,amountIn:100,currency:"BHD",fromId:"bank",toId:"card",category:"Transfer",date:"2026-12-08"}
  ],
  budgets:[{id:"b1",category:"Food",amount:80,currency:"BHD"}],
  goals:[], bills:[]
};
eq(accountBalance(state,state.accounts[0]),40,"cash balance");
eq(accountBalance(state,state.accounts[1]),1700,"bank balance");
eq(accountBalance(state,state.accounts[2]),-140,"card debt reduced by payment, raised by spend");
eq(accountBalance(state,state.accounts[3]),740,"cross currency transfer in");
eq(netWorthByCurrency(state).BHD,{net:1600,assets:1740,debts:140},"net worth BHD separate");
eq(netWorthByCurrency(state).EUR.net,740,"net worth EUR separate, never mixed");
eq(monthTotals(state,"2026-12").BHD,{income:900,expense:100,savings:800},"cash flow excludes transfers");
eq(categoryTotals(state,"2026-12","expense")[0],{currency:"BHD",category:"Food",total:100},"category totals");
eq(budgetSpent(state,state.budgets[0],"2026-12"),100,"budget spent over limit detectable");
eq(advanceDate("2026-12-15","monthly"),"2027-01-15","monthly advance");
eq(advanceDate("2026-12-29","weekly"),"2027-01-05","weekly advance");
eq(advanceDate("2026-02-28","yearly"),"2027-02-28","yearly advance");
eq(validState(state),true,"valid state");
eq(validState({accounts:[]}),false,"invalid state rejected");
const csv = txnsToCsv(state);
assert(csv.startsWith("Date,Type,Category")); n++;
assert(csv.includes("2026-12-01,income,Salary")); n++;
assert(html.includes("Home") && html.includes("Accounts") && html.includes("Plan") && html.includes("Reports")); n++;
assert(!/Sure/.test(html.replace(/ensure/g,"")),"no Sure branding"); n++;
const visible = html.replace(/<style>[\s\S]*?<\/style>/,"").replace(/var CURRENCIES[\s\S]*?;\n/,"");
assert(!/[A-Za-z]-[A-Za-z]/.test(visible.replace(/christeen-finance|daily-expenses/g,"").replace(/<[^>]*>/g," ").replace(/function[\s\S]*$/,"")),"no hyphens in visible static text"); n++;
console.log(n + " checks passed");

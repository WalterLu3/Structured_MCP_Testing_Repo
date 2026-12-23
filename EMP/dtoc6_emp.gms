*! title: Discrete-time control with two nonlinear states and a state bound, KKT by EMP
*! source: MCPLIB, public/dtoc6_mcp
*! reference: Dirkse and Ferris, Optimization Methods and Software 5 (1995) 319-345
*! math-type: MCP
*! tags: fixed-vars, scalable
* Testing repository version of mcplib2/public/dtoc6_mcp.gms from MCPLIB (Dirkse and Ferris 1995; Michael Ferris's master copy, December 2026).
* Source: not recorded in the MCPLIB file.
* The NLP of dtoc6_mcp.gms (mcplib2/public), with its KKT conditions formed by EMP.
* The EMP information is written in ReSHOP syntax (embeddedCode reshop) in place of the MCPLIB
* file's EMP info file; option emp = reshop is needed for that syntax. The single agent is
* placed in Nash(), so ReSHOP forms its KKT conditions and solves them as an MCP, as JAMS does
* for the MCPLIB file's 'equilibrium' with one 'min' agent.
* The MCPLIB file's NLP solve and its written-out MCP (dtoc6_mcp) are commented out.
* The size option N1 is renamed --dimension.
* Option --dimension (default 10001): number of grid points
$if not set dimension $set dimension 10001
$setglobal states 2
$setglobal controls 1

set i /1 * %dimension%/;

set S /1 * %states% /;
set C /1 * %controls% /;

variables x(i, S);
variables u(i, C);
variables obj;

equations cost;
equations trans1(i);
equations trans2(i);

scalar h;
h = (5 / (%dimension% - 1));

cost.. obj =e= sum(i$(ord(i) < card(i)), sqr(u(i,'1')) + sqr(x(i+1,'1')) + sqr(x(i+1,'2')));

trans1(i)$(ord(i) < card(i))..
     x(i+1, '1') =e= x(i,'1') + h*((1 - sqr(x(i,'2')))*x(i,'1') - x(i,'2') + u(i,'1'));

trans2(i)$(ord(i) < card(i))..
     x(i+1, '2') =e= x(i,'2') + h*x(i,'1');

x.up(i, '1')$(ord(i)*h >= 2.5) = -0.3;
x.fx('1','1') = 0;
x.fx('1','2') = 1;

u.fx('%dimension%',C) = 0;

model foo /all/;

embeddedCode reshop:
opt: min obj x u cost trans1 trans2
equ: Nash(opt)
endEmbeddedCode
* ReSHOP syntax needs the ReSHOP EMP solver (JAMS, the default, cannot read it):
option emp = reshop;
solve foo using emp;

* [testing repository: commented out, another formulation solved for comparison]
* $ontext
* option nlp=pathnlp;
* solve foo using nlp minimizing obj;
* $offtext


* [testing repository: commented out, another formulation solved for comparison]
* alias(i,a_i);
* alias(C,a_C);
* alias(S,a_S);


* equations
*     d_x(a_i,a_S),
*     d_u(a_i,a_C);

* variables
*     m_trans1(i),
*     m_trans2(i);


* d_x(a_i,a_S) .. sum((i)$(ord(i) < card(i)),2*x(i+1,"1")*(1$
*  ((sameas(a_i,i+1) and sameas(a_s,"1"))))+2*x(i+1,"2")*(1$((sameas
*  (a_i,i+1) and sameas(a_s,"2")))))-

*  sum((i)$((ord(i) < card(i))),m_trans1(i)*(1$((sameas(a_i,i
*  +1) and sameas(a_s,"1")))-(1$((sameas(a_i,i) and sameas(a_s,"1"
*  )))+h*((-2*x(i,"2")*(1$((sameas(a_i,i) and sameas(a_s,"2")))
*  ))*x(i,"1")+(1-sqr(x(i,"2")))*(1$((sameas(a_i,i) and sameas(a_s
*  ,"1"))))-(1$((sameas(a_i,i) and sameas(a_s,"2"))))))))-

*  sum((i)$((ord(i) < card(i))),m_trans2(i)*(1$((sameas(a_i,i
*  +1) and sameas(a_s,"2")))-(1$((sameas(a_i,i) and sameas(a_s,"2"
*  )))+h*(1$((sameas(a_i,i) and sameas(a_s,"1"))))))) =e= 0;

* d_u(a_i,a_C) .. sum((i)$(ord(i) < card(i)),2*u(i,"1")*(1$((sameas
*  (a_i,i) and sameas(a_c,"1")))))-

*  sum((i)$((ord(i) < card(i))),m_trans1(i)*(-h*(1$((sameas(a_i
*  ,i) and sameas(a_c,"1")))))) 

*  =e= 0;


* model m_foo /
*     d_x.x,
*     d_u.u,
*     trans1.m_trans1,
*     trans2.m_trans2
* /;


* solve m_foo using mcp;


 

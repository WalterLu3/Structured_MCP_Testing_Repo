*! title: Discrete-time control with two linear states and a control cost, KKT by EMP
*! source: MCPLIB, public/dtoc1_mcp
*! reference: Dirkse and Ferris, Optimization Methods and Software 5 (1995) 319-345
*! math-type: AVI
*! tags: fixed-vars, scalable
* Testing repository version of mcplib2/public/dtoc1_mcp.gms from MCPLIB (Dirkse and Ferris 1995; Michael Ferris's master copy, December 2026).
* Source: not recorded in the MCPLIB file.
* The NLP of dtoc1_mcp.gms (mcplib2/public), with its KKT conditions formed by EMP.
* The EMP information is written in ReSHOP syntax (embeddedCode reshop) in place of the MCPLIB
* file's EMP info file; option emp = reshop is needed for that syntax. The single agent is
* placed in Nash(), so ReSHOP forms its KKT conditions and solves them as an MCP, as JAMS does
* for the MCPLIB file's 'equilibrium' with one 'min' agent.
* The MCPLIB file's NLP solve and its written-out MCP (dtoc1_mcp) are commented out.
* The size option N is renamed --dimension.
* Option --dimension (default 1000): number of time steps
$if not set dimension $set dimension 1000
set i / 0 * %dimension% /;

variables x1(i);
variables x2(i);
variables u(i);
variables obj;

equations cost;
equations trans1(i);
equations trans2(i);

scalar h;
h = 1 / %dimension%;

cost.. obj =e= sum(i$(ord(i) > 1), 6*sqr(u(i-1)) + 2*sqr(x1(i)) + sqr(x2(i)));

trans1(i)$(ord(i) > 1)..
     x1(i) =e= x1(i-1) + h*x2(i-1);

trans2(i)$(ord(i) > 1)..
     x2(i) =e= x2(i-1) + h*(-x1(i-1) + u(i-1));

x1.fx('0') = 15;
x2.fx('0') = 5;

u.lo(i) = -1;
u.up(i) =  1;

u.fx('%dimension%') = 0;

model foo /all/;

embeddedCode reshop:
opt: min obj x1 x2 u cost trans1 trans2
equ: Nash(opt)
endEmbeddedCode
* ReSHOP syntax needs the ReSHOP EMP solver (JAMS, the default, cannot read it):
option emp = reshop;
solve foo using emp;

* [testing repository: commented out, another formulation solved for comparison]
* option nlp = pathnlp;
* solve foo using nlp minimizing obj;

* [testing repository: commented out, another formulation solved for comparison]
* alias(i,a_i);

* Following is written out MCP version

* equations
*     d_x1(a_i),
*     d_x2(a_i),
*     d_u(a_i);

* variables
*     m_trans1(i),
*     m_trans2(i);


* d_x1(a_i) .. sum((i)$(ord(i) > 1),2*2*x1(i)*(1$((sameas(a_i
*  ,i)))))-

*  sum((i)$((ord(i) > 1)),m_trans1(i)*(1$((sameas(a_i,i)))-(1
*  $((sameas(a_i,i-1))))))-

*  sum((i)$((ord(i) > 1)),m_trans2(i)*(-h*(-1)*(1$((sameas(a_i
*  ,i-1)))))) =e= 0;

* d_x2(a_i) .. sum((i)$(ord(i) > 1),2*x2(i)*(1$((sameas(a_i,i
*  )))))-

*  sum((i)$((ord(i) > 1)),m_trans1(i)*(-h*(1$((sameas(a_i,i-1
*  ))))))-

*  sum((i)$((ord(i) > 1)),m_trans2(i)*(1$((sameas(a_i,i)))-(1
*  $((sameas(a_i,i-1)))))) =e= 0;

* d_u(a_i) .. sum((i)$(ord(i) > 1),6*2*u(i-1)*(1$((sameas(a_i
*  ,i-1)))))-

*  sum((i)$((ord(i) > 1)),m_trans2(i)*(-h*(1$((sameas(a_i,i-1
*  )))))) 

*  =e= 0;


* model m_foo /
*     d_x1.x1,
*     d_x2.x2,
*     d_u.u,
*     trans1.m_trans1,
*     trans2.m_trans2
* /;


* m_trans1.l(i) = trans1.m(i);
* m_trans2.l(i) = trans2.m(i);

* solve m_foo using mcp;

* obj.l = sum(i$(ord(i) > 1), 6*sqr(u.l(i-1)) + 2*sqr(x1.l(i)) + sqr(x2.l(i)));
* display obj.l;

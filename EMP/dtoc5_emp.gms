*! title: Control problem of dtoc4 with a mixed state-control constraint, KKT by EMP
*! source: MCPLIB, public/dtoc5_mcp
*! reference: Dirkse and Ferris, Optimization Methods and Software 5 (1995) 319-345
*! math-type: AVI
*! tags: fixed-vars, scalable
* Testing repository version of mcplib2/public/dtoc5_mcp.gms from MCPLIB (Dirkse and Ferris 1995; Michael Ferris's master copy, December 2026).
* Source: not recorded in the MCPLIB file.
* The NLP of dtoc5_mcp.gms (mcplib2/public), with its KKT conditions formed by EMP.
* The EMP information is written in ReSHOP syntax (embeddedCode reshop) in place of the MCPLIB
* file's EMP info file; option emp = reshop is needed for that syntax. The single agent is
* placed in Nash(), so ReSHOP forms its KKT conditions and solves them as an MCP, as JAMS does
* for the MCPLIB file's 'equilibrium' with one 'min' agent.
* The MCPLIB file's NLP solve and its written-out MCP (dtoc5_mcp) are commented out.
* The size option N1 is renamed --dimension.
* Option --dimension (default 1001): number of grid points
$if not set dimension $set dimension 1001
$setglobal states 4
$setglobal controls 1

set i /1 * %dimension%/;

set S /1 * %states% /;
set C /1 * %controls% /;

variables x(i, S);
variables p(i, S);
variables u(i, C);
variables obj;

equations cost;
equations trans1(i);
equations trans2(i);
equations trans3(i);
equations trans4(i);
equations pred1(i);
equations pred2(i);
equations pred3(i);
equations pred4(i);
equations side(i);

scalar h;
h = (4.2 / (%dimension% - 1));

cost.. obj =e= sum(S, sqr(x('%dimension%',S)));

pred1(i)$(ord(i) < card(i))..
     p(i, '1') =e= x(i,'1') + h*(-0.5*x(i,'1') + 5*x(i,'2'));

trans1(i)$(ord(i) < card(i))..
     x(i+1, '1') =e= x(i,'1') + h/2*(-0.5*x(i,'1') + 5*x(i,'2') - 0.5*p(i,'1') + 5*p(i,'2'));

pred2(i)$(ord(i) < card(i))..
     p(i, '2') =e= x(i,'2') + h*(-5*x(i,'1') - 0.5*x(i,'2') + u(i,'1'));

trans2(i)$(ord(i) < card(i))..
     x(i+1, '2') =e= x(i,'2') + h/2*(-5*x(i,'1') - 0.5*x(i,'2') + u(i,'1') -5*p(i,'1') -0.5*p(i,'2') + u(i,'1'));

pred3(i)$(ord(i) < card(i))..
     p(i, '3') =e= x(i,'3') + h*(-0.6*x(i,'3') + 10*x(i,'4'));

trans3(i)$(ord(i) < card(i))..
     x(i+1, '3') =e= x(i,'3') + h/2*(-0.6*x(i,'3') + 10*x(i,'4') -0.6*p(i,'3') + 10*p(i,'4'));

pred4(i)$(ord(i) < card(i))..
     p(i, '4') =e= x(i,'4') + h*(-10*x(i,'3') - 0.6*x(i,'4') + u(i,'1'));

trans4(i)$(ord(i) < card(i))..
     x(i+1, '4') =e= x(i,'4') + h/2*(-10*x(i,'3') - 0.6*x(i,'4') + u(i,'1') -10*p(i,'3') - 0.6*p(i,'4') + u(i,'1'));

side(i)$(ord(i) < card(i))..
     3*u(i,'1') + 2*x(i,'2') =l= 4;

x.up('%dimension%',S) = 1;
x.fx('1',S) = 10;

u.up(i,C) = 0.2;

p.fx('%dimension%',S) = 0;
u.fx('%dimension%',C) = 0;

model foo /all/;

embeddedCode reshop:
opt: min obj x p u cost pred1 trans1 pred2 trans2 pred3 trans3 pred4 trans4 side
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
*     d_p(a_i,a_S),
*     d_u(a_i,a_C);

* variables
*     m_trans1(i),
*     m_trans2(i),
*     m_trans3(i),
*     m_trans4(i),
*     m_pred1(i),
*     m_pred2(i),
*     m_pred3(i),
*     m_pred4(i);

* negative variables
*     m_side(i);


* d_x(a_i,a_S) .. sum(s,2*x("%dimension%",s)*(1$((sameas(a_i,"%dimension%")
*   and sameas(a_s,s)))))-

*  sum((i)$((ord(i) < card(i))),m_side(i)*2*(1$((sameas(a_i,i
*  ) and sameas(a_s,"2")))))-

*  sum((i)$((ord(i) < card(i))),m_trans1(i)*(1$((sameas(a_i,i
*  +1) and sameas(a_s,"1")))-(1$((sameas(a_i,i) and sameas(a_s,"1"
*  )))+(h/2)*(-0.5*(1$((sameas(a_i,i) and sameas(a_s,"1"))))+5*
*  (1$((sameas(a_i,i) and sameas(a_s,"2"))))))))-

*  sum((i)$((ord(i) < card(i))),m_trans2(i)*(1$((sameas(a_i,i
*  +1) and sameas(a_s,"2")))-(1$((sameas(a_i,i) and sameas(a_s,"2"
*  )))+(h/2)*(-5*(1$((sameas(a_i,i) and sameas(a_s,"1"))))-0.5*
*  (1$((sameas(a_i,i) and sameas(a_s,"2"))))))))-

*  sum((i)$((ord(i) < card(i))),m_trans3(i)*(1$((sameas(a_i,i
*  +1) and sameas(a_s,"3")))-(1$((sameas(a_i,i) and sameas(a_s,"3"
*  )))+(h/2)*(-0.6*(1$((sameas(a_i,i) and sameas(a_s,"3"))))+10*
*  (1$((sameas(a_i,i) and sameas(a_s,"4"))))))))-

*  sum((i)$((ord(i) < card(i))),m_trans4(i)*(1$((sameas(a_i,i
*  +1) and sameas(a_s,"4")))-(1$((sameas(a_i,i) and sameas(a_s,"4"
*  )))+(h/2)*(-10*(1$((sameas(a_i,i) and sameas(a_s,"3"))))-0.6*
*  (1$((sameas(a_i,i) and sameas(a_s,"4"))))))))-

*  sum((i)$((ord(i) < card(i))),m_pred1(i)*(-(1$((sameas(a_i,i
*  ) and sameas(a_s,"1")))+h*(-0.5*(1$((sameas(a_i,i) and sameas
*  (a_s,"1"))))+5*(1$((sameas(a_i,i) and sameas(a_s,"2"))))))))
*  -

*  sum((i)$((ord(i) < card(i))),m_pred2(i)*(-(1$((sameas(a_i,i
*  ) and sameas(a_s,"2")))+h*(-5*(1$((sameas(a_i,i) and sameas(a_s
*  ,"1"))))-0.5*(1$((sameas(a_i,i) and sameas(a_s,"2"))))))))-

*  sum((i)$((ord(i) < card(i))),m_pred3(i)*(-(1$((sameas(a_i,i
*  ) and sameas(a_s,"3")))+h*(-0.6*(1$((sameas(a_i,i) and sameas
*  (a_s,"3"))))+10*(1$((sameas(a_i,i) and sameas(a_s,"4")))))))
*  )-

*  sum((i)$((ord(i) < card(i))),m_pred4(i)*(-(1$((sameas(a_i,i
*  ) and sameas(a_s,"4")))+h*(-10*(1$((sameas(a_i,i) and sameas
*  (a_s,"3"))))-0.6*(1$((sameas(a_i,i) and sameas(a_s,"4"))))))
*  )) =e= 0;

* d_p(a_i,a_S) .. -

*  sum((i)$((ord(i) < card(i))),m_trans1(i)*(-(h/2)*(-0.5*(1$
*  ((sameas(a_i,i) and sameas(a_s,"1"))))+5*(1$((sameas(a_i,i) and
*   sameas(a_s,"2")))))))-

*  sum((i)$((ord(i) < card(i))),m_trans2(i)*(-(h/2)*(-5*(1$((sameas
*  (a_i,i) and sameas(a_s,"1"))))-0.5*(1$((sameas(a_i,i) and sameas
*  (a_s,"2")))))))-

*  sum((i)$((ord(i) < card(i))),m_trans3(i)*(-(h/2)*(-0.6*(1$
*  ((sameas(a_i,i) and sameas(a_s,"3"))))+10*(1$((sameas(a_i,i)
*   and sameas(a_s,"4")))))))-

*  sum((i)$((ord(i) < card(i))),m_trans4(i)*(-(h/2)*(-10*(1$(
*  (sameas(a_i,i) and sameas(a_s,"3"))))-0.6*(1$((sameas(a_i,i)
*   and sameas(a_s,"4")))))))-

*  sum((i)$((ord(i) < card(i))),m_pred1(i)*(1$((sameas(a_i,i)
*   and sameas(a_s,"1")))))-

*  sum((i)$((ord(i) < card(i))),m_pred2(i)*(1$((sameas(a_i,i)
*   and sameas(a_s,"2")))))-

*  sum((i)$((ord(i) < card(i))),m_pred3(i)*(1$((sameas(a_i,i)
*   and sameas(a_s,"3")))))-

*  sum((i)$((ord(i) < card(i))),m_pred4(i)*(1$((sameas(a_i,i)
*   and sameas(a_s,"4"))))) 

*  =e= 0;

* d_u(a_i,a_C) .. -

*  sum((i)$((ord(i) < card(i))),m_side(i)*3*(1$((sameas(a_i,i
*  ) and sameas(a_c,"1")))))-

*  sum((i)$((ord(i) < card(i))),m_trans2(i)*(-(h/2)*(1$((sameas
*  (a_i,i) and sameas(a_c,"1")))+1$((sameas(a_i,i) and sameas(a_c
*  ,"1"))))))-

*  sum((i)$((ord(i) < card(i))),m_trans4(i)*(-(h/2)*(1$((sameas
*  (a_i,i) and sameas(a_c,"1")))+1$((sameas(a_i,i) and sameas(a_c
*  ,"1"))))))-

*  sum((i)$((ord(i) < card(i))),m_pred2(i)*(-h*(1$((sameas(a_i
*  ,i) and sameas(a_c,"1"))))))-

*  sum((i)$((ord(i) < card(i))),m_pred4(i)*(-h*(1$((sameas(a_i
*  ,i) and sameas(a_c,"1")))))) 

*  =l= 0;


* model m_foo /
*     d_x.x,
*     d_p.p,
*     d_u.u,
*     side.m_side,
*     trans1.m_trans1,
*     trans2.m_trans2,
*     trans3.m_trans3,
*     trans4.m_trans4,
*     pred1.m_pred1,
*     pred2.m_pred2,
*     pred3.m_pred3,
*     pred4.m_pred4
* /;


* solve m_foo using mcp;


 

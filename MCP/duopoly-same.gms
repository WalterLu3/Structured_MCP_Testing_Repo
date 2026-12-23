*! title: Discounted duopoly as duopoly-tsm1 from seven starting points near known solutions
*! source: MCPLIB, duopoly-same
*! reference: Dirkse and Ferris, Optimization Methods and Software 5 (1995) 319-345
* Testing repository version of duopoly-same.gms from MCPLIB (Dirkse and Ferris 1995; Michael Ferris's master copy, December 2026).
* Source: not recorded in the MCPLIB file.
* The seven solves from different starting points are instances.
* Solver limits commented out.
* The final check of the solution in the duopoly (NCP) formulation is commented out.
* Instances, selected with --run (default 1):
*   run=1  (1, 1, 1)
*   run=2  near solution r(1)
*   run=3  near solution r(2)
*   run=4  (10, 10, 5)
*   run=5  near solution rhat(2)
*   run=6  near solution rhat(3)
*   run=7  near solution r(2), perturbed
$if not set run $set run 1
option limrow=0, limcol=0;
sets I /1*7/;
alias (J,I);
scalar delta /.9/;

parameters pi(I,J);
table pi(I,J)
	1	2	3	4	5	6	7
2		2.5	5	5	5	5	5
3			4	8	8	8	8
4				4.5	9	9	9
5					4.	8	8
6						2.5	5 ;

variables v(I)
variables w(I);
positive variables x(I,J);

equations f(I),g(I),h(I,J);

f(I).. sum(J,x(I,J)) - 1. =e= 0;
g(I).. w(i) - sum(J,pi(I,J)*x(I,J)) - delta *sum(J,v(J)*x(I,J))
          =e= 0;
h(I,J).. v(I) - delta*w(J) - pi(J,I) =g= 0;

model duop /f.v,g.w,h.x /;

$ifThen %run% == 1
* hard starting point
v.l(I) = 1.;
w.l(I) = 1.;
x.l(I,J) = 1.;

* [testing repository: commented out, a solver limit]
* duop.iterlim = 40000;
* Path 4.6 finds rhat(1) from this starting point
solve duop using mcp;

$elseIf %run% == 2
* solution r(1) (may have to fix some values of x to get it)
v.l(I) = 38.5;
w.l(I) = 38.3;
x.l(I,J) = 0;
x.l("1","4") = 1.0;
x.l("2","2") = (5 + delta)/(5*delta+9*sqr(delta));
x.l("2","4") = 1 - x.l("2","2");
x.l("3","2") = 1.0;
x.l("4","4") = 1.0;
x.l("5","4") = 1.0;
x.l("6","4") = 1.0;
x.l("7","4") = 1.0;

solve duop using mcp;

$elseIf %run% == 3
* solution r(2) (may have to fix some values of x to get it)
v.l(I) = 22.5;
w.l(I) = 20.3;
x.l(I,J) = 0;
x.l("1","1") = (3*sqr(delta) - 1)*(1+sqr(delta)+power(delta,4))/
  (8+7*sqr(delta)+2*power(delta,4)+3*power(delta,6));
x.l("1","6") = 1 - x.l("1","1");
x.l("2","1") = 1.0;
x.l("3","2") = 1.0;
x.l("4","3") = 1.0;
x.l("5","4") = 1.0;
x.l("6","5") = 1.0;
x.l("7","5") = 1.0;

solve duop using mcp;

$elseIf %run% == 4
* rhat(1) easy for Path 4.6 to find
v.l(I) = 10;
w.l(I) = 10;
x.l(I,J) = 5;

solve duop using mcp;

$elseIf %run% == 5
* solution rhat(2) (may have to fix some values of x to get it)
v.l(I) = 24.5;
w.l(I) = 25.3;
x.l(I,J) = 0;
x.l("1","3") = 1.0;
x.l("2","2") = 1.0;
x.l("3","2") = (3*sqr(delta) - 1)*(1+sqr(delta)+power(delta,4))/
  (8+7*sqr(delta)+2*power(delta,4)+3*power(delta,6));
x.l("3","3") = 1 - x.l("3","2");
x.l("4","3") = 1.0;
x.l("5","3") = 1.0;
x.l("6","3") = 1.0;
x.l("7","3") = 1.0;

solve duop using mcp;

$elseIf %run% == 6
* solution rhat(3) (may have to fix some values of x to get it)
v.l(I) = 24.5;
w.l(I) = 25.3;
x.l(I,J) = 0;
x.l("1","3") = 1.0;
x.l("2","2") = (3*sqr(delta) - 1)*(1+sqr(delta)+power(delta,4))/
  (8+7*sqr(delta)+2*power(delta,4)+3*power(delta,6));
x.l("2","3") = 1 - x.l("2","2");
x.l("3","3") = 1.0;
x.l("4","3") = 1.0;
x.l("5","3") = 1.0;
x.l("6","3") = 1.0;
x.l("7","3") = 1.0;

solve duop using mcp;

$elseIf %run% == 7
* Solution close to r(2)
v.l(I) = 29.28;
v.l(I)$(ord(I) le 2) = 22.55;
v.l("3") = 23.27;
v.l(I)$(ord(I) gt 3 and ord(I) lt 5) = 27.;
w.l(I) = 25.06;
w.l(I)$(ord(I) le 3 and ord(I) gt 1) = 20.3;
w.l("4") = 20.94;
w.l("5") = 23.64;
x.l(I,J) = 0;
x.l("1","1") = (3*sqr(delta) - 1)*(1+sqr(delta)+power(delta,4))/
  (8+7*sqr(delta)+2*power(delta,4)+3*power(delta,6));
x.l("1","6") = 1 - x.l("1","1");
x.l("2","1") = 1.0;
x.l("3","2") = 1.0;
x.l("4","3") = 1.0;
x.l("5","4") = 1.0;
x.l("6","5") = 1.0;
x.l("7","5") = 1.0;

solve duop using mcp;

$else
$abort --run must be between 1 and 7
$endIf
* [testing repository: commented out, a check of the benchmark or a solution]
* v.lo(I) = 0; w.lo(I) = 0;

* equations fm(I),gm(I);

* fm(I).. sum(J,x(I,J)) - 1. =g= 0;
* gm(I).. w(i) - sum(J,pi(I,J)*x(I,J)) - delta*sum(J,v(J)*x(I,J))
*           =g= 0;

* model duopm /fm.v,gm.w,h.x /;

* [testing repository: commented out, a solver limit]
* duopm.iterlim = 0;
* solve duopm using mcp;

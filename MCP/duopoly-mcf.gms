*! title: Discounted duopoly with free v and w, six starting points
*! source: MCPLIB, duopoly-mcf
*! reference: Dirkse and Ferris, Optimization Methods and Software 5 (1995) 319-345
* Testing repository version of duopoly-mcf.gms from MCPLIB (Dirkse and Ferris 1995; Michael Ferris's master copy, December 2026).
* Source: not recorded in the MCPLIB file.
* The 6 solves from different starting points are instances.
* For run=4 the random numbers of run=3 are drawn first, so it starts where the MCPLIB file did.
* Solver limits commented out.
* The final check of the solution in the duopoly (NCP) formulation is commented out.
* Instances, selected with --run (default 1):
*   run=1  (1, 1, 1)
*   run=2  (10, 10, 5)
*   run=3  random x in [0,1] (seed 101)
*   run=4  random x in [0,5] (seed 101, after run 3's numbers)
*   run=5  near the solution r(2)
*   run=6  near solution r(2), perturbed
$if not set run $set run 1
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

variables v(I),w(I);
positive variables x(I,J);

equations f(I),g(I),h(I,J);

f(I).. 1. - sum(J,x(I,J)) =e= 0;
g(I).. w(i) - sum(J,pi(I,J)*x(I,J)) - delta *sum(J,v(J)*x(I,J))
          =e= 0;
h(I,J).. v(I) - delta*w(J) - pi(J,I) =g= 0;

model duop /f.v,g.w,h.x /;

$ifThen %run% == 1
* r(1): kinked demand solution
v.l(I) = 1.;
w.l(I) = 1.;
x.l(I,J) = 1.;

* [testing repository: commented out, a solver limit]
* duop.iterlim = 40000;
solve duop using mcp;

$elseIf %run% == 2
* rhat(1)
v.l(I) = 10;
w.l(I) = 10;
x.l(I,J) = 5;

solve duop using mcp;

$elseIf %run% == 3
* rhat(2)
option seed = 101;
v.l(I) = 0.5;
w.l(I) = 0.8;
x.l(I,J) = uniform(0,1);

solve duop using mcp;

$elseIf %run% == 4
* rhat(3)
* The random numbers drawn for run=3 come first, as in the MCPLIB file:
option seed = 101;
x.l(I,J) = uniform(0,1);
v.l(I) = 0.5;
w.l(I) = 0.8;
x.l(I,J) = uniform(0,5);

solve duop using mcp;

$elseIf %run% == 5
* new solution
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

$elseIf %run% == 6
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
$abort --run must be between 1 and 6
$endIf
* [testing repository: commented out, a check of the benchmark or a solution]
* v.lo(I) = 0; w.lo(I) = 0;

* equations fm(I),gm(I);

* fm(I).. sum(J,x(I,J)) - 1. =g= 0;
* gm(I).. w(i) - sum(J,pi(I,J)*x(I,J)) - delta *sum(J,v(J)*x(I,J))
*           =g= 0;

* model duopm /fm.v,gm.w,h.x /;

* [testing repository: commented out, a solver limit]
* duopm.iterlim = 0;
* solve duopm using mcp;

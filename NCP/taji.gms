*! title: Five-variable MCP with arctan terms and a sum constraint, rho = 10 or 20
*! source: MCPLIB, taji
*! reference: Dirkse and Ferris, Optimization Methods and Software 5 (1995) 319-345
* Testing repository version of taji.gms from MCPLIB (Dirkse and Ferris 1995; Michael Ferris's master copy, December 2026).
* Source: not recorded in the MCPLIB file.
* The two loops over the 6 starting points (rho = 10, then rho = 20) now solve the one
* selected by --run.
* Instances, selected with --run (default 1):
*   run=1  rho = 10, starting point run1
*   run=2  rho = 10, starting point run2
*   run=3  rho = 10, starting point run3
*   run=4  rho = 10, starting point run4
*   run=5  rho = 10, starting point run5
*   run=6  rho = 10, starting point run6
*   run=7  rho = 20, starting point run1
*   run=8  rho = 20, starting point run2
*   run=9  rho = 20, starting point run3
*   run=10  rho = 20, starting point run4
*   run=11  rho = 20, starting point run5
*   run=12  rho = 20, starting point run6
$if not set run $set run 1
$ifE (%run%<1)or(%run%>12) $abort --run must be between 1 and 12

set run / run1 * run6 /;
set t   / 1 * 5/;
alias (t,t1);

table ipt(t,run)
        run1    run2    run3    run4    run5    run6
1       25      10      10			1
2                       	2.5		1
3               10     		2.5		1
4                     		2.5		1
5               10   		2.5		1;

scalar rho;

positive variable x(t);
positive variable mu;
equations f(t);
equations con1;

parameter const(t) / 1 5.308, 2 0.008, 3 -0.938, 4 1.024, 5 -1.312 /;
table a(t,t) 
	1	2	3	4	5
1	0.726	-0.949	0.266	-1.193	-0.504
2	1.645	0.678	0.333	-0.217	-1.443
3	-1.016	-0.225	0.769	0.934	1.007
4	1.063	0.567	-1.144	0.550	-0.548
5	-0.259	1.453	-1.073	0.509	1.026;

f(t1)..
	sum(t, a(t1,t)*x(t)) + rho*arctan(x(t1) - 2) + const(t1) - mu =g= 0;

con1.. sum(t1, x(t1)) =g= 10;

model m /f.x, con1.mu /;

rho = 10$(%run% <= card(run)) + 20$(%run% > card(run));
loop (run$(ord(run) = %run% - card(run)$(%run% > card(run))),
  x.l(t) = ipt(t, run);
  mu.l = 0;

  solve m using mcp;
);


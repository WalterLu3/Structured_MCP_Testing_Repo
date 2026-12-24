*! title: Nonsmooth box-constrained VI of Xu with y = max(arctan(x1 - 2), arctan(2x1 - 4))
*! source: MCPLIB, xu1mcf
*! reference: Dirkse and Ferris, Optimization Methods and Software 5 (1995) 319-345
* Testing repository version of xu1mcf.gms from MCPLIB (Dirkse and Ferris 1995; Michael Ferris's master copy, December 2026).
* Source: Michael Ferris's revision of xu1.gms (the mcf suffix): the row matched to the free y is written w + v =e= 1. See the comments below for the Xu models.
* The solves are instances: the file runs as in MCPLIB up to the selected solve, skipping the solves before it, and stops after it.
* Instances, selected with --run (default 1):
*   run=1  x at its lower bounds
*   run=2  x at its lower bounds, x1 at its upper bound
*   run=3  x at its lower bounds, x2 at its upper bound
*   run=4  x at its lower bounds, x3 at its upper bound
*   run=5  x at its lower bounds, x4 at its upper bound
*   run=6  x at its lower bounds, x5 at its upper bound
*   run=7  x at its upper bounds
$if not set run $set run 1
$ifE (%run%<1)or(%run%>7) $abort --run must be between 1 and 7
$ontext
I have placed the Xu models from the paper "Fukushima's Regularized
Gap Function and Peng's D-Gap Function for Nonsmooth Variational
Inequalities" in the mcplib directory under the names xu1.gms, ...,
xu5.gms.  The fifth model is not from the paper, but one that I
made up based upon his models.

I used the reformulation for y = max(a,b) that I gave you
before I left.  PATH quickly succeeds on all of the tests.

You can cause PATH to have some difficulty by make the initial
values for the added w and v variables equal to zero, but it
still solves all of them.  (xu5 is the only one requiring restarts).

Todd
$offtext

set t /1*5/;
alias (t,t1);

scalar rho /10/;

variable x(t);
equations f(t);

variable y;
positive variable w,v;
equation w_eq, v_eq, y_eq;

parameter const(t) / 1 5.308, 2 0.008, 3 -0.938, 4 1.024, 5 -1.312 /;
table a(t,t) 
	1	2	3	4	5
1	0.726	-0.949	0.266	-1.193	-0.504
2	1.645	0.678	0.333	-0.217	-1.443
3	-1.016	-0.225	0.769	0.934	1.007
4	1.063	0.567	-1.144	0.550	-0.548
5	-0.259	1.453	-1.073	0.509	1.025;

x.lo(t) = 1;
x.up(t) = 6;

f(t1)..
	(sum(t, a(t1,t)*x(t)) + rho*y + const(t1))$(ord(t1) = 1) +
	(sum(t, a(t1,t)*x(t)) + rho*arctan(x(t1) - 2) + 
	                        const(t1))$(ord(t1) > 1) =e= 0;

w_eq.. y - arctan(x('1') - 2) =g= 0;
v_eq.. y - arctan(2*x('1') - 4) =g= 0;
y_eq.. w + v =e= 1;

model m /f.x, w_eq.w, v_eq.v, y_eq.y /;

x.l(t) = x.lo(t);
w.l = 0.5;
v.l = 0.5;
y.l = 0;
$if %run% == 1 solve m using mcp;
$if %run% == 1 $exit

x.l(t) = x.lo(t);
x.l('1') = x.up('1');
w.l = 0.5;
v.l = 0.5;
y.l = 0;
$if %run% == 2 solve m using mcp;
$if %run% == 2 $exit

x.l(t) = x.lo(t);
x.l('2') = x.up('2');
w.l = 0.5;
v.l = 0.5;
y.l = 0;
$if %run% == 3 solve m using mcp;
$if %run% == 3 $exit

x.l(t) = x.lo(t);
x.l('3') = x.up('3');
w.l = 0.5;
v.l = 0.5;
y.l = 0;
$if %run% == 4 solve m using mcp;
$if %run% == 4 $exit

x.l(t) = x.lo(t);
x.l('4') = x.up('4');
w.l = 0.5;
v.l = 0.5;
y.l = 0;
$if %run% == 5 solve m using mcp;
$if %run% == 5 $exit

x.l(t) = x.lo(t);
x.l('5') = x.up('5');
w.l = 0.5;
v.l = 0.5;
y.l = 0;
$if %run% == 6 solve m using mcp;
$if %run% == 6 $exit

x.l(t) = x.up(t);
w.l = 0.5;
v.l = 0.5;
y.l = 0;
$if %run% == 7 solve m using mcp;


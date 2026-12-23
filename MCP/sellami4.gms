*! title: Sellami's NLP #4
*! source: MCPLIB, misc/sellami4
*! reference: Dirkse and Ferris, Optimization Methods and Software 5 (1995) 319-345
* Testing repository version of mcplib2/misc/sellami4.gms from MCPLIB (Dirkse and Ferris 1995; Michael Ferris's master copy, December 2026).
* Source: the reference in the comments below.
* The loop over the starting points now solves the one selected by --run.
* Solver limits and solver selections commented out.
* Instances, selected with --run (default 1):
*   run=1  starting point run1 of the table of starting points
*   run=2  starting point run2 of the table of starting points
$if not set run $set run 1
$ifE (%run%<1)or(%run%>2) $abort --run must be between 1 and 2

*==>Sellami4.gms

$TITLE Sellami's NLP #4
$offsymxref offsymlist offuellist offuelxref
$inlinecom /* */

/* ******************************************************

Problem #4 from H. Sellami's Ph.D. thesis, section 6.1.4

Sellami gives the following problem:

min	f(x,y) := x + y + exp(x) + exp(y) + exp(xy)
	
	2*x^2  - y - 2 = 0
s.t.	1 >= 3x - 2y
	1 >=  x + 2y
	
Hicham's reported solution:
(.5687, -1.3530), obj = -1.0616

****************************************************** */

sets
run	/ run1 * run4 /,
J	/ 1 * 2 /;

parameters

includerun (run) /
run1	01
run2	01
run3	0
run4	0 / ;

/* run3 is HS's solution, 1+2 are his start points, 4 is a freebie */
table ipt(J,run)	/* initial points */
	run1	run2	run3		run4
1	-1	-5	-.5687		-1
2	-2	0	-1.3530		0	;

scalar
objval ;

variables
x, y, u;

positive variables
v, w;

equations
dx, dy
du, dv, dw;

dx ..	1 + exp(x) + y * exp(x*y)
	- u * 4 * x
	+ v * 3
	+ w * 1
	=e= 0;

dy ..	1 + exp(y) + x * exp(x*y)
	+ u * 1
	- v * 2
	+ w * 2
	=e= 0;

du ..	2 * x*x - y =e= 2;

dv ..	1 =g= 3*x - 2*y;

dw ..	1 =g=   x + 2*y;

model sellami4	/ dx.x, dy.y, du.u, dv.v, dw.w /;

* option mcp = path;
* [testing repository: commented out, a solver selection or option file]
* sellami4.optfile = 1;

option limrow = 0;
option limcol = 0;
* [testing repository: commented out, a solver limit]
* option iterlim = 100;
* option reslim = 60;

* [testing repository: commented out, a solver limit]
* option domlim = 100;

file out /sellami4.out/;
put out;
put "Sellami #4 " /;

loop (run$sameas(run,'run%run%'),
	x.l = ipt("1",run);
	y.l = ipt("2",run);
	u.l = .5;
	v.l = .5;
	w.l = .5;

	solve sellami4 using mcp;

	put "Run ", ord(run):2:0 /;
	put "       primals"/;
	put " --------------"/;
	put x.l:15:8 /;
	put y.l:15:8 /;
	put "       duals"/;
	put " --------------"/;
	put u.l:15:8 /;
	put v.l:15:8 /;
	put w.l:15:8 /;
	objval = x.l + y.l + exp(x.l) + exp(y.l) + exp(x.l*y.l)
	put " Objective value: ", objval:15:8 //;
);

*! title: Sellami's NLP #6
*! source: MCPLIB, misc/sellami6
*! reference: Dirkse and Ferris, Optimization Methods and Software 5 (1995) 319-345
* Testing repository version of mcplib2/misc/sellami6.gms from MCPLIB (Dirkse and Ferris 1995; Michael Ferris's master copy, December 2026).
* Source: the reference in the comments below.
* The loop over the starting points now solves the one selected by --run.
* Solver limits and solver selections commented out.
* Instances, selected with --run (default 1):
*   run=1  starting point run1 of the table of starting points
*   run=2  starting point run2 of the table of starting points
$if not set run $set run 1
$ifE (%run%<1)or(%run%>2) $abort --run must be between 1 and 2

*==>Sellami6.gms

$TITLE Sellami's NLP #6
$offsymxref offsymlist offuellist offuelxref
$inlinecom /* */

/* ******************************************************

Problem #6 from H. Sellami's Ph.D. thesis, section 6.1.4

Sellami gives the following problem:

min	f(x,y) := x + y + exp(x) + exp(y) + exp(xy)

s.t.	1 >= 2*x^2 - y
	2 >= x^2 + y^2
	
Hicham's reported solution:
(-.1560, -.9513), obj = 1.1345

****************************************************** */

sets
run	/ run1 * run5 /,	/* first 3 are HS, 4th solu */
J	/ 1 * 2 /;

parameters

includerun (run) /
run1	01
run2	01
run3	0
run4	0
run5	0 / ;

table ipt(J,run)	/* initial points */
	run1	run2	run3	run4	run5
1	2	2	-2		-1
2	4	1	-3		0	;

scalar
objval ;

variables
x, y;

positive variables
u, v;

equations
dx, dy
du, dv;

dx ..	1 + exp(x) + y * exp(x*y)
	+ u * 4 * x
	+ v * 2 * x
	=e= 0;

dy ..	1 + exp(y) + x * exp(x*y)
	- u * 1
	+ v * 2 * y
	=e= 0;

du ..	1 =g= 2*x*x - y;

dv ..	2 =g=  x*x + y*y;

model sellami6	/ dx.x, dy.y, du.u, dv.v /;

* [testing repository: commented out, a solver selection or option file]
* option mcp = path;
* sellami6.optfile = 1;

option limrow = 0;
option limcol = 0;
* [testing repository: commented out, a solver limit]
* option iterlim = 100;
* option reslim = 60;

* [testing repository: commented out, a solver limit]
* option domlim = 100;

file out /sellami6.out/;
put out;
put "Sellami #6 " /;

loop (run$sameas(run,'run%run%'),
	x.l = ipt("1",run);
	y.l = ipt("2",run);
	u.l = 1;
	v.l = 1;

	solve sellami6 using mcp;

	put "Run ", ord(run):2:0 /;
	put "       primals"/;
	put " --------------"/;
	put x.l:15:8 /;
	put y.l:15:8 /;
	put "       duals"/;
	put " --------------"/;
	put u.l:15:8 /;
	put v.l:15:8 /;
	objval = x.l + y.l + exp(x.l) + exp(y.l) + exp(x.l*y.l)
	put " Objective value: ", objval:15:8 //;
);

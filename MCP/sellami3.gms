*! title: Sellami's NLP #3
*! source: MCPLIB, misc/sellami3
*! reference: Dirkse and Ferris, Optimization Methods and Software 5 (1995) 319-345
*! tags: nonlinear-equations
* Testing repository version of mcplib2/misc/sellami3.gms from MCPLIB (Dirkse and Ferris 1995; Michael Ferris's master copy, December 2026).
* Source: the reference in the comments below.
* The loop over the starting points now solves the one selected by --run.
* Solver limits and solver selections commented out.
* Instances, selected with --run (default 1):
*   run=1  starting point run1 of the table of starting points
*   run=2  starting point run2 of the table of starting points
$if not set run $set run 1
$ifE (%run%<1)or(%run%>2) $abort --run must be between 1 and 2

*==>Sellami3.gms

$TITLE Sellami's NLP #3
$offsymxref offsymlist offuellist offuelxref
$inlinecom /* */

/* ******************************************************

Problem #3 from H. Sellami's Ph.D. thesis, section 6.1.4

Sellami gives the following problem:

min	f(x,y,z) := sin(x*x) + 2*cos(y*y) + sin(z*z)

	
s.t.	sin(x) + sin(y) + sin(z) - 1 = 0
	cos(x) + cos(y) + cos(z) = 0
	
Hicham's reported solution (local optimum?):
(.1667, 1.5707, 3.3083), obj = -2.5335

****************************************************** */

sets
run	/ run1 * run5 /,	/* runs 3,4 are from HS's sol. pts. */
J	/ 1 * 3 /;

parameters

includerun (run) /
run1	01
run2	01
run3	0
run4	0
run5	0 / ;

table ipt(J,run)	/* initial points */
	run1	run2	run3	run4	run5
1	1	3	.1667	1.5707	2.17
2	2	4	1.5707	3.9530	1.77
3	3	2	3.3083	0.8114	2.17	;

scalar
objval ;

variables
x, y, z,
u, v;

equations
dx, dy, dz,
du, dv;

dx ..	cos(x*x) * 2*x
	- u * cos(x)
	+ v * sin(x)
	=e= 0;

dy ..	-2 * sin(y*y) * 2*y
	- u * cos(y)
	+ v * sin(y)
	=e= 0;

dz ..	cos(z*z) * 2*z
	- u * cos(z)
	+ v * sin(z)
	=e= 0;

du ..	sin(x) + sin(y) + sin(z) =e= 1;

dv ..	cos(x) + cos(y) + cos(z) =e= 0;

model sellami3	/ dx.x, dy.y, dz.z, du.u, dv.v /;

* [testing repository: commented out, a solver selection or option file]
* option mcp = path;
* sellami3.optfile = 1;

option limrow = 0;
option limcol = 0;
* [testing repository: commented out, a solver limit]
* option iterlim = 100;
* option reslim = 60;

* [testing repository: commented out, a solver limit]
* option domlim = 100;

file out /sellami3.out/;
put out;
put "Sellami #3 " /;

loop (run$sameas(run,'run%run%'),
	x.l = ipt("1",run);
	y.l = ipt("2",run);
	z.l = ipt("3",run);
	u.l = 0;
	v.l = 0;

	solve sellami3 using mcp;

	put "Run ", ord(run):2:0 /;
	put "       primals"/;
	put " --------------"/;
	put x.l:15:8 /;
	put y.l:15:8 /;
	put z.l:15:8 /;
	put "       duals"/;
	put " --------------"/;
	put u.l:15:8 /;
	put v.l:15:8 /;
	objval = sin(x.l*x.l) + 2*cos(y.l*y.l) + sin(z.l*z.l);
	put " Objective value: ", objval:15:8 //;
);

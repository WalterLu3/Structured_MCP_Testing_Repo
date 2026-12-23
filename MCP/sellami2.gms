*! title: Sellami's NLP #2
*! source: MCPLIB, misc/sellami2
*! reference: Dirkse and Ferris, Optimization Methods and Software 5 (1995) 319-345
*! tags: nonlinear-equations
* Testing repository version of mcplib2/misc/sellami2.gms from MCPLIB (Dirkse and Ferris 1995; Michael Ferris's master copy, December 2026).
* Source: the reference in the comments below.
* The loop over the starting points now solves the one selected by --run.
* Solver limits and solver selections commented out.
* Instances, selected with --run (default 1):
*   run=1  starting point run1 of the table of starting points
*   run=2  starting point run2 of the table of starting points
*   run=3  starting point run3 of the table of starting points
$if not set run $set run 1
$ifE (%run%<1)or(%run%>3) $abort --run must be between 1 and 3

*==>Sellami2.gms

$TITLE Sellami's NLP #2
$offsymxref offsymlist offuellist offuelxref
$inlinecom /* */

/* ******************************************************

Problem #1 from H. Sellami's Ph.D. thesis, section 6.1.4

Sellami gives the following problem:

min	f(x) := x1^2 - x1*x2 + 2*x2^2 + 3*x2 + x3^2

	
s.t.	exp(x1) - 2*exp(x2) + x3 - 1 = 0
	exp(x1) - 3*exp(x3) + 2*x2 - 1 = 0
	
Hicham's reported solution:
x = (1.1537, -0.1906, -0.5170)

****************************************************** */

sets
run	/ run1 * run4 /,
J	/ 1 * 3 /;

parameters

includerun (run) /
run1	01
run2	01
run3	01
run4	0 /;

table ipt(J,run)	/* initial points */
	run1	run2	run3	run4
1	0	-3	-12	1.1537
2	0	-2	-10	-.1906
3	0	-1	-12	-.517	;

scalar
objval ;

variables
x, y, z,
u, v;

equations
dx, dy, dz,
du, dv;

dx ..	2*x - y
	- u * exp(x)
	- v * exp(x)
	=e= 0;

dy ..	-x + 4*y + 3
	+ u * 2 * exp(y)
	- v * 2
	=e= 0;

dz ..	2*z
	- u
	+ v * 3 * exp(z)
	=e= 0;

du ..	exp(x) - 2*exp(y) + z =e= 1;

dv ..	exp(x) + 2*y - 3*exp(z) =e= 1;

model sellami2	/ dx.x, dy.y, dz.z, du.u, dv.v /;

* [testing repository: commented out, a solver selection or option file]
* option mcp = path;
* sellami2.optfile = 1;

option limrow = 0;
option limcol = 0;
* [testing repository: commented out, a solver limit]
* option iterlim = 100;
* option reslim = 60;

* [testing repository: commented out, a solver limit]
* option domlim = 100;

file out /sellami2.out/;
put out;
put "Sellami #2 " /;

loop (run$sameas(run,'run%run%'),
	x.l = ipt("1",run);
	y.l = ipt("2",run);
	z.l = ipt("3",run);
	u.l = 0;
	v.l = 0;

	solve sellami2 using mcp;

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
	objval = x.l*x.l - x.l*y.l + 2*y.l*y.l + 3*y.l + z.l*z.l;
	put " Objective value: ", objval:15:8 //;
);

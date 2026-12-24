*! title: Sellami's NLP #5
*! source: MCPLIB, misc/sellami5
*! reference: Dirkse and Ferris, Optimization Methods and Software 5 (1995) 319-345
* Testing repository version of mcplib2/misc/sellami5.gms from MCPLIB (Dirkse and Ferris 1995; Michael Ferris's master copy, December 2026).
* Source: the reference in the comments below.
* The loop over the starting points now solves the one selected by --run.
* Solver limits and solver selections commented out.
* Instances, selected with --run (default 1):
*   run=1  starting point run1 of the table of starting points
*   run=2  starting point run2 of the table of starting points
$if not set run $set run 1
$ifE (%run%<1)or(%run%>2) $abort --run must be between 1 and 2

*==>Sellami5.gms

$TITLE Sellami's NLP #5
$offsymxref offsymlist offuellist offuelxref
$inlinecom /* */

/* ******************************************************

Problem #5 from H. Sellami's Ph.D. thesis, section 6.1.4

Sellami gives the following problem:

min	f(x) := x^2 - x*y + 2*y^2 + 3*y + y^2

	
s.t.	0.5 >= x^2 + y^2
	
	
Hicham's reported solution:
x = (-.2343, -.6672, 0)

****************************************************** */

sets
run	/ run1 * run5 /,
J	/ 1 * 3 /;

parameters

includerun (run) /
run1	01
run2	01
run3	0
run4	0
run5	0 /;

table ipt(J,run)	/* initial points */
	run1	run2	run3	run4	run5
1	1	-2	1	-.234	1
2	2	-3	2	-.667	1
3	3	-2	3	0	1	;

scalar
objval ;

variables
x, y, z;

positive variable
u;

equations
dx, dy, dz,
du;

dx ..	2*x - y
	+ u * 2 * x
	=e= 0;

dy ..	-x + 4*y + 3
	+ u * 2 * y
	=e= 0;

dz ..	2*z
	=e= 0;

du ..	0.5 =g= x*x + y*y;

model sellami5	/ dx.x, dy.y, dz.z, du.u /;

* [testing repository: commented out, a solver selection or option file]
* sellami5.optfile = 1;

option limrow = 0;
option limcol = 0;
* [testing repository: commented out, a solver limit]
* option iterlim = 100;
* option reslim = 60;

* [testing repository: commented out, a solver limit]
* option domlim = 100;

file out /sellami5.out/;
put out;
put "Sellami #5 " /;

loop (run$sameas(run,'run%run%'),
	x.l = ipt("1",run);
	y.l = ipt("2",run);
	z.l = ipt("3",run);
	u.l = 0;

	solve sellami5 using mcp;

	put "Run ", ord(run):2:0 /;

	put "       primals"/;
	put " --------------"/;
	put x.l:15:8 /;
	put y.l:15:8 /;
	put z.l:15:8 /;

	put "       duals"/;
	put " --------------"/;
	put u.l:15:8 /;

	objval = x.l*x.l - x.l*y.l + 2*y.l*y.l + 3*y.l + z.l*z.l;
	put " Objective value: ", objval:15:8 //;
);

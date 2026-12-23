*! title: Hock/Schittkowski #66
*! source: MCPLIB, misc/hs66
*! reference: Dirkse and Ferris, Optimization Methods and Software 5 (1995) 319-345
* Testing repository version of mcplib2/misc/hs66.gms from MCPLIB (Dirkse and Ferris 1995; Michael Ferris's master copy, December 2026).
* Source: the reference in the comments below.
* Named hs066_mcp in the repository (MCPLIB: hs66): the KKT conditions of Hock and Schittkowski's
* problem 66, written out as an MCP. EMP/hs066 is the NLP, with its KKT conditions formed by EMP.
* The loop over the starting points now solves the one selected by --run.
* MCPLIB leaves out starting points run1 to run1 of the table; so does this file.
* Solver limits and solver selections commented out.
* Instances, selected with --run (default 2):
*   run=2  starting point run2 of the table iptx
*   run=3  starting point run3 of the table iptx
*   run=4  starting point run4 of the table iptx
*   run=5  starting point run5 of the table iptx
*   run=6  starting point run6 of the table iptx
$if not set run $set run 2
$ifE (%run%<2)or(%run%>6) $abort --run must be between 2 and 6

*==>hs66.gms

$TITLE Hock/Schittkowski #66
$offsymxref offsymlist offuellist offuelxref
$inlinecom /* */

/* ******************************************************

Problem #66 from
Hock & Schittkowski: Test Examples for NLP Codes.
Lecture Notes in Economics and Mathematical Systems 187,
Springer-Verlag, Berlin - Heidelberg - New York, 1981.


min	f(x) := -.8*x1 + .2*x3

	x2 >= exp(x1)
	x3 >= exp(x2)
s.t.	0 <= x1 <= 100
	0 <= x2 <= 100
	0 <= x3 <= 10
HS reported initial point:
x = (0, 1.05, 2.9).
HS reported solution:
x = (.184126, 1.20217, 3.32732),
obj = .518163.

****************************************************** */

sets
run	/ run1 * run6 /,
J 	/ 1 * 3 /,		/* variables */
I	/ 1 * 2 /;		/* constraints */
alias (J,JJ);


parameters

includerun (run) /
run1	0
run2	01
run3	01
run4	01
run5	01
run6	01 /;
/* first run is suggested HS point */
/* run 2-6 are Geiger/Kanzow start points */

table iptx(J,run)	/* initial primal vars */
	run1	run2	run3	run4	run5	run6
1	0	0		-1	1	-1
2	1.05	1.05		-1	1	-1
3	2.9	2.9		-1	1	-1	;

table ipty(I,run)	/* initial dual vars */
	run1	run2	run3	run4	run5	run6
1		0	1	1	-1	0
2		0	1	1	-1	1	;

scalar
objval ;

positive variables
x, y, z,		/* primal variables */
u, v;			/* dual variables */
x.up = 100;
y.up = 100;
z.up = 10;

equations
dx,			/* derivative of Lagrangian wrt x */
dy, dz,
du, dv;

dx ..	-.8 	+ u * exp(x) 	=g= 0;
dy ..	0	- u + v * exp(y) =g= 0;
dz ..	.2	- v		=e= 0;

du ..	y - exp(x) =g= 0;
dv ..	z - exp(y) =g= 0;

model hs66	/ dx.x, dy.y, dz.z, du.u, dv.v /;
* option mcp = path;
* [testing repository: commented out, a solver selection or option file]
* hs66.optfile = 1;

option limrow = 0;
option limcol = 0;
* [testing repository: commented out, a solver limit]
* option iterlim = 1000;
* option reslim = 60;

* [testing repository: commented out, a solver limit]
* option domlim = 100;

file out /hs66.out/;
put out;
put "HS #66 " /;

loop (run$sameas(run,'run%run%'),
	x.l = iptx("1",run);
	y.l = iptx("2",run);
	z.l = iptx("3",run);
	u.l = ipty("1",run);
	v.l = ipty("1",run);

	solve hs66 using mcp;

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
	objval = -.8*x.l + .2*z.l;

	put " Objective value: ", objval:15:8 //;
);

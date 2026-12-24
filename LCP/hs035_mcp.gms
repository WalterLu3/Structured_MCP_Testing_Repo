*! title: Hock/Schittkowski #35
*! source: MCPLIB, misc/hs35
*! reference: Dirkse and Ferris, Optimization Methods and Software 5 (1995) 319-345
* Testing repository version of mcplib2/misc/hs35.gms from MCPLIB (Dirkse and Ferris 1995; Michael Ferris's master copy, December 2026).
* Source: the reference in the comments below.
* Named hs035_mcp in the repository (MCPLIB: hs35): the KKT conditions of Hock and Schittkowski's
* problem 35, written out as an MCP. EMP/hs035 is the NLP, with its KKT conditions formed by EMP.
* The loop over the starting points now solves the one selected by --run.
* The NLP solved afterwards for comparison is commented out.
* Solver limits and solver selections commented out.
* Instances, selected with --run (default 1):
*   run=1  starting point run1 of the table iptx
$if not set run $set run 1
$ifE (%run%<1)or(%run%>1) $abort --run must be between 1 and 1

*==>hs35.gms

$TITLE Hock/Schittkowski #35
$offsymxref offsymlist offuellist offuelxref
$inlinecom /* */

/* ******************************************************

Problem #35 (Beale's Problem) from
Hock & Schittkowski: Test Examples for NLP Codes.
Lecture Notes in Economics and Mathematical Systems 187,
Springer-Verlag, Berlin - Heidelberg - New York, 1981.


min	f(x) := 2*x1^2 + 2*x2^2 + x3^2 + 2*x1*x2 + 2*x1*x3
		- 8*x1 - 6*x2 - 4*x3 + 9

	3 - x1 - x2 - 2*x3 >= 0
s.t.	x >= 0

HS reported initial point:
x = (.5, .5, .5).
HS reported solution:
x = (4/3, 7/9, 4/9),
obj = 1/9.

****************************************************** */

sets
run	/ run1 * run6 /,
J 	/ 1 * 3 /,		/* variables */
I	/ 1 * 1 /;		/* constraints */

parameter
includerun (run) /
run1	01
run2	0
run3	0
run4	0
run5	0
run6	0 /;
/* first run is suggested HS point */
/* run 2-6 are Geiger/Kanzow start points */

table iptx(J,run)	/* initial primal vars */
	run1	run2	run3	run4	run5	run6
1	0.5	0.5	10	100	100	-1
2	0.5	0.5	10	100	10	-10
3	0.5	0.5	10	100	1	-100	;

table ipty(I,run)	/* initial dual vars */
	run1	run2	run3	run4	run5	run6
1	1	1	10	100	0	-1000	;

scalar
objval ;

positive variables
x, y, z,		/* primal variables */
u;			/* dual variable */

equations
dx,			/* derivative of Lagrangian wrt x */
dy, dz,
du;

dx ..	4*x + 2*y + 2*z - 8
	+ u =g= 0;
dy ..	4*y + 2*x - 6
	+ u =g= 0;
dz ..	2*z + 2*x - 4
	+ 2*u =g= 0;

du ..	3 =g= x + y + 2*z;

model hs35	/ dx.x, dy.y, dz.z, du.u /;
* option mcp = path;
* [testing repository: commented out, a solver selection or option file]
* hs35.optfile = 1;

option limrow = 0;
option limcol = 0;
* [testing repository: commented out, a solver limit]
* option iterlim = 1000;
* option reslim = 60;

* [testing repository: commented out, a solver limit]
* option domlim = 100;

file out /hs35.out/;
put out;
put "HS #35 " /;

loop (run$sameas(run,'run%run%'),
	x.l = iptx("1",run);
	y.l = iptx("2",run);
	z.l = iptx("3",run);
	u.l = ipty("1",run);

	solve hs35 using mcp;

	put "Run ", ord(run):2:0 /;
	put "       primals"/;
	put " --------------"/;
	put x.l:15:8 /;
	put y.l:15:8 /;
	put z.l:15:8 /;
	put "       duals"/;
	put " --------------"/;
	put u.l:15:8 /;

	objval = 2*x.l*x.l + 2*y.l*y.l + z.l*z.l
		+ 2*x.l*y.l + 2*x.l*z.l
		- 8*x.l - 6*y.l - 4*z.l + 9;

	put " Objective value: ", objval:15:8 //;
);
* [testing repository: commented out, another formulation solved for comparison]

* variables obj;
* equations cost,
* 	  cons2;

* cost.. obj =e= 2*x*x + 2*y*y + z*z + 2*x*y + 2*x*z - 8*x -6*y - 4*z + 9;
* cons2.. 3 =g= x + y + 2*z;

* model nonlin /cost,cons2/;

* loop  (run,
* 	if (includerun(run),
* 	x.l = iptx("1",run);
* 	y.l = iptx("2",run);
* 	z.l = iptx("3",run);

* 	solve nonlin using nlp minimizing obj;
*         );
* );


*! title: Hock/Schittkowski #34
*! source: MCPLIB, misc/hs34
*! reference: Dirkse and Ferris, Optimization Methods and Software 5 (1995) 319-345
* Testing repository version of mcplib2/misc/hs34.gms from MCPLIB (Dirkse and Ferris 1995; Michael Ferris's master copy, December 2026).
* Source: the reference in the comments below.
* Named hs034_mcp in the repository (MCPLIB: hs34): the KKT conditions of Hock and Schittkowski's
* problem 34, written out as an MCP. EMP/hs034 is the NLP, with its KKT conditions formed by EMP.
* The loop over the starting points now solves the one selected by --run.
* The NLP solved afterwards for comparison is commented out.
* Solver limits and solver selections commented out.
* Instances, selected with --run (default 1):
*   run=1  starting point run1 of the table iptx
$if not set run $set run 1
$ifE (%run%<1)or(%run%>1) $abort --run must be between 1 and 1

*==>hs34.gms

$TITLE Hock/Schittkowski #34
$offsymxref offsymlist offuellist offuelxref
$inlinecom /* */

/* ******************************************************

Problem #34 from
Hock & Schittkowski: Test Examples for NLP Codes.
Lecture Notes in Economics and Mathematical Systems 187,
Springer-Verlag, Berlin - Heidelberg - New York, 1981.


min	f(x) := -x1

	x2 >= exp(x1)
	x3 >= exp(x2)
s.t.	0 <= x1 <= 100
	0 <= x2 <= 100
	0 <= x3 <= 10
HS reported initial point:
x = (0, 1.05, 2.9).
HS reported solution:
x = (ln(ln(10), ln(10), 10).

****************************************************** */

sets
run	/ run1 * run6 /,
J 	/ 1 * 3 /,		/* variables */
I	/ 1 * 2 /;		/* constraints */
alias (J,JJ);


parameters

includerun (run) /
run1	01
run2	0 
run3	0 
run4	0 
run5	0 
run6	0  /;
/* first run is suggested HS point */
/* run 2-6 are Geiger/Kanzow start points */

table iptx(J,run)	/* initial primal vars */
	run1	run2	run3	run4	run5	run6
1	0	1	2	1	-1	1
2	1.05	1	2	1	-1	1
3	2.9	1	2	1	-1	1	;

table ipty(I,run)	/* initial dual vars */
	run1	run2	run3	run4	run5	run6
1		1	2		1	-10
2		1	2		1	-10	;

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

dx ..	-1 + u * exp(x) =g= 0;
dy ..	-u + v * exp(y) =g= 0;
dz ..	-v		=e= 0;

du ..	y - exp(x) =g= 0;
dv ..	z - exp(y) =g= 0;

model hs34	/ dx.x, dy.y, dz.z, du.u, dv.v /;
* option mcp = path;
* [testing repository: commented out, a solver selection or option file]
* hs34.optfile = 1;

option limrow = 0;
option limcol = 0;
* [testing repository: commented out, a solver limit]
* option iterlim = 1000;
* option reslim = 60;

* [testing repository: commented out, a solver limit]
* option domlim = 100;

file out /hs34.out/;
put out;
put "HS #34 " /;

loop (run$sameas(run,'run%run%'),
	x.l = iptx("1",run);
	y.l = iptx("2",run);
	z.l = iptx("3",run);
	u.l = ipty("1",run);
	v.l = ipty("1",run);

	solve hs34 using mcp;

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
	objval = -x.l;

	put " Objective value: ", objval:15:8 //;
);
* [testing repository: commented out, another formulation solved for comparison]

* variables obj;
* equations cost,
* 	  cons1,
* 	  cons2;

* cost.. obj =e= -x;
* cons1.. y =g= exp(x);
* cons2.. z =g= exp(y);

* model nonlin /cost,cons1,cons2/;

* loop  (run,
* 	if (includerun(run),
* 	x.l = iptx("1",run);
* 	y.l = iptx("2",run);
* 	z.l = iptx("3",run);

* 	solve nonlin using nlp minimizing obj;
*         );
* );


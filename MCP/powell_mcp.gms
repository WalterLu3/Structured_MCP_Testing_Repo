*! title: Powell's nonlinear program, MCP form
*! source: MCPLIB, powell_mcp
*! reference: Dirkse and Ferris, Optimization Methods and Software 5 (1995) 319-345
*! tags: nonlinear-equations
* Testing repository version of powell_mcp.gms from MCPLIB (Dirkse and Ferris 1995; Michael Ferris's master copy, December 2026).
* Source: the reference in the comments below.
* The loop over the starting points now solves the one selected by --run.
* Solver limits commented out.
* Instances, selected with --run (default 1):
*   run=1  starting point run1 of the table ipt
*   run=2  starting point run2 of the table ipt
*   run=3  starting point run3 of the table ipt
*   run=4  starting point run4 of the table ipt
*   run=5  starting point run5 of the table ipt
*   run=6  starting point run6 of the table ipt
$if not set run $set run 1
$ifE (%run%<1)or(%run%>6) $abort --run must be between 1 and 6

*==>powell_mcp.gms

$TITLE Powell's nonlinear program, MCP form
$offsymxref offsymlist offuellist offuelxref
$inlinecom /* */

/* *************************************************

Reference: M.J.D. Powell, "A Method for Nonlinear Constraints in
Minimization Problems", Optimization (London) (R. Fletcher, ed.)
Academic Press, 1969, pp. 238-298.

Powell gives the following problem:

min	f(x) := exp (x1 x2 x3 x4 x5)

	h1(x) := <x,x> - 10 = 0
s.t.	h2(x) := x2 x3 - 5 x4 x5 = 0
	h3(x) := x1**3 + x2**3 + 1 = 0

Powell's reported solution:
x = (-1.7172, 1.5957, 1.8272, -.7636, -.7637)
(correct to 3 sig figs)

By relaxing the first constraint to <x,x> >= 10,
and taking the KKT conditions,
we get a (better) MCP formulation of the NCP
solved by Harker and Xiao.

However, the above relaxation of the first constraint 
does not yield an optimal solution to the original problem:
the objective function decreases to zero, as the norm of x 
increases without bound for a set of otherwise feasible points.

In the MCP formulation, the senses of the inequalities
h[i] are controlled by the bounds on u[i]:
	if ui free, hi = 0;
	if ui >= 0, hi <= 0;
	if ui <= 0, hi >= 0;
	if ui = 0, hi free (no constraint)

************************************************* */

sets
run	/ run1 * run6 /,
J 	/ 1 * 5 /;
alias (I,J);

/* ipt(I,run6) is an approximate solution */
/* run5 is just for kicks */

table ipt(I,run)	/* initial points */
	run1	run2	run3	run4	run5	run6
1	-2	-3	-10	-5	-1	-1.7172
2	2	3	10	5	1	1.596
3	2	3	10	5	1	1.8272
4	-1	-1	-1	-1	-1	+.7636
5	-1	-1	-1	-1	-1	+.7636	;

parameter includerun (run) /
run1    01
run2    01
run3    01
run4    01
run5    01
run6    01
	/;

scalar
xnorm / 10 /,
objval;

variables
	x(I),	/* original problem variables */
	u1,	/* u are the dual vars */
	u2,
	u3;
/* u1.up = 0; */
/* u1.lo = 0; */

equations
	delx(I),
	negh1,	/* negatives of three constraint functions */
	negh2,
	negh3;

delx(I)..
	exp(prod(J, x(J)))
	*  prod(J$(ord(I) ne ord(J)), x(J))	/* delf (wrt x) */

	+ u1*2*x(I)				/* u1 * delh1 */

	+( u3 *3*power(x("1"),2) )$(ord(I) = 1)

	+( u2*x("3") + u3*3*power(x("2"),2) )$(ord(I) = 2)

	+( u2 * x("2") ) $(ord(I) = 3)

	+( u2 * (-5)*x("5") )$(ord(I) = 4)

	+( u2 * (-5)*x("4") )$(ord(I) = 5)

	=e= 0;

negh1..	0 =e= sum (J, power(x(J), 2) ) - xnorm;

negh2..	0 =e= x("2")*x("3") - 5*x("4")*x("5");
	
negh3..	0 =e= power(x("1"), 3) + power(x("2"), 3) + 1;


model powell / delx.x, negh1.u1, negh2.u2, negh3.u3 /;

option limrow = 0;
option limcol = 0;
* [testing repository: commented out, a solver limit]
* option iterlim = 1000;
* option reslim = 120;

file out /powell_mcp.out/;
put out;

loop (run$sameas(run,'run%run%'),
	x.l(I) = ipt(I,run);
	u1.l = 1;  u2.l = 1;  u3.l = 1;
	solve powell using mcp;
	put "Run ", ord(run):2:0 /;
	put "       x"/;
	put " --------------"/;
	loop (I,
		put x.l(I):15:8 /;
	);
	put "       u"/;
	put " --------------"/;
	put u1.l:15:8 /;
	put u2.l:15:8 /;
	put u3.l:15:8 /;
	objval = exp( prod(I, x.l(I)) );
	put " Objective value: ", objval:15:8 //;
);

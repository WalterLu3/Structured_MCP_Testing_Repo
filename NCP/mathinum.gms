*! title: Mathiesen's Walrasian equilibrium model
*! source: MCPLIB, mathinum
*! reference: Dirkse and Ferris, Optimization Methods and Software 5 (1995) 319-345
*! tags: fixed-vars
* Testing repository version of mathinum.gms from MCPLIB (Dirkse and Ferris 1995; Michael Ferris's master copy, December 2026).
* Source: the reference in the comments below.
* The loop over the starting points now solves the one selected by --run.
* Solver limits commented out.
* Instances, selected with --run (default 1):
*   run=1  starting point run1 of the table of starting points
*   run=2  starting point run2 of the table of starting points
*   run=3  starting point run3 of the table of starting points
*   run=4  starting point run4 of the table of starting points
*   run=5  starting point run5 of the table of starting points
*   run=6  starting point run6 of the table of starting points
$if not set run $set run 1
$ifE (%run%<1)or(%run%>6) $abort --run must be between 1 and 6

*==>mathiesen.gms

$TITLE Mathiesen's Walrasian equilibrium model
$offsymxref offsymlist offuellist offuelxref
$inlinecom /* */

/* *************************************************

This 4-variable problem comes from L. Mathiesen.
Reference: Mathematical Programming 37(1987) 1 - 18,
"An algorithm based on a sequence of LCP's applied to a Walrasian
equilibrium model: an example".

This is a Walrasian model, with 3 commodities, 1 consumer,
and 1 sector of production (activity).

The optimal commidity prices p(COM) in this model are determined
only up to a positive factor.  The price system can be normalized
by fixing a numeraire or by fixing the sum of the prices.  In this
model, we take the former approach of fixing a numeraire.
If no normalization of the price system is desired, comment
out the line fx-ing the numeraire price.

The starting points we use are found in Harker & Xiao's B-diff paper.

************************************************* */

sets
run     / run1 * run6 /,
COM     / 1 * 3 /,	/* commodities */
CNR     / 1 /,		/* consumers */
S       / 1 /;		/* production sectors or activities */

alias (COM,CCOM);

parameters
includerun (run) /
run1	01
run2	01
run3	01
run4	01
run5	01
run6	01
	/,
/*	first four init pts are from Harker & Xiao's paper
	run5 is a solution (the prices are determined only relative to
	each other) */ 

e(COM, CNR),	/* consumer's initial commodity endowments */
b(COM), 	/* cumulative endowments */
act(COM,S),	/* A unit level of activity S produces
		   act(COM,S) units of commodity com */
a(COM,CNR);	/* budget share parameter; the consumer j
		   uses a[i,j]/sum(i,a[i,j]) of her budget to
		   purchase good i. */

table e(COM,CNR)
	1
1	0
2	5
3	3	;

b(COM) = sum(CNR,e(COM,CNR));

table act(COM,S)
	1
1	1
2	-1
3	-1	;

scalar
alpha	/ 0.9 /,
epsilon	/ 0.001 /;

a("1","1") = alpha;
a("2","1") = 1 - alpha;
a("3","1") = 0;

table iprod(S,run)
	run1	run2	run3	run4	run5	run6
1	2.5	3.5	2.5	3.5	3.	4.5

table iprice(COM,run)
	run1	run2	run3	run4	run5	run6
1	5.5	4.5	1.5	6.5	.6	11
2	1.5	0.5	1.5	0.5	.1	0.5
3	4.5	4	3.5	5.5	.5	0.5 ;

positive variables
	y(S),		/* activity level (level of production) */
	p(COM);		/* commodity price */


equations
	profit(S),	/* (opposite of) profit for activity */
	supply(COM);	/* excess supply */


profit(S)..	0 =g= sum (COM, p(COM) * act(COM,S));

supply(COM)..	b(COM) + sum(S, act(COM,S)*y(S)) =g=
		sum(CNR,
		( ( a(COM,CNR) * sum(CCOM, e(CCOM,CNR)*p(CCOM)) )
		   / p(COM) ) $(a(COM,CNR) gt 0)
		);

* p.lo("1") = epsilon;
* p.lo("2") = epsilon;

model mathiesen / profit.y, supply.p /;
option real1 = 5;

option limrow = 0;
option limcol = 0;
* [testing repository: commented out, a solver limit]
* option iterlim = 1000;
* option reslim = 120;

* [testing repository: commented out, a solver limit]
* option domlim = 100;

loop (run$sameas(run,'run%run%'),
	y.l(S) = iprod(S,run);
	p.l(COM) = iprice(COM,run);
*	p.fx("3") = max (1e-0, p.l("3"));
	p.fx("3") = 3;
	solve mathiesen using mcp;
);

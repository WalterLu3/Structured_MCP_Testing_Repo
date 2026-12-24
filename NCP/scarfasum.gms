*! title: Scarf's model with 6 commodities and 8 activities, fixed sum of prices
*! source: MCPLIB, scarfasum
*! reference: Dirkse and Ferris, Optimization Methods and Software 5 (1995) 319-345
* Testing repository version of scarfasum.gms from MCPLIB (Dirkse and Ferris 1995; Michael Ferris's master copy, December 2026).
* Source: the reference in the comments below.
* The data file scarfa.dat is folded in.
* The loop over the starting points now solves the one selected by --run.
* Solver limits commented out.
* Instances, selected with --run (default 1):
*   run=1  starting point run1 of the table of starting points
*   run=2  starting point run2 of the table of starting points
*   run=3  starting point run3 of the table of starting points
*   run=4  starting point run4 of the table of starting points
$if not set run $set run 1
$ifE (%run%<1)or(%run%>4) $abort --run must be between 1 and 4

*==>scarfasum.gms
$offsymxref offsymlist offuellist offuelxref
$title: Scarf's activity analysis example
$inlinecom /* */

/* ---------------------------------------------------------------

Reference: H. Scarf, The Computation of Economic Equilibria", (Yale
University Press, New Haven, Connecticut, 1973).

This is a Walrasian model, with 6 commodities, 6 consumers,
and 8 sectors of production (activities).  It is the first and
smaller of the two described by Scarf in Chapter 5.3 of the
above reference.

The optimal commidity prices p(COM) in this model are determined
only up to a positive factor.  The price system can be normalized
by fixing a numeraire or by fixing the sum of the prices.  In this
model, we take the latter approach.

--------------------------------------------------------------- */

sets
run	/ run1 * run4 /,
COM	/ capeop, capbop, skillab, unsklab, nondurbl, durable/,
/* commodities */
outcom(COM)	/ capeop /,	/* commodity to subst for */
incom(COM),
CNR	/ 1 * 5 /,		/* consumers */
S	/ d1, d2, n1, n2, n3, cd, c1, c2 /;
/* production sectors or activities */

alias (COM,CCOM);

incom(com) = yes$(not outcom(com));

parameters
esub (CNR),	/* Elasticities of substitution in demand */
d(COM,CNR),	/* demand shares */
alpha(COM,CNR),	/* Normalized demand function share parameters */
act(COM,S),	/* Activity analysis (input/output) matrix */
e(COM,CNR),	/* Consumer's initial commodity endowments */
includerun (run) /
run1	01
run2	01
run3	01
run4	01
	/;
/* first two init pts are from Harker & Xiao's paper
   run3 corresponds to a run described by Pang/Gabriel
   run4 is a solution */
* --- begin scarfa.dat (folded in from the MCPLIB data file)
/* data for Walrasian equilibrium problem found in Scarf's
   book, Comp. of Economic Equilibria.  First (smaller) problem
   of Section 5.3
*/
parameters
esub (CNR) /	/* Elasticities of substitution in demand */
1	1.2,
2	1.6,
3	0.8,
4	0.5,
5	0.6
	/;

table e(COM,CNR)  Commodity endowments 
		1	2	3	4	5
capeop
capbop		3	0.1	2	1	6
skillab		5	0.1	6	0.1	0.1
unsklab		0.1	7	0.1	8	0.5
nondurbl
durable		1	2	1.5	1	2	;

table D(COM,CNR)	/* Reference demands */
		1	2	3	4	5
capeop		4	.4	2	5	3
capbop
skillab		.2		.5
unsklab			.6		.2	.2
nondurbl	2	4	2	5	4
durable		3.2	1	1.5	4.5	2	;

table data(*,COM,S)  determines activity analysis matrix

			d1	d2	n1	n2	n3

output.capeop		4.0	4.0	1.6	1.6	1.6
input .capbop		5.3	5.0	2.0	2.0	2.0
input .skillab		2.0	1.0	2.0	4.0	1.0
input .unsklab		1.0	6.0	3.0	1.0	8.0
output.nondurbl				6.0	8.0	7.0
output.durable		4.0	3.5

	+		cd	c1	c2

output.capeop		0.9	7.0	8.0
input .capbop		1.0	4.0	5.0
input .skillab			3.0	2.0
input .unsklab			1.0	8.0 ;
* --- end scarfa.dat
act(COM,S) = data("output",COM,S) - data("input",COM,S);
alpha(COM,CNR) = D(COM,CNR) / sum(CCOM, D(CCOM,CNR));
* the use of alpha instead of d in the function supply(COM)
* does not change things in the first part, since the sum term in
* alpha cancels; it is useful in the second part of supply.
* The original problem doesn't use the alpha.

table iprice (COM,run)
	        run1    run2	run3	run4
capeop		.2	.1	1	1
capbop		.2	.1	1	1.14
skillab		.2	.1	1	.731
unsklab		.1	.1	1	.249
nondurbl	.1	.1	1	.481
durable		.2	.2	1	.938

table iprod (S, run)
		run1	run2	run3	run4
d1		.5	.5	0.4	.463
d2				1	
n1		4	4		3.939
n2				3	.006
n3					
cd					
c1		.4	.4	1	.438
c2					  ;

scalars
psum,		/* price sum, fixed to sum(com,p.l(com)) */
eps1	/ 1.0e-5 /;

positive variables
p(COM),		/* commodity prices */
y(S),		/* levels of production */
u;		/* dual to pricesum constraint */

equations
supply(COM),	/* excess supply of commodities */
profit(S),	/* (opposite of) profit for activity */
pricesum;	/* constraint on sum of prices */

supply(COM)$incom(COM) ..
sum(S, act(COM,S)*Y(S))		/* production */
+ sum(CNR, E(COM,CNR))		/* initial endowment */
+ u				/* multiplier of pricesum constraint */
	 =G=
sum ( cnr$(esub(cnr) ne 1),	/* consumer demand (CES func) */
	alpha(com,cnr) * p(com)**(-esub(cnr)) *
	( (sum (incom, e(incom,cnr)*p(incom))
	   + sum (outcom, e(outcom,cnr)*(psum - sum(incom,p(incom)))) )
	/ (sum (incom, p(incom)**(1-esub(cnr)) * alpha(incom,cnr))
	   + sum (outcom, (psum - sum(incom,p(incom)))**(1-esub(cnr)) *
				alpha(outcom, cnr))
	  )
	)
    )
+ sum ( cnr$(esub(cnr) eq 1),	/* consumer demand (Cobb-Douglas func) */
	alpha(com,cnr) * 
	( sum (incom, p(incom)*e(incom,cnr)) +
	  sum (outcom, (psum-sum(incom,p(incom)))*e(outcom,cnr)) )
	 / p(com)
      );			/* consumer demand */

profit(S)..
0 =g= sum ( COM,
        ( p(COM)$incom(com) +
	  (psum - sum(incom, p(incom)))$outcom(com)
	) * act(COM,S) );

pricesum ..     psum =g= sum(incom, p(incom));


model scarf / supply.p, profit.y, pricesum.u /;
option real1 = 1;

option limrow = 0;
option limcol = 0;
* [testing repository: commented out, a solver limit]
* option iterlim = 1000;
* option reslim = 120;

*option domlim = 30;

*p.lo(com)  = 0.0001$(smax(cnr, alpha(com,cnr)) gt eps1);

loop (run$sameas(run,'run%run%'),
	p.l(COM) = iprice(COM,run);
	y.l(S) = iprod(S,run);
	u.l = 0.0;
	psum = max (1e-1, sum(COM,p.l(COM)));
	display psum;
	solve scarf using mcp;
);

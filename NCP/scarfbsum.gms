*! title: Scarf's model with 14 commodities and 26 activities, fixed sum of prices
*! source: MCPLIB, scarfbsum
*! reference: Dirkse and Ferris, Optimization Methods and Software 5 (1995) 319-345
* Testing repository version of scarfbsum.gms from MCPLIB (Dirkse and Ferris 1995; Michael Ferris's master copy, December 2026).
* Source: the reference in the comments below.
* The data file scarfb.dat is folded in.
* The loop over the starting points now solves the one selected by --run.
* Solver limits commented out.
* Instances, selected with --run (default 1):
*   run=1  starting point run1 of the table of starting points
*   run=2  starting point run2 of the table of starting points
$if not set run $set run 1
$ifE (%run%<1)or(%run%>2) $abort --run must be between 1 and 2

*==>scarfbsum.gms
$offsymxref offsymlist offuellist offuelxref
$title: Scarf's activity analysis example
$inlinecom /* */

/* ---------------------------------------------------------------

Reference: H. Scarf, The Computation of Economic Equilibria", (Yale
University Press, New Haven, Connecticut, 1973).

This is a Walrasian model, with 14 commodities, 4 consumers,
and 26 sectors of production (activities).  It is the second and
larger of the two described by Scarf in Chapter 5.3 of the
above reference.

The optimal commidity prices p(COM) in this model are determined
only up to a positive factor.  The price system can be normalized
by fixing a numeraire or by fixing the sum of the prices.  In this
model, we take the latter approach.

--------------------------------------------------------------- */

sets
run	/ run1 * run3 /,

COM		/* commodities */
/ agri,
food,
textile,
hserv,		/* housing services and heating */
fun,		/* entertainment */
houseop,	/* housing, end of period */
capeop,		/* other capital, eop */
steel,
coal,
wood,
housbop,	/* housing, beginning of period */
capbop,		/* other capital, bop */
labor,
forex /,	/* foreign exchange */

outcom(COM)	/ capbop /,	/* commodity to subst for */
incom(COM),
CNR	/ 1 * 4 /,	/* consumers */
S	/ 1 * 26 /;	/* production sectors or activities */

alias (COM,CCOM);

incom(com) = yes$(not outcom(com));

parameters
esub (CNR),	/* Elasticities of substitution in demand */
alpha(COM,CNR),	/* demand function share parameters */
act(COM,S),	/* Activity analysis (input/output) matrix */
e(COM,CNR),	/* Consumer's initial commodity endowments */
includerun (run) /
run1	01
run2	01
run3	0
* the third start point seems to generate an execution error in the constraints
	/;
/* first two init pts are from Harker & Xiao's paper */
* --- begin scarfb.dat (folded in from the MCPLIB data file)
/* data for Walrasian equilibrium problem found in Scarf's
   book, Comp. of Economic Equilibria.  Second (larger) problem
   of Section 5.3
*/

esub (CNR) = 1;		/* Unit elastic demands imply CES demand function */

/* initially, only housing, capital, and labor available */
table e(COM,CNR) 	/* Commodity endowments */
		1	2	3	4
housbop		20	4		8
capbop		30	20		75
labor		6	8	10	6	;

/* only the first 7 of the 14 commodities are demanded by consumers */
table alpha(COM,CNR)	/* demand function share parameters */
		1	2	3	4
agri		.1	.2	.3	.1
food		.2	.2	.2	.2
textile		.1	.1	.3	.1
hserv		.1	.1	.1	.1
fun		.1	.1	.1	.1
houseop		.3	.1		.1
capeop		.1	.2		.3	;


table act(COM,S)  	/* activity analysis matrix */

	1	2	3	4	5	6	7	8	9
agri	5	-3.5	-.1		-.7	
food	-.9	5	-.1		-.8
textile	-.2	-.5	2	-.1	-.1	-.8	-.4	-.1	-.1
hserv	-1	-2	-2	2	-2	-.4	-1.8	-1.6	-.8
fun					4
houseop				.32		.8
capeop	.4	1.3	1.2			1.1	6	1.8	1.2
steel	-.2	-.4	-.2	-.1		-1	-2	2	-.5
coal	-1	-.1	-.1	-1			-.2	-1	2
wood	-.5	-.4	-.3	-.3		-3	-.2	-.2	-.5
housbop				-.4
capbop	-.5	-1.5	-1.5	-.1	-.1	-1.5	-2.5	-2.5	-1.5
labor	-.4	-.2	-.2	-.02	-.4	-.3	-.1	-.1	-.4
forex


 +	10	11	12	13	14	15	16	17	18
agri				1					
food					1				
textile	-.1					1
hserv	-.2			-.4	-.2	-.2	-.4	-.4	-.4
fun				
houseop			.36	
capeop	.4	.9					1
steel	-.2							1
coal	-.2								1
wood	1			
housbop			-.4	
capbop	-.5	-1		-.2	-.1	-.1	-.2	-.2	-.2
labor	-.4			-.04	-.02	-.02	-.04	-.04	-.04
forex				-.5	-.4	-.8	-1.2	-.6	-.7


  +		19	20	21	22	23	24	25	26
agri			-1
food				-1
textile					-1
hserv		-.4	-.4	-.2	-.2	-.4	-.4	-.4	-.4
fun
houseop
capeop						-1
steel							-1
coal								-1
wood		1							-1
housbop
capbop		-.2	-.2	-.1	-.1	-.2	-.2	-.2	-.2
labor		-.04	-.04	-.02	-.02	-.04	-.04	-.04	-.04
forex		-.4	.5	.4	.8	1.2	.6	.7	.4   ;
* --- end scarfb.dat
/* ensure each consumer's demand share parameters sum to 1 */
loop (CNR,
	abort $ (abs (sum (COM, alpha(COM,CNR)) - 1) gt 1e-5)
	"Error in demand share parameters for consumer ", CNR;
);

parameter
iprice(COM,run),
iprod(S, run);
/* iprice(COM,"run1") = 1 / card(COM); */
iprice(COM,"run1") = 1;
iprod(S,"run1") = 1;
iprice(COM,"run2") = 1 / card(COM);
iprod(S,"run2") = 0;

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

option limrow = 0;
option limcol = 0;
* [testing repository: commented out, a solver limit]
* option iterlim = 5000;
* option reslim = 120;
*p.lo(com)  = 0.0001$(smax(cnr, alpha(com,cnr)) gt eps1);

loop (run$sameas(run,'run%run%'),
	p.l(COM) = iprice(COM,run);
	y.l(S) = iprod(S,run);
	psum = max (1e-1, sum(COM,p.l(COM)));
	display psum;
	u.l = 0;
	solve scarf using mcp;
);

*! title: An LP as complementarity problem
*! source: MCPLIB, misc/lp
*! reference: Dirkse and Ferris, Optimization Methods and Software 5 (1995) 319-345
* Testing repository version of mcplib2/misc/lp.gms from MCPLIB (Dirkse and Ferris 1995; Michael Ferris's master copy, December 2026).
* Source: not recorded in the MCPLIB file.
* MCPLIB mcplib2/misc/dirkse_lp.gms (this model from x = 1, u = 1; its comments trace the
* problem from Pang to Ferris to Dirkse) is run=2.
* The LP solved afterwards for comparison is commented out.
* Solver limits and solver selections commented out.
* Instances, selected with --run (default 1):
*   run=1  from the default levels (0)
*   run=2  x = 1, u = 1 (MCPLIB dirkse_lp.gms)
$if not set run $set run 1
$ifE (%run%<1)or(%run%>2) $abort --run must be between 1 and 2
$TITLE An LP as complementarity problem
$offsymxref offsymlist offuellist offuelxref

$ontext

In this problem, we solve the following LP:

	min  c'x

	  s.t.	Ax = b
		 x >= 0


We have a solution to the above LP
if and only if there exist an x and u satisfying the LCP:

find x, u s.t.:	x >= 0,

	/ 0  A' \ / x \  >=  -c
	\ -A 0  / \ u /   =  -b

$offtext

SETS 	K cons / 1 * 3/,
	J vars / 1 * 7/ ;

alias (I,J);

PARAMETERS 	C(J)	cost vector
		A(K,J)	constraint matrix
		B(K)	rhs coefficients	;


PARAMETERS 	C(J)	cost vector /
1	0
2	0
3	0
4	-1.0
5	7 
6	1
7	2 /
		
		B(K)	rhs coefficients /
1	1
2	0
3	0 /	;

table A(K,J)
	1	2	3	4	5	6	7
1	1			1	1	1	1
2		1		0.5	-5.5	-2.5	9
3			1 	0.5	-1.5	-0.5	1;

POSITIVE VARIABLES	x(J) 	primal variables;
VARIABLES		u(K)	dual variables ;


EQUATIONS 	ps(J)
		ds(K);

ps(I) .. 
	sum(K,A(K,I)*u(K)) + C(I) =G= 0.0 ;

ds(K) ..
	b(K) =e= sum(J,A(K,J)*x(J)) ;


MODEL lcp / ps.x, ds.u /;
* [testing repository: commented out, a solver selection or option file]
* lcp.optfile=1;
* [testing repository: commented out, a solver limit]
* lcp.iterlim=10;

* [testing repository: commented out, a solver selection or option file]
* option mcp=path;

option limrow=0, limcol=0;

$ifThen %run% == 2
* the starting point of MCPLIB mcplib2/misc/dirkse_lp.gms
x.l(J) = 1;
u.l(K) = 1;
$endIf
solve lcp using mcp;
* [testing repository: commented out, another formulation solved for comparison]

* equations cost;
* variables obj;

* cost..
* 	obj =e= sum(I,C(I)*x(I)) ;

* MODEL lp /ds, cost /;
* solve lp minimizing obj using LP;

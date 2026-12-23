*! title: A QP as complementarity problem
*! source: MCPLIB, misc/qp
*! reference: Dirkse and Ferris, Optimization Methods and Software 5 (1995) 319-345
* Testing repository version of mcplib2/misc/qp.gms from MCPLIB (Dirkse and Ferris 1995; Michael Ferris's master copy, December 2026).
* Source: not recorded in the MCPLIB file.
* The data file qp.dat is folded in.
* Named qp_mcplib2 in the repository: MCPLIB's top-level qp.gms (PR #16) is a different QP.
* Solver limits and solver selections commented out.
$TITLE A QP as complementarity problem
$offsymxref offsymlist offuellist offuelxref
$inlinecom /* */

/* ****************************************
In this problem, we solve the following QP:

	min  1/2 x'Qx  +  c'x

	  s.t.	Ax <= b
		 x >= 0


If Q is PSD, then we have a solution to the above QP
if and only if there exist an x and u satisfying the LCP:

find x, u s.t.:	x, u >= 0,

	/ Q  A' \ / x \  >=  -c
	\ -A    / \ u /  >=  -b

**************************************** */


SETS 	K cons / 1 * 4/,
	J vars / 1 * 5/ ;

alias (I,J);

PARAMETERS 	Q(I,J)	constraint matrix
		C(J)	cost vector
		A(K,J)	constraint matrix
		B(K)	rhs coefficients	;
* --- begin qp.dat (folded in from the MCPLIB data file)
PARAMETERS 	C(J)	cost vector /
1	-2
2	2
3	1
4	-5.0
5	1 /
		
		B(K)	rhs coefficients /
1	1
2	1
3	1
4	2 /	;

table Q(I,J)
	1	2	3	4	5
1	2	-1
2	-1	3	-1
3		-1	3	-1
4			-1	3	-1
5				-1	2	;

table A(K,J)
	1	2	3	4	5
1	1
2		1
3			1
4				1	1	;
* --- end qp.dat
POSITIVE VARIABLES	x(J) 	primal variables
			u(K)	dual variables ;


EQUATIONS 	ps(J)
		ds(K);

ps(I) .. 
	sum(J,Q(I,J)*x(J)) + sum(K,A(K,I)*u(K)) + C(I) =G= 0.0 ;

ds(K) ..
	b(K) =g= sum(J,A(K,J)*x(J)) ;


MODEL qp / ps.x, ds.u /;
* [testing repository: commented out, a solver selection or option file]
* qp.optfile=1;
* [testing repository: commented out, a solver limit]
* qp.iterlim=10;

option limrow=0, limcol=0;
* [testing repository: commented out, a solver limit]
* qp.iterlim=10;

solve qp using mcp;

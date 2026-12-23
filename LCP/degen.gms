*! title: Small degenerate LCP
*! source: MCPLIB, degen
*! reference: Dirkse and Ferris, Optimization Methods and Software 5 (1995) 319-345
* Testing repository version of degen.gms from MCPLIB (Dirkse and Ferris 1995; Michael Ferris's master copy, December 2026).
* Source: not recorded in the MCPLIB file.
* Unchanged apart from this header.
$TITLE Small degenerate LCP
$offsymxref offsymlist offuellist offuelxref

SETS	J vars / 1 * 2/ ;

alias (I,J);

PARAMETERS 	M(I,J)	constraint matrix /
1.1	1.
1.2	1.
2.1	1. 
2.2	1. 
/
		Q(J)	cost vector /
1	-1.
2	-2. /;

VARIABLES	z(J) ;

EQUATIONS 	deff(I);

deff(I) .. 
	sum(J,M(I,J)*z(J)) + Q(I) =G= 0.0 ;


MODEL lcp / deff.z /;

z.lo(J) = 0.0;
z.l(J) = 0.0;

solve lcp using mcp;

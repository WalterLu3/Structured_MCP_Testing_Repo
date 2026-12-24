*! title: Small LCP with free var difficulties
*! source: MCPLIB, badfree
*! reference: Dirkse and Ferris, Optimization Methods and Software 5 (1995) 319-345
* Testing repository version of badfree.gms from MCPLIB (Dirkse and Ferris 1995; Michael Ferris's master copy, December 2026).
* Source: not recorded in the MCPLIB file.
* Unchanged apart from this header.
$TITLE Small LCP with free var difficulties
$offsymxref offsymlist offuellist offuelxref

SETS	J vars / 1 * 5/ ;

alias (I,J);

PARAMETERS 	M(I,J)	constraint matrix /
1.1	1.
1.5     1.
2.2	1.
2.5	1.
3.3     1.
4.4     1.
5.3	1.
5.4	1. /
		Q(J)	cost vector /
1	-1.
2	-1. 
3	-0.5
4	-0.5
5	-1
/;

VARIABLES	z(J) ;

EQUATIONS 	deff(I);

deff(I) .. 
	sum(J,M(I,J)*z(J)) + Q(I) =E= 0.0 ;


MODEL lcp / deff.z /;

z.lo(J)$(ord(J) lt card(J)) = 0.0;

solve lcp using mcp;

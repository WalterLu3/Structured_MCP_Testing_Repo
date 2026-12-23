*! title: System of 10 trigonometric equations in free variables, four starting points
*! source: MCPLIB, trig
*! reference: Dirkse and Ferris, Optimization Methods and Software 5 (1995) 319-345
*! tags: nonlinear-equations
* Testing repository version of trig.gms from MCPLIB (Dirkse and Ferris 1995; Michael Ferris's master copy, December 2026).
* Source: not recorded in the MCPLIB file.
* MCPLIB temp.gms (this model from x = 1) is run=4.
* The solves are instances: the file runs as in MCPLIB up to the selected solve, skipping the solves before it, and stops after it.
* Instances, selected with --run (default 1):
*   run=1  random normal(1, 0.5), seed 1001
*   run=2  random normal(1, 1.5), continuing the stream
*   run=3  random normal(1, 3.5), continuing the stream
*   run=4  x = 1 (MCPLIB temp.gms)
$if not set run $set run 1
$ifE (%run%<1)or(%run%>4) $abort --run must be between 1 and 4
*==>TRIG.GMS
$offsymxref offsymlist offuellist offuelxref

option seed = 1001;
set I	/ 1 * 10 /;
ALIAS (I, IP);
PARAMETERS	VAL(I),	S;
		
VAL(I) = ORD(I);
S = CARD(I);

VARIABLES	X(I);

EQUATIONS	EQU(I);

EQU(I)..	SUM(IP, 
		COS(X(IP))) + VAL(I) * (1 - COS(X(I))) - SIN(X(I)) =E= S;

MODEL trig / equ /;

X.L(I) = NORMAL(1, 0.5);
$if %run% == 1 solve trig using mcp;
$if %run% == 1 $exit

X.L(I) = NORMAL(1, 1.5);
$if %run% == 2 solve trig using mcp;
$if %run% == 2 $exit

X.L(I) = NORMAL(1, 3.5);
$if %run% == 3 solve trig using mcp;
$if %run% == 3 $exit

* the starting point of MCPLIB temp.gms, which is otherwise this file:
X.L(I) = 1.0;
$if %run% == 4 solve trig using mcp;

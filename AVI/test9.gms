*! title: Modele Gs : Dynamic Cge Model
*! source: MCPLIB, public/test9
*! reference: Dirkse and Ferris, Optimization Methods and Software 5 (1995) 319-345
*! tags: linear-equations
* Testing repository version of mcplib2/public/test9.gms from MCPLIB (Dirkse and Ferris 1995; Michael Ferris's master copy, December 2026).
* Source: not recorded in the MCPLIB file.
* The MCPLIB file selects the NLP solver MINOS55, which GAMS 54.3 no longer has, so it
* does not compile there; that selection is commented out with the others.
* Solver limits, solver selections and option files commented out.
$TITLE  MODELE GS : DYNAMIC CGE MODEL

* Model options ***

* [testing repository: commented out, a solver limit]
* options iterlim=20000;
* options reslim=20000;
option SYSOUT = on;
*option nlp = PATHNLP;
* [testing repository: commented out, a solver selection or option file]
* option nlp = MINOS55;
* option MCP = path;
option solprint = off;



VARIABLES


* If you put the variable in the good order you have the good results !!!!!! *****

C
B
A


OBJ

;

EQUATIONS

     Eq_A
     EQ_B
     EQ_C

;

Eq_A..    A =E= 12;

EQ_B..    B =E= A/2;

EQ_C..    C =E= A/3;

*EQ_OBJ..  OBJ =E= 0;

MODEL TEST
/
EQ_A
EQ_B
EQ_C
*EQ_OBJ
/
;
TEST.HOLDFIXED=1;




*Solve CgeModel MAXIMIZING OBJ using NLP;
Solve TEST using MCP;


display A.l, B.l, C.L ;


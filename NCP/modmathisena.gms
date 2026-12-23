*! title: Modeified Mathiesen's 4-variable problem
*! source: MCPLIB, public/modmathisena
*! reference: Dirkse and Ferris, Optimization Methods and Software 5 (1995) 319-345
* Testing repository version of mcplib2/public/modmathisena.gms from MCPLIB (Dirkse and Ferris 1995; Michael Ferris's master copy, December 2026).
* Source: a modification of Mathiesen's 4-variable problem (the title).
* The loop over the starting points now solves the one selected by --run.
* Instances, selected with --run (default 1):
*   run=1  starting point run1 of the table initpt
*   run=2  starting point run2 of the table initpt
*   run=3  starting point run3 of the table initpt
*   run=4  starting point run4 of the table initpt
*   run=5  starting point run5 of the table initpt
$if not set run $set run 1
$ifE (%run%<1)or(%run%>5) $abort --run must be between 1 and 5
*==>modmathisen.gms

$TITLE Modeified Mathiesen's 4-variable problem
$offsymxref offsymlist offuellist offuelxref
$inlinecom /* */
$ontext
Just multiply some of the functions through to rationalize the denominator.
Then it works just fine.
$offtext

sets
run	/ run1 * run5 /,
J	/ 1 * 4 / ;
alias (J,I);

table initpt (J,run)
	run1	run2	run3	run4	run5
1	0.5	2	5	100	-5
2	0.5	2		100	-5
3	0.5	2		100	-5
4	0.5	2		100	-5 ;

parameters
includerun(run)	/
run1	01
run2	01
run3	01
run4	01
run5	01
/;


positive variables
	 x(J);

equations
	 f(I);

f(I) ..    
	(-x("2")+x("3")+x("4"))$(ord(I) eq 1)
	+ (x("1")*(x("2")+1)-(4.5*x("3")+2.7*x("4")))$(ord(I) eq 2)
	+ ((5-x("1"))*(x("3")+1)-(0.5*x("3")+0.3*x("4")))$(ord(I) eq 3)
	+ (3-x("1"))$(ord(I) eq 4) 
	=g= 0;

* infinitely many solns (lam,0,0,0) with lam \in [0,3]
model kojshin / f.x /;

loop (run$sameas(run,'run%run%'),
	x.l(J) = initpt(J,run);
	display x.l;
	solve kojshin using mcp;
);


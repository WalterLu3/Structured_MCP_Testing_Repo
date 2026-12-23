*! title: Josephy's 4-variable problem
*! source: MCPLIB, josephy
*! reference: Dirkse and Ferris, Optimization Methods and Software 5 (1995) 319-345
* Testing repository version of josephy.gms from MCPLIB (Dirkse and Ferris 1995; Michael Ferris's master copy, December 2026).
* Source: not recorded in the MCPLIB file.
* The loop over the starting points now solves the one selected by --run.
* Instances, selected with --run (default 1):
*   run=1  starting point run1 of the table initpt
*   run=2  starting point run2 of the table initpt
*   run=3  starting point run3 of the table initpt
*   run=4  starting point run4 of the table initpt
*   run=5  starting point run5 of the table initpt
*   run=6  starting point run6 of the table initpt
*   run=7  starting point run7 of the table initpt
*   run=8  starting point run8 of the table initpt
$if not set run $set run 1
$ifE (%run%<1)or(%run%>8) $abort --run must be between 1 and 8
*==>josephy.gms

$TITLE Josephy's 4-variable problem
$offsymxref offsymlist offuellist offuelxref
$inlinecom /* */

sets
run	/ run1 * run8 /,
J	/ 1 * 4 / ;
alias (J,I);

table initpt (J,run)
	run1	run2	run3	run4	run5	run6	run7	run8
1		1	100	1	1			1.25
2		1	100			1	1	
3		1	100	1		1	0	
4		1	100				1	0.5	;

parameters
includerun(run)	/
run1	01
run2	01
run3	01
run4	01
run5	01
run6	01
run7	01
run8	01
/;


positive variables
	 x(J);

equations
	 f(I);

f(I) ..    
	(3*sqr(x("1"))+2*x("1")*x("2")+2*sqr(x("2"))+x("3")+3*x("4")-6
         )$(ord(I) eq 1)
	+ (2*sqr(x("1"))+x("1")+sqr(x("2"))+3*x("3")+2*x("4")-2)$(ord(I) eq 2)
	+ (3*sqr(x("1"))+x("1")*x("2")+2*sqr(x("2"))+2*x("3")+3*x("4")-1
	   )$(ord(I) eq 3)
	+ (sqr(x("1"))+3*sqr(x("2"))+2*x("3")+3*x("4")-3)$(ord(I) eq 4) 
	=g= 0;

model kojshin / f.x /;

loop (run$sameas(run,'run%run%'),
	x.l(J) = initpt(J,run);
	solve kojshin using mcp;
);


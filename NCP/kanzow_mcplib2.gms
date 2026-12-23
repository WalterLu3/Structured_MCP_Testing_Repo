*! title: Gradient of exp of a sum of squares in 5 nonnegative variables (Kanzow)
*! source: MCPLIB, public/kanzow
*! reference: Dirkse and Ferris, Optimization Methods and Software 5 (1995) 319-345
* Testing repository version of mcplib2/public/kanzow.gms from MCPLIB (Dirkse and Ferris 1995; Michael Ferris's master copy, December 2026).
* Source: Christian Kanzow.
* Named kanzow_mcplib2 in the repository: MCPLIB's top-level kanzow.gms (PR #15) bounds x
* in [-5, 5]; here x >= 0.
* The loop over the starting points now solves the one selected by --run.
* Instances, selected with --run (default 1):
*   run=1  starting point run1 of the table of starting points
*   run=2  starting point run2 of the table of starting points
*   run=3  starting point run3 of the table of starting points
*   run=4  starting point run4 of the table of starting points
*   run=5  starting point run5 of the table of starting points
$if not set run $set run 1
$ifE (%run%<1)or(%run%>5) $abort --run must be between 1 and 5
set i /1*5/;

alias (i,j);

positive variable x(i);

equation f(i);

f(i)..
  2*(x(i) - i.ord + 2)*exp(sum(j, sqr(x(j)-j.ord + 2))) =g= 0;

model kojshin /f.x/;

sets
run	/ run1 * run5 /;

table initpt (i,run)
	run1	run2	run3	run4	run5
1	0	2	1	1	0
2	0	2	2	2	0
3	0	2	3	1	1
4	0	2	4	2	3 
5	0	2	5	1	5 
;

parameters
includerun(run)	/
run1	01
run2	01
run3	01
run4	01
run5	01
/;


* one soln (0,0,1,2,3)

loop (run$sameas(run,'run%run%'),
	x.l(J) = initpt(J,run);
	display x.l;
	solve kojshin using mcp;
);


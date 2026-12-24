*! title: One-variable quadratic NCP of Billups from three starting points
*! source: MCPLIB, billups
*! reference: Dirkse and Ferris, Optimization Methods and Software 5 (1995) 319-345
* Testing repository version of billups.gms from MCPLIB (Dirkse and Ferris 1995; Michael Ferris's master copy, December 2026).
* Source: Steve Billups (Colorado).
* The three solves from different starting points are instances.
* Instances, selected with --run (default 1):
*   run=1  x = 0
*   run=2  x = 0.01
*   run=3  x = 0.02
$if not set run $set run 1
positive variable x;
equation f;

f.. (x-1.)*(x-1.) - 1.01 =g= 0.;

model counter / f.x /;

$ifThen %run% == 1
x.l = 0.0;
solve counter using mcp;

$elseIf %run% == 2
x.l = 0.01;
solve counter using mcp;

$elseIf %run% == 3
x.l = 0.02;
solve counter using mcp;



$else
$abort --run must be between 1 and 3
$endIf

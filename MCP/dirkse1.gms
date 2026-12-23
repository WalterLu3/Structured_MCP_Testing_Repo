*! title: Two-variable square-root MCP of Dirkse, with x free or x >= 0
*! source: MCPLIB, dirkse1
*! reference: Dirkse and Ferris, Optimization Methods and Software 5 (1995) 319-345
* Testing repository version of dirkse1.gms from MCPLIB (Dirkse and Ferris 1995; Michael Ferris's master copy, December 2026).
* Source: Steve Dirkse (GAMS).
* The two solves are instances.
* Instances, selected with --run (default 1):
*   run=1  x free
*   run=2  with the bound x >= 0
$if not set run $set run 1
variable x;
positive variable u;

equation f, g;

f.. 1 - u/(2*sqrt(x)) =e= 0;
g.. sqrt(x) =g= 0;

model foo /f.x, g.u/;

$ifThen %run% == 1
x.l = 1;
u.l = 1;

solve foo using mcp;

$elseIf %run% == 2
x.l = 1;
x.lo = 0;
u.l = 1;

solve foo using mcp;

$else
$abort --run must be between 1 and 2
$endIf

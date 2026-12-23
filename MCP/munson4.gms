*! title: Two squared equations in free variables under three model statements (Munson)
*! source: MCPLIB, munson4
*! reference: Dirkse and Ferris, Optimization Methods and Software 5 (1995) 319-345
*! tags: nonlinear-equations
* Testing repository version of munson4.gms from MCPLIB (Dirkse and Ferris 1995; Michael Ferris's master copy, December 2026).
* Source: Todd Munson.
* The three model statements, for the same two equations, are the instances.
* The solves are instances: the file runs as in MCPLIB up to the selected solve, skipping the solves before it, and stops after it.
* Instances, selected with --run (default 1):
*   run=1  model m1 / f /: f matched by GAMS
*   run=2  model m2 / f, g /
*   run=3  model m3 / f.y, g.x /
$if not set run $set run 1
$ifE (%run%<1)or(%run%>3) $abort --run must be between 1 and 3

variable x,y;

equation f,g;

f.. (x - 1)*(x - 1) =e= 0;
g.. (y - 1)*(y - 1) =e= 0;

model m1 /f/;
x.l = 0.0;
$if %run% == 1 solve m1 using mcp;
$if %run% == 1 $exit

model m2 /f,g/;
x.l = 0.0;
y.l = 0.0;
$if %run% == 2 solve m2 using mcp;
$if %run% == 2 $exit

model m3 /f.y, g.x/;
x.l = 0.0;
y.l = 0.0;
$if %run% == 3 solve m3 using mcp;

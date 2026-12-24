*! title: Rosenbrock gradient in 1000 independent copies from five starting points
*! source: MCPLIB, exros
*! reference: Dirkse and Ferris, Optimization Methods and Software 5 (1995) 319-345
*! tags: nonlinear-equations
* Testing repository version of exros.gms from MCPLIB (Dirkse and Ferris 1995; Michael Ferris's master copy, December 2026).
* Source: the gradient of the Rosenbrock function, 1000 independent copies.
* The five solves from scaled starting points are instances.
* Instances, selected with --run (default 1):
*   run=1  starting point 1 * (-1.2, 1)
*   run=2  starting point 10 * (-1.2, 1)
*   run=3  starting point 50 * (-1.2, 1)
*   run=4  starting point 100 * (-1.2, 1)
*   run=5  starting point 0 * (-1.2, 1)
$if not set run $set run 1
set i /1*2/;
set j /1*1000/;

variable x(j,i);
equation g(j,i);

g(j,i)..
(-400*(x(j,'2')-sqr(x(j,'1')))*x(j,'1')-2*(1.0 - x(j,'1')))$sameas(i,'1')
+
200*(x(j,'2')-sqr(x(j,'1')))$sameas(i,'2') 
=e= 0;

model ros /g.x/;

scalar mult /1/;

$ifThen %run% == 1
x.l(j,'1') = -1.2*mult;
x.l(j,'2') = 1.0*mult;
solve ros using mcp;

$elseIf %run% == 2
mult = 10;
x.l(j,'1') = -1.2*mult;
x.l(j,'2') = 1.0*mult;
solve ros using mcp;

$elseIf %run% == 3
mult = 50;
x.l(j,'1') = -1.2*mult;
x.l(j,'2') = 1.0*mult;
solve ros using mcp;

$elseIf %run% == 4
mult = 100;
x.l(j,'1') = -1.2*mult;
x.l(j,'2') = 1.0*mult;
solve ros using mcp;

$elseIf %run% == 5
mult = 0;
x.l(j,'1') = -1.2*mult;
x.l(j,'2') = 1.0*mult;
solve ros using mcp;
$else
$abort --run must be between 1 and 5
$endIf

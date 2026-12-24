*! title: Three-equation nonlinear system with cubic terms in 99 independent copies
*! source: MCPLIB, fried7
*! reference: Dirkse and Ferris, Optimization Methods and Software 5 (1995) 319-345
*! tags: nonlinear-equations
* Testing repository version of fried7.gms from MCPLIB (Dirkse and Ferris 1995; Michael Ferris's master copy, December 2026).
* Source: not recorded in the MCPLIB file.
* The solves are instances: the file runs as in MCPLIB up to the selected solve, skipping the solves before it, and stops after it.
* Instances, selected with --run (default 1):
*   run=1  starting point 1 * (50, 0.5, -1)
*   run=2  starting point 10 * (50, 0.5, -1)
*   run=3  starting point 50 * (50, 0.5, -1)
*   run=4  starting point 100 * (50, 0.5, -1)
*   run=5  starting point 0 * (50, 0.5, -1)
$if not set run $set run 1
$ifE (%run%<1)or(%run%>5) $abort --run must be between 1 and 5
set i /m2,m1,0/;
set j /1*99/;

variable x(j,i);
equation g(j,i);

g(j,i)..
(0.6*x(j,'m2')+1.6*power(x(j,'m1'),3)-7.2*sqr(x(j,'m1'))+9.6*x(j,'m1')-4.8
)$sameas(i,'m2')
+
(0.48*x(j,'m2')-0.72*power(x(j,'m1'),3)+3.24*sqr(x(j,'m1'))-4.32*x(j,'m1')
-x(j,'0')+0.2*power(x(j,'0'),3)+2.16
)$sameas(i,'m1')
+
(1.25*x(j,'0')-0.25*power(x(j,'0'),3)
)$sameas(i,'0')
=e= 0;

model test /g.x/;

scalar mult /1/;

x.l(j,'m2') = 50.0*mult;
x.l(j,'m1') = 0.5*mult;
x.l(j,'0') = -1.0*mult;
$if %run% == 1 solve test using mcp;
$if %run% == 1 $exit

mult = 10;
x.l(j,'m2') = 50.0*mult;
x.l(j,'m1') = 0.5*mult;
x.l(j,'0') = -1.0*mult;
$if %run% == 2 solve test using mcp;
$if %run% == 2 $exit

mult = 50;
x.l(j,'m2') = 50.0*mult;
x.l(j,'m1') = 0.5*mult;
x.l(j,'0') = -1.0*mult;
$if %run% == 3 solve test using mcp;
$if %run% == 3 $exit

mult = 100;
x.l(j,'m2') = 50.0*mult;
x.l(j,'m1') = 0.5*mult;
x.l(j,'0') = -1.0*mult;
$if %run% == 4 solve test using mcp;
$if %run% == 4 $exit

mult = 0;
x.l(j,'m2') = 50.0*mult;
x.l(j,'m1') = 0.5*mult;
x.l(j,'0') = -1.0*mult;
$if %run% == 5 solve test using mcp;



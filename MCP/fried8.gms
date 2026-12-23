*! title: Three-equation system with arctan and cubic terms in 99 independent copies
*! source: MCPLIB, fried8
*! reference: Dirkse and Ferris, Optimization Methods and Software 5 (1995) 319-345
*! tags: nonlinear-equations
* Testing repository version of fried8.gms from MCPLIB (Dirkse and Ferris 1995; Michael Ferris's master copy, December 2026).
* Source: not recorded in the MCPLIB file.
* The solves are instances: the file runs as in MCPLIB up to the selected solve, skipping the solves before it, and stops after it.
* Instances, selected with --run (default 1):
*   run=1  starting point 1 * (10, -5.223, -1.393)
*   run=2  starting point 10 * (10, -5.223, -1.393)
*   run=3  starting point 50 * (10, -5.223, -1.393)
*   run=4  starting point 100 * (10, -5.223, -1.393)
*   run=5  starting point 0 * (10, -5.223, -1.393)
$if not set run $set run 1
$ifE (%run%<1)or(%run%>5) $abort --run must be between 1 and 5
set i /m2,m1,0/;
set j /1*99/;

variable x(j,i);
equation g(j,i);

scalar c1 /13.90102040816327/;
scalar c2 /-1.40561224489796/;
scalar c3 /-2.218367346938776/;
scalar c4 /-0.2770408163265306/;

g(j,i)..
(64*(x(j,'m2')+x(j,'m1')+x(j,'0'))-0.64+0.48*arctan(x(j,'0'))
+ 0.6*(c1 + c2*x(j,'m1') + c3*sqr(x(j,'m1')) + c4*power(x(j,'m1'),3))
)$sameas(i,'m2')
+
(-48*(x(j,'m2')+x(j,'m1')+x(j,'0'))+0.48+0.36*arctan(x(j,'0'))
+ 0.8*(c1 + c2*x(j,'m1') + c3*sqr(x(j,'m1')) + c4*power(x(j,'m1'),3))
)$sameas(i,'m1')
+
(-60*(x(j,'m2')+x(j,'m1')+x(j,'0'))+0.60+0.80*arctan(x(j,'0'))
)$sameas(i,'0')
=e= 0;

model test /g.x/;

scalar mult /1/;

x.l(j,'m2') = 10.0*mult;
x.l(j,'m1') = -5.223*mult;
x.l(j,'0') = -1.393*mult;
$if %run% == 1 solve test using mcp;
$if %run% == 1 $exit

mult = 10;
x.l(j,'m2') = 10.0*mult;
x.l(j,'m1') = -5.223*mult;
x.l(j,'0') = -1.393*mult;
$if %run% == 2 solve test using mcp;
$if %run% == 2 $exit

mult = 50;
x.l(j,'m2') = 10.0*mult;
x.l(j,'m1') = -5.223*mult;
x.l(j,'0') = -1.393*mult;
$if %run% == 3 solve test using mcp;
$if %run% == 3 $exit

mult = 100;
x.l(j,'m2') = 10.0*mult;
x.l(j,'m1') = -5.223*mult;
x.l(j,'0') = -1.393*mult;
$if %run% == 4 solve test using mcp;
$if %run% == 4 $exit

mult = 0;
x.l(j,'m2') = 10.0*mult;
x.l(j,'m1') = -5.223*mult;
x.l(j,'0') = -1.393*mult;
$if %run% == 5 solve test using mcp;


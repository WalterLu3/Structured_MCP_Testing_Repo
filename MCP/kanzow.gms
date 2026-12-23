*! title: Gradient of exp of a sum of squares in 5 box-constrained variables (Kanzow)
*! source: MCPLIB, kanzow
*! reference: Dirkse and Ferris, Optimization Methods and Software 5 (1995) 319-345
* Testing repository version of kanzow.gms from MCPLIB (Dirkse and Ferris 1995; Michael Ferris's master copy, December 2026).
* Source: Christian Kanzow.
* The solves are instances: the file runs as in MCPLIB up to the selected solve, skipping the solves before it, and stops after it.
* Instances, selected with --run (default 1):
*   run=1  x = 1
*   run=2  x = -1
*   run=3  x = 2
*   run=4  x = -2
*   run=5  x = (3, 2, 1, 2, 3)
*   run=6  x = (1, 0, 1, 3, 5)
*   run=7  x = 0
$if not set run $set run 1
$ifE (%run%<1)or(%run%>7) $abort --run must be between 1 and 7
set i /1*5/;

alias (i,j);

variables x(i);
x.lo(i) = -5;
x.up(i) = 5;

equation f(i);

* The product form is needed here due to GAMS eval erros at start point
f(i)..
  2*(x(i) - ord(i) + 2) * prod(j,exp(sqr(x(j)-ord(j)+2))) =e= 0;

model kanzow /f.x/;

$ontext
* problem undoubtedly comes from the following minimization
equation cost;
variable obj;

cost.. obj =e= exp(sum(j,sqr(x(j)-ord(j)+2)));

model foo /cost/;
solve foo using nlp min obj;
$offtext

x.l(i) = 1;
$if %run% == 1 solve kanzow using mcp;
$if %run% == 1 $exit

x.l(i) = -1;
$if %run% == 2 solve kanzow using mcp;
$if %run% == 2 $exit

x.l(i) = 2;
$if %run% == 3 solve kanzow using mcp;
$if %run% == 3 $exit

x.l(i) = -2;
$if %run% == 4 solve kanzow using mcp;
$if %run% == 4 $exit

x.l('1') = 3;
x.l('2') = 2;
x.l('3') = 1;
x.l('4') = 2;
x.l('5') = 3;
$if %run% == 5 solve kanzow using mcp;
$if %run% == 5 $exit

x.l('1') = 1;
x.l('2') = 0;
x.l('3') = 1;
x.l('4') = 3;
x.l('5') = 5;
$if %run% == 6 solve kanzow using mcp;
$if %run% == 6 $exit

x.l(i) = 0;
$if %run% == 7 solve kanzow using mcp;


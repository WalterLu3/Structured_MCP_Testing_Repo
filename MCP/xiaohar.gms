*! title: Four-variable box-constrained MCP with cubic and quadratic rows
*! source: MCPLIB, xiaohar
*! reference: Dirkse and Ferris, Optimization Methods and Software 5 (1995) 319-345
* Testing repository version of xiaohar.gms from MCPLIB (Dirkse and Ferris 1995; Michael Ferris's master copy, December 2026).
* Source: not recorded in the MCPLIB file.
* The solves are instances: the file runs as in MCPLIB up to the selected solve, skipping the solves before it, and stops after it.
* Instances, selected with --run (default 1):
*   run=1  (1, 0, 1, 0)
*   run=2  (1, 0, 0, 0)
*   run=3  (1, 0, 0, 1)
*   run=4  (1, 2, 3, 4)
$if not set run $set run 1
$ifE (%run%<1)or(%run%>4) $abort --run must be between 1 and 4
set i /1*4/;

alias (i,j);

variables x(i);
x.lo(i) = -10;
x.up(i) = 10;

equation f(i);

f(i)..
  (400*power(x(i),3) + 2*x(i) - 400*x(i)*x(i+1) - 2)$(ord(i) eq 1)
+ (-200*sqr(x(i-1)) + 220.2*x(i) + 19.8*x('4') - 40)$(ord(i) eq 2)
+ (360*power(x('1'),3) + 2*x(i) - 360*x(i)*x(i+1) - 2)$(ord(i) eq 3)
+ (19.8*x('2') -200*sqr(x(i-1)) + 220.2*x(i) - 40)$(ord(i) eq 4)
=e= 0;

model xiao /f.x/;

x.l('1') = 1;
x.l('2') = 0;
x.l('3') = 1;
x.l('4') = 0;
$if %run% == 1 solve xiao using mcp;
$if %run% == 1 $exit

x.l('1') = 1;
x.l('2') = 0;
x.l('3') = 0;
x.l('4') = 0;
$if %run% == 2 solve xiao using mcp;
$if %run% == 2 $exit

x.l('1') = 1;
x.l('2') = 0;
x.l('3') = 0;
x.l('4') = 1;
$if %run% == 3 solve xiao using mcp;
$if %run% == 3 $exit

x.l('1') = 1;
x.l('2') = 2;
x.l('3') = 3;
x.l('4') = 4;
$if %run% == 4 solve xiao using mcp;


*! title: Three nonlinear equations in three free variables with sine and power terms
*! source: MCPLIB, ne-hard
*! reference: Dirkse and Ferris, Optimization Methods and Software 5 (1995) 319-345
*! tags: nonlinear-equations
* Testing repository version of ne-hard.gms from MCPLIB (Dirkse and Ferris 1995; Michael Ferris's master copy, December 2026).
* Source: not recorded in the MCPLIB file.
* Unchanged apart from this header.
variables x1,x2,x3;
equations f1,f2,f3;

f1.. sin(x1) + x1*x1 =e= 0;
f2.. x2*x2*x2 + x1*x3 =e= 0;
f3.. x3*x3 - 200. + x1**x2 =e= 0;
* f3.. x3*x3 - 200. + x1*x2 =e= 0;

x1.l = 10;
x2.l = 1;
x3.l = 10;

model ne /f1.x1,f2.x2,f3.x3/;
solve ne using mcp;

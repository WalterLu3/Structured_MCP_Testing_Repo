*! title: Two-variable quadratic NCP with crossed rows (Munson)
*! source: MCPLIB, munson3
*! reference: Dirkse and Ferris, Optimization Methods and Software 5 (1995) 319-345
* Testing repository version of munson3.gms from MCPLIB (Dirkse and Ferris 1995; Michael Ferris's master copy, December 2026).
* Source: Todd Munson.
* Unchanged apart from this header.
positive variables x1, x2;
equations f, g;

f.. x2*x2 - 1 =g= 0;
g.. x1*x1 - 1 =g= 0;

model foo /f.x1, g.x2/;

x1.l = 250;
x2.l = 0;

solve foo using mcp;


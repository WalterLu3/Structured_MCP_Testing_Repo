* Testing repository version of munson3.gms from MCPLIB (Dirkse and Ferris 1995; Michael Ferris's master copy, December 2026).
* Source: not recorded in the MCPLIB file.
* Unchanged apart from this header.
positive variables x1, x2;
equations f, g;

f.. x2*x2 - 1 =g= 0;
g.. x1*x1 - 1 =g= 0;

model foo /f.x1, g.x2/;

x1.l = 250;
x2.l = 0;

solve foo using mcp;


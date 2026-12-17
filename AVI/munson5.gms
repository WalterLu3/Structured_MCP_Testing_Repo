* Testing repository version of munson5.gms from MCPLIB (Dirkse and Ferris 1995; Michael Ferris's master copy, December 2026).
* Source: not recorded in the MCPLIB file.
* Unchanged apart from this header.
variable x1, x2;
equation f1, f2;

f1.. x1 + x2 =e= 0;
f2.. x1 + x2 =e= 0;

x1.lo = -1;
x2.lo = -1;
x1.up = 1;
x2.up = 1;

x1.l = 0.9;
x2.l = 0.9;

model foo /f1.x1, f2.x2/;

solve foo using mcp;


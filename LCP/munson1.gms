* Testing repository version of munson1.gms from MCPLIB (Dirkse and Ferris 1995; Michael Ferris's master copy, December 2026).
* Source: not recorded in the MCPLIB file.
* Unchanged apart from this header.
variables x1,x2,x3;

x1.lo = 0;
x2.lo = 0;
x3.lo = 0;

equations f1, f2, f3;

f1..	x1 + 2*x2 + 3*x3 =g= 1;

f2..	x2 - x3 =g= -1;

f3..	x1 + x2 =g= -1;

model munson1 /f1.x1,f2.x2,f3.x3/;
solve munson1 using mcp;

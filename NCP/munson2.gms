*! title: Two-variable MCP with an exponential and a bilinear row (Munson)
*! source: MCPLIB, munson2
*! reference: Dirkse and Ferris, Optimization Methods and Software 5 (1995) 319-345
* Testing repository version of munson2.gms from MCPLIB (Dirkse and Ferris 1995; Michael Ferris's master copy, December 2026).
* Source: Todd Munson.
* Unchanged apart from this header.
variables x,y;

x.lo = -1;
y.up = -1;

equations f1, f2;

f1..	exp(x+y) + x - y =g= 0;

f2..	x*(y-1/2) =l= 0;

model munson2 /f1.x,f2.y/;
solve munson2 using mcp;

*! title: One-variable box-constrained affine equation, solution at the upper bound
*! source: MCPLIB, eckstein
*! reference: Dirkse and Ferris, Optimization Methods and Software 5 (1995) 319-345
* Testing repository version of eckstein.gms from MCPLIB (Dirkse and Ferris 1995; Michael Ferris's master copy, December 2026).
* Source: Jonathan Eckstein (Rutgers).
* Unchanged apart from this header.
variables x;

equations f;

x.lo = 0;
x.up = 1;
x.l = 0.5;

f.. 1.5 - x =e= 0;

model eckstein /f.x/;
solve eckstein using mcp;


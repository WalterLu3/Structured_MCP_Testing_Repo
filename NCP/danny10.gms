*! title: Five-variable NCP, F = exp(-z), started at z = 1000 (Ralph)
*! source: MCPLIB, ralph/danny10
*! reference: Dirkse and Ferris, Optimization Methods and Software 5 (1995) 319-345
* Testing repository version of ralph/danny10.gms from MCPLIB (Dirkse and Ferris 1995; Michael Ferris's master copy, December 2026).
* Source: Danny Ralph (Cambridge): the MCPLIB folder ralph/.
* Unchanged apart from this header.
set t /1*5/;

positive variables z(t);
equations f(t);

f(t).. exp(-z(t)) =g= 0;

model foo /f.z/;

z.l(t) = 1000;

solve foo using mcp;


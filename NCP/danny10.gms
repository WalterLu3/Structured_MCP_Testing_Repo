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


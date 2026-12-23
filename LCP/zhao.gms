*! title: Four-variable P_* LCP from a paper of Zhao and Li
*! source: MCPLIB, zhao
*! reference: Dirkse and Ferris, Optimization Methods and Software 5 (1995) 319-345
* Testing repository version of zhao.gms from MCPLIB (Dirkse and Ferris 1995; Michael Ferris's master copy, December 2026).
* Source: the reference in the comments below.
* Unchanged apart from this header.
* P_* problem from Zhao and Li paper

positive variable x, y, lambda, mu;

equation f, g, h, i;

f.. 2*lambda + mu + 1 =g= 0;
g.. lambda + 2*mu - 2 =g= 0;
h.. -2*x - y =g= 0;
i.. 4*x + 8*y =g= 0;

model zhao /f.x, g.y, h.lambda, i.mu /;

solve zhao using mcp;


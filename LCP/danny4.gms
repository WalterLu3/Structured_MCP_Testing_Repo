*! title: Two-variable LCP, M = (-5, 2; 6, -10), q = (12, -6) (Ralph)
*! source: MCPLIB, ralph/danny4
*! reference: Dirkse and Ferris, Optimization Methods and Software 5 (1995) 319-345
* Testing repository version of ralph/danny4.gms from MCPLIB (Dirkse and Ferris 1995; Michael Ferris's master copy, December 2026).
* Source: Danny Ralph (Cambridge): the MCPLIB folder ralph/.
* Unchanged apart from this header.
positive variables z1, z2;
equations f1, f2;

f1.. -5*z1 + 2*z2 + 12 =g= 0;
f2.. 6*z1 - 10*z2 - 6 =g= 0;

model foo /f1.z1, f2.z2/;

solve foo using mcp;


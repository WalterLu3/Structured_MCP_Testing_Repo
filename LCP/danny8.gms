*! title: Two-variable LCP with no solution (Ralph)
*! source: MCPLIB, ralph/danny8
*! reference: Dirkse and Ferris, Optimization Methods and Software 5 (1995) 319-345
* Testing repository version of ralph/danny8.gms from MCPLIB (Dirkse and Ferris 1995; Michael Ferris's master copy, December 2026).
* Source: Danny Ralph (Cambridge): the MCPLIB folder ralph/.
* The comments note that this MCP has no solution.
* obviously has no solution

positive variables z1, z2;
equations f1, f2;

f1.. -z1 - 1 =g= 0;
f2.. z2 - 3 =g= 0;

model foo /f1.z1, f2.z2/;

solve foo using mcp;


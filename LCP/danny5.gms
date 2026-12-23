*! title: Three-variable LCP with no solution (Ralph)
*! source: MCPLIB, ralph/danny5
*! reference: Dirkse and Ferris, Optimization Methods and Software 5 (1995) 319-345
* Testing repository version of ralph/danny5.gms from MCPLIB (Dirkse and Ferris 1995; Michael Ferris's master copy, December 2026).
* Source: Danny Ralph (Cambridge): the MCPLIB folder ralph/.
* The comments show that this MCP has no solution.
* Solver limits, solver selections and option files are commented out.
* Has no solution. */
* f2 implies z3 >= z2 + 2 > 0.  Therefore, f3 must hold as an equality, which
* can only happen if z1 = z2 = z3 = 0, which is inconsistent with z3 > 0.

positive variables z1, z2, z3;
equations f1, f2, f3;

f1.. z1 + z2 - 1 =g= 0;
f2.. - z2 + z3 - 2 =g= 0;
f3.. 2*z1 + z2 + z3 =g= 0;

model foo /f1.z1, f2.z2, f3.z3/;

* [testing repository: commented out, a solver selection or option file]
* option mcp = path;

solve foo using mcp;


*! title: Two-variable LCP with the identity matrix, q = (-1, -2) (Ralph)
*! source: MCPLIB, ralph/danny9
*! reference: Dirkse and Ferris, Optimization Methods and Software 5 (1995) 319-345
* Testing repository version of ralph/danny9.gms from MCPLIB (Dirkse and Ferris 1995; Michael Ferris's master copy, December 2026).
* Source: Danny Ralph (Cambridge): the MCPLIB folder ralph/.
* Unchanged apart from this header.
positive variables z1, z2;
equations f1, f2;

f1.. z1 - 1 =g= 0;
f2.. z2 - 2 =g= 0;

model foo /f1.z1, f2.z2/;

solve foo using mcp;


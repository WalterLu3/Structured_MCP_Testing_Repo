* Testing repository version of ralph/danny7.gms from MCPLIB (Dirkse and Ferris 1995; Michael Ferris's master copy, December 2026).
* Source: Danny Ralph (Cambridge): the MCPLIB folder ralph/.
* Unchanged apart from this header.
positive variables z1, z2;
equations f1, f2;

f1.. 2*z1 + 1*z2 - 1 =g= 0;
f2.. 1*z1 + 2*z2 - 3 =g= 0;

model foo /f1.z1, f2.z2/;

solve foo using mcp;


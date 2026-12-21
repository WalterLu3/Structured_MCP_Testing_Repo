* Testing repository version of ralph/danny2.gms from MCPLIB (Dirkse and Ferris 1995; Michael Ferris's master copy, December 2026).
* Source: Danny Ralph (Cambridge): the MCPLIB folder ralph/.
* Unchanged apart from this header.
positive variables z1, z2;
equations f1, f2;

f1.. z1*z1*z1 - z1 =g= 0;
f2.. z1*z1*z2 + 1 =g= 0;

model foo /f1.z1, f2.z2/;

z1.l = 1;
z2.l = 1;

solve foo using mcp;


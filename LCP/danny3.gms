* Testing repository version of ralph/danny3.gms from MCPLIB (Dirkse and Ferris 1995; Michael Ferris's master copy, December 2026).
* Source: Danny Ralph (Cambridge): the MCPLIB folder ralph/.
* Unchanged apart from this header.
positive variables z1, z2;
equations f1, f2;

f1.. 2*z1 + z2 - 4 =g= 0;
f2.. z1 + 2*z2 - 6 =g= 0;

model foo /f1.z1, f2.z2/;

solve foo using mcp;


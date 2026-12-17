* Testing repository version of munson6.gms from MCPLIB (Dirkse and Ferris 1995; Michael Ferris's master copy, December 2026).
* Source: not recorded in the MCPLIB file.
* The row f.. 3 =g= 0 is written f.. 3 + 0*x =g= 0: GAMS now refuses to match a variable
* that appears in no equation. The function is unchanged (F(x) = 3, x >= 0).
positive variable x;
equation f;

f.. 3 + 0*x =g= 0;

model foo /f.x/;

solve foo using mcp;


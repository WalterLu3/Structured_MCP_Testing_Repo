*! title: One-variable NCP with a rational function (Ralph)
*! source: MCPLIB, ralph/danny6
*! reference: Dirkse and Ferris, Optimization Methods and Software 5 (1995) 319-345
* Testing repository version of ralph/danny6.gms from MCPLIB (Dirkse and Ferris 1995; Michael Ferris's master copy, December 2026).
* Source: Danny Ralph (Cambridge): the MCPLIB folder ralph/.
* Unchanged apart from this header.
positive variables z1;
equations f1;

f1.. z1 - (1 / (9*z1*z1 - 13.5*z1 + 5.5) ) =g= 0;

model foo /f1.z1/;

solve foo using mcp;


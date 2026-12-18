* Testing repository version of mcplib2/public/mansol32.gms from MCPLIB (Dirkse and Ferris 1995; Michael Ferris's master copy, December 2026).
* Source: not recorded in the MCPLIB file.
* Unchanged apart from this header.
$ontext
A simple example given by Mangasarian and Solodov
$offtext

positive variable x;
equation f;

f.. sqr(x-1) =g= 0;

model ncp /f.x/;

x.l = 0.5;
solve ncp using mcp;

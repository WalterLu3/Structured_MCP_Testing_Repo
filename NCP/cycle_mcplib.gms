*! title: Cycling example
*! source: MCPLIB, cycle
*! reference: Dirkse and Ferris, Optimization Methods and Software 5 (1995) 319-345
* Testing repository version of cycle.gms from MCPLIB (Dirkse and Ferris 1995; Michael Ferris's master copy, December 2026).
* Source: not recorded in the MCPLIB file.
* Named cycle_mcplib in the repository, which has the LINLib LP cycle as AVI/cycle.
* Solver limits commented out.
* ==>cycle.gms

$title Cycling example
$offsymxref offsymlist offuellist offuelxref
$inlinecom /* */

/* if shift is set to >= ~ 1.39174521,
    cycling may occur in Lemke's method */

scalar shift	/ 10 /;

positive variables	z;
equations	f;

f ..	arctan(z-shift) =g= 0;

model cycle	/ f.z /;

* [testing repository: commented out, a solver limit]
* option iterlim = 1000;
* option reslim = 100;

z.l = shift + 1.5;

solve cycle using mcp;

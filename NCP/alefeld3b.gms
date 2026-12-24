*! title: Almost linear complementarity problem of Alefeld and Wang, Example 3b
*! source: MCPLIB, public/alefeld3b
*! reference: Dirkse and Ferris, Optimization Methods and Software 5 (1995) 319-345
*! tags: scalable
* Testing repository version of mcplib2/public/alefeld3b.gms from MCPLIB (Dirkse and Ferris 1995; Michael Ferris's master copy, December 2026).
* Source: the reference in the comments below.
* The size option n is renamed --dimension, the repository's name for a size.
* Option --dimension (default 100): number of variables
$if not set dimension $set dimension 100
$ontext
Example(3b) (for interval analysis) from paper by Alefeld and Wang
Almost linear complementarity problems
$offtext

set i /1*%dimension%/;
alias (i,j);

parameter M(i,j);
M(i,i) = 2;
M(i,i+1) = -1;
M(i-1,i) = -1;

option seed = 101;
parameter c(i);
c(i) = uniform(0,1000)

positive variable x(i);
equation deff(i);

deff(i)..
  sum(j, M(i,j)*x(j)) + 2/3*(x(i)+100)**1.5 + c(i) =g= 0;

model alefeld /deff.x/;
solve alefeld using mcp;

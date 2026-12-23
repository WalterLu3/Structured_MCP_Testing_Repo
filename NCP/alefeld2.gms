*! title: Nonlinear complementarity problem of Alefeld and Wang, Example 2
*! source: MCPLIB, public/alefeld2
*! reference: Dirkse and Ferris, Optimization Methods and Software 5 (1995) 319-345
*! tags: scalable
* Testing repository version of mcplib2/public/alefeld2.gms from MCPLIB (Dirkse and Ferris 1995; Michael Ferris's master copy, December 2026).
* Source: the reference in the comments below.
* The size option n is renamed --dimension, the repository's name for a size.
* Option --dimension (default 100): number of variables
$if not set dimension $set dimension 100
$ontext
Example(2) (for interval analysis) from paper by Alefeld and Wang
$offtext

set i /1*%dimension%/;
alias (i,j,k,l);

parameter M(i,j);
M(i,i) = 1;
M(i,j)$(ord(j) gt ord(i)) = 2;

parameter xstar(i), q(i);
xstar(i) = ord(i);
xstar(i)$(mod(ord(i),7) eq 0) = 0;

loop(i,
  q(i) = -sum(j,M(i,j)*xstar(j)) - (power(xstar(i)+1,3) - ord(i));
  q(i)$(mod(ord(i),7) eq 0) = q(i) + ord(i);
);

display xstar,q;

positive variable x(i);
equation deff(i);

deff(i)..
  sum(j, M(i,j)*x(j)) + q(i) + power(x(i)+1,3) - ord(i) =g= 0;

model alefeld /deff.x/;
solve alefeld using mcp;

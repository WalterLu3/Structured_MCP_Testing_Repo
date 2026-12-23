*! title: Murty's LCP with an upper triangular matrix of ones and twos
*! source: MCPLIB, explcp
*! reference: Dirkse and Ferris, Optimization Methods and Software 5 (1995) 319-345
*! tags: scalable
* Testing repository version of explcp.gms from MCPLIB (Dirkse and Ferris 1995; Michael Ferris's master copy, December 2026).
* Source: the reference in the comments below.
* The two choices of q given in the file are instances.
* Solver limits commented out.
* Instances, selected with --run (default 1):
*   run=1  q = -1
*   run=2  q for complementary pivoting (the commented alternative)
* Option --dimension (default 16): number of variables
$if not set run $set run 1
$if not set dimension $set dimension 16
$ifE (%run%<1)or(%run%>2) $abort --run must be between 1 and 2

*==>explcp.gms

$TITLE: A Sample Linear Complementarity Problem
$offsymxref offsymlist offuellist offuelxref

$ontext

This linear complementarity problem is one for which
Murty has shown that
Lemke's complementary pivot algorithm is known to run
in a number of pivots exponential in the number of
variables in the problem.

Reference: Linear Complementarity, Linear and Nonlinear Programming.
(Helderman-Verlag, Berlin, 1988).  Chapter 6. 

In this problem, f(z) = Mz + q, where
M = 1  2  2  .... 2
    0  1  2  .... 2
       .      .   .
          .   .   .
               1  2
		  1
and q is given below.  Lemke's method should result in
2**(card(J)) pivots.

$offtext

sets
J	/ 1 * %dimension% /
alias (I,J);

parameter
q(I);

$ifThen %run% == 1
* for principal pivoting algorithms, use the following
q(I) = -1;
* the correct solution is (0,0,0,..,0,1)
$else
* for complementary pivoting algorithms, use the following
q(I) = - power(2, ord(I)) * (power(2, card(I)-ord(I)+1) - 1);
* the correct solution is (0,0,0,..,0,2**card(J))
$endIf

positive variables
	z(J);

equations
	f(I);

f(I) ..	sum(J$(ord(J) gt ord(I)), 2 * z(J)) + z(I) + q(I) =g= 0;

model explcp / f.z /;
option real1 = 5;

option limrow = 0;
option limcol = 0;
* [testing repository: commented out, a solver limit]
* option iterlim = 1000;
* option reslim = 120;

z.l(J) = 0;
*z.l(J)$(ord(J) eq card(J)) = 1.;
solve explcp using mcp;


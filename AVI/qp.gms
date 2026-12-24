*! title: A QP as complementarity problem
*! source: MCPLIB, qp
*! reference: Dirkse and Ferris, Optimization Methods and Software 5 (1995) 319-345
* Testing repository version of qp.gms from MCPLIB (Dirkse and Ferris 1995; Michael Ferris's master copy, December 2026).
* Source: not recorded in the MCPLIB file.
* Unchanged apart from this header.
$TITLE A QP as complementarity problem

$ontext
In this problem, we solve the following QP:

        min  1/2 x'Qx  +  c'x

          s.t.  Ax <= b


If Q is PSD, then we have a solution to the above QP
if and only if there exist an x and u satisfying

find x, u s.t.: x free, u >= 0,

        / Q  A' \ / x \   =  -c
        \ -A    / \ u /  >=  -b

$offtext


SETS    K cons / 1 * 2/,
        J vars / 1 * 2/ ;
 
alias (I,J);
 
PARAMETERS      Q(I,J)  constraint matrix
                C(J)    cost vector
                A(K,J)  constraint matrix
                B(K)    rhs coefficients        ;
 
C(J) = 0;
 
PARAMETER B(K)  rhs coefficients /
1       1 
2       2/;
 
table Q(I,J)
        1       2
1       2
2               2 ;
 
table A(K,J)
        1       2
1       1       1
2       3       -4;
 
VARIABLES       x(J)    primal variables
                u(K)    dual variables ;
 
 
EQUATIONS       ps(J)
                ds(K);
 
ps(I) ..
        sum(J,Q(I,J)*x(J)) + sum(K,A(K,I)*u(K)) + C(I) =e= 0.0 ;
 
ds(K) ..
        b(K) =g= sum(J,A(K,J)*x(J)) ;
 
 
MODEL qp / ps.x, ds.u /;

option limrow=0, limcol=0;
 
u.lo(K) = 0.0;
x.l(J) = 1.0;
 
solve qp using mcp;


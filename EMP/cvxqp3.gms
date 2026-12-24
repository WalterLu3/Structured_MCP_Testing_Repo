*! title: Larger member, more constraints
*! source: CUTE problem CVXQP3, from PrincetonLib (GAMS World)
*! reference: Bongartz, Conn, Gould and Toint, ACM TOMS 21 (1995) 123-160
*! math-type: AVI
*! tags: scalable
* Testing repository version of cvxqp3.gms from the CUTE models in PrincetonLib (GAMS World,
*   https://github.com/GAMS-dev/gamsworld, commit 3d680c4; MIT licence), a GAMS translation of H.
*   Y. Benson's AMPL version (https://vanderbei.princeton.edu/ampl/nlmodels/cute/) of a CUTE
*   problem.
* CUTE problem CVXQP3: Larger member, more constraints. CUTE classification QLR2-AN-V-V.
* Reference: I. Bongartz, A. R. Conn, N. I. M. Gould and Ph. L. Toint, CUTE: Constrained and
*   unconstrained testing environment, ACM Transactions on Mathematical Software 21 (1995)
*   123-160.
* The NLP solve is commented out. In its place, EMP annotations in ReSHOP syntax put the single
*   minimizing agent in Nash(), so ReSHOP forms its KKT conditions and solves them as an MCP;
*   option emp = reshop is needed for that syntax.
* Option --dimension (default 10000, CUTE's size; at least 4): N, the number of variables (M =
*   3N/4 constraints).
* AMPL Model by Hande Y. Benson
*
* Copyright (C) 2001 Princeton University
* All Rights Reserved
*
* Permission to use, copy, modify, and distribute this software and
* its documentation for any purpose and without fee is hereby
* granted, provided that the above copyright notice appear in all
* copies and that the copyright notice and this
* permission notice appear in all supporting documentation.

*   classification QLR2-AN-V-V

* [testing repository: the size is the option --dimension, default CUTE's; the sizes that depend on it are computed from it]
$if not set dimension $set dimension 10000
$ifE %dimension%<4 $abort 'dimension must be at least 4'
$set N %dimension%
$eval M floor(3*%dimension%/4)

Set I  / i1*i%N% / ;
Set Left(i) / i1*i%M% / ;
Alias(i,j);

Variable x[i] , f ;

Equation cons1(i) , Def_obj ;


cons1(i)$Left(i)..
 x[i]+2*
                      sum{j$((mod((4*ord(i)-1),%N%)+1) eq ord(j)),x[j]}  + 3*
                      sum{j$((mod((5*ord(i)-1),%N%)+1) eq ord(j)),x[j]}  - 6.0 =e= 0;


Def_obj..
f =e=   sum{i,  sqr(x[i]+
                           sum{j$((mod((2*ord(i)-1),%N%)+1) eq ord(j)),x[j]} +
                           sum{j$((mod((3*ord(i)-1),%N%)+1) eq ord(j)),x[j]}
                    ) * ord(i)/2 }/1000;

x.lo[i] =  0.1 ;
x.up[i] = 10.0 ;
x.l[i]  =  0.5 ;

Model cvxqp3 /all/ ;

* [testing repository: commented out, the NLP solve; the model is solved using EMP below]
* Solve cvxqp3 using nlp minimazing f ;
embeddedCode reshop:
opt: min f x cons1 Def_obj
equ: Nash(opt)
endEmbeddedCode
* ReSHOP syntax needs the ReSHOP EMP solver (JAMS, the default, cannot read it):
option emp = reshop;
solve cvxqp3 using emp;
f.l =f.l*1000;
Display x.l ;
Display f.l ;

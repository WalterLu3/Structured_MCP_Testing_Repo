*! title: Nonconvex QP
*! source: CUTE problem NCVXQP1, from PrincetonLib (GAMS World)
*! reference: Bongartz, Conn, Gould and Toint, ACM TOMS 21 (1995) 123-160
*! math-type: AVI
*! tags: nonconvex, scalable
* Testing repository version of ncvxqp1.gms from the CUTE models in PrincetonLib (GAMS World,
*   https://github.com/GAMS-dev/gamsworld, commit 3d680c4; MIT licence), a GAMS translation of H.
*   Y. Benson's AMPL version (https://vanderbei.princeton.edu/ampl/nlmodels/cute/) of a CUTE
*   problem.
* CUTE problem NCVXQP1: Nonconvex QP. CUTE classification QLR2-AN-V-V.
* Reference: I. Bongartz, A. R. Conn, N. I. M. Gould and Ph. L. Toint, CUTE: Constrained and
*   unconstrained testing environment, ACM Transactions on Mathematical Software 21 (1995)
*   123-160.
* The NLP solve is commented out. In its place, EMP annotations in ReSHOP syntax put the single
*   minimizing agent in Nash(), so ReSHOP forms its KKT conditions and solves them as an MCP;
*   option emp = reshop is needed for that syntax.
* Option --dimension (default 1000, CUTE's size; at least 4): N, the number of variables (M = N/2
*   constraints, the first N/4 terms convex).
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
$if not set dimension $set dimension 1000
$ifE %dimension%<4 $abort 'dimension must be at least 4'
$set N %dimension%
$eval M floor(%dimension%/2)
$eval NPLUS floor(%dimension%/4)
$eval NPLUS1 floor(%dimension%/4)+1



Set I  / i1*i%N% / ;
Set Left_1(i) / i1*i%M% / ;
Set Left_2(i) / i1*i%NPLUS% / ;
Set Right(i) / i%NPLUS1%*i%N% / ;

Alias(i,j) ;

Variable x[i] , f ;

Equation cons1(i) , Def_obj ;

cons1(i)$Left_1(i)..

        x[i]+2*
                sum(j$(ord(j) eq {mod({4*ord(i)-1},%N%)+1}),x[j])  +3.0 *
                sum(j$(ord(j) eq {mod({5*ord(i)-1},%N%)+1}),x[j])  -6.0 =e= 0 ;


Def_obj..  f =e={
        sum{i$Left_2(i),
                        sqr(x[i] +
                    sum(j$(ord(j) eq {mod({2*ord(i)-1},%N%)+1}),x[j]) +
                    sum(j$(ord(j) eq {mod({3*ord(i)-1},%N%)+1}),x[j])) *
                                                         ord(i) / 2 } -
        sum{i$Right(i),
                        sqr(x[i] +
                    sum(j$(ord(j) eq {mod({2*ord(i)-1},%N%)+1}),x[j]) +
                    sum(j$(ord(j) eq {mod({3*ord(i)-1},%N%)+1}),x[j])) *
                                                         ord(i) / 2 }
                 }/10  ;

x.lo[i] =  0.1 ;
x.up[i] = 10.0 ;
x.l[i] =   0.5 ;

Model ncvxqp1 /all/ ;

* [testing repository: commented out, the NLP solve; the model is solved using EMP below]
* Solve ncvxqp1  using nlp minimazing f ;
embeddedCode reshop:
opt: min f x cons1 Def_obj
equ: Nash(opt)
endEmbeddedCode
* ReSHOP syntax needs the ReSHOP EMP solver (JAMS, the default, cannot read it):
option emp = reshop;
solve ncvxqp1 using emp;
f.l=f.l*10;
Display x.l ;
Display f.l ;

*! title: Nonconvex block-structured QP
*! source: CUTE problem BLOCKQP1, from PrincetonLib (GAMS World)
*! reference: Bongartz, Conn, Gould and Toint, ACM TOMS 21 (1995) 123-160
*! math-type: AVI
*! tags: multiple-solutions, nonconvex, scalable
* Testing repository version of blockqp1.gms from the CUTE models in PrincetonLib (GAMS World,
*   https://github.com/GAMS-dev/gamsworld, commit 3d680c4; MIT licence), a GAMS translation of H.
*   Y. Benson's AMPL version (https://vanderbei.princeton.edu/ampl/nlmodels/cute/) of a CUTE
*   problem.
* CUTE problem BLOCKQP1: Nonconvex block-structured QP. CUTE classification QLR2-AN-V-V.
* Reference: I. Bongartz, A. R. Conn, N. I. M. Gould and Ph. L. Toint, CUTE: Constrained and
*   unconstrained testing environment, ACM Transactions on Mathematical Software 21 (1995)
*   123-160.
* The NLP solve is commented out. In its place, EMP annotations in ReSHOP syntax put the single
*   minimizing agent in Nash(), so ReSHOP forms its KKT conditions and solves them as an MCP;
*   option emp = reshop is needed for that syntax.
* Option --dimension (default 1000, CUTE's size; at least 2): N, the number of x and y variables.
* Cute AMPL model  (translation to GAMS)
*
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
$ifE %dimension%<2 $abort 'dimension must be at least 2'
$set N %dimension%
Set i /i1*i%N%/;
$Set M 5
Set j /j1*j%M%/;

Variable     x[i], y[i],z[j],f   ;

Equation Eq_1,Eq_2[i],Def_obj;
Eq_1..      sum {i,(x[i] + y[i])} + sum {j,z[j]} =g= %M%+1    ;
Eq_2[i]..   x[i] + y[i] + sum{j,z[j]}            =e= %M%      ;
Def_obj..   f =e= sum{i,(x[i]*y[i])} + sum{j,(0.5*sqr(z[j]))} ;

x.up[i]  =     1.0    ;
y.up[i]  =     1.0    ;
z.up[j]  =     2.0    ;

x.lo[i]  =    -1.0    ;
y.lo[i]  =    -1.0    ;
z.lo[j]  =     0.0    ;

x.l[i]   =     0.99   ;
y.l[i]   =    -0.99   ;
z.l[j]   =     0.5    ;

Model blockqp1 /all/;

* [testing repository: commented out, the NLP solve; the model is solved using EMP below]
* Solve blockqp1  using nlp minimize f;
embeddedCode reshop:
opt: min f x y z Eq_1 Eq_2 Def_obj
equ: Nash(opt)
endEmbeddedCode
* ReSHOP syntax needs the ReSHOP EMP solver (JAMS, the default, cannot read it):
option emp = reshop;
solve blockqp1 using emp;

display x.l;
display y.l;
display z.l;
display f.l;

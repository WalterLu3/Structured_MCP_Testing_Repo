*! title: Powell's degenerate QP, generalized
*! source: CUTE problem POWELL20, from PrincetonLib (GAMS World)
*! reference: Bongartz, Conn, Gould and Toint, ACM TOMS 21 (1995) 123-160
*! math-type: AVI
*! tags: scalable
* Testing repository version of powell20.gms from the CUTE models in PrincetonLib (GAMS World,
*   https://github.com/GAMS-dev/gamsworld, commit 3d680c4; MIT licence), a GAMS translation of H.
*   Y. Benson's AMPL version (https://vanderbei.princeton.edu/ampl/nlmodels/cute/) of a CUTE
*   problem.
* CUTE problem POWELL20: Powell's degenerate QP, generalized. CUTE classification QLR2-AN-V-V.
* Reference: I. Bongartz, A. R. Conn, N. I. M. Gould and Ph. L. Toint, CUTE: Constrained and
*   unconstrained testing environment, ACM Transactions on Mathematical Software 21 (1995)
*   123-160.
* The NLP solve is commented out. In its place, EMP annotations in ReSHOP syntax put the single
*   minimizing agent in Nash(), so ReSHOP forms its KKT conditions and solves them as an MCP;
*   option emp = reshop is needed for that syntax.
* Option --dimension (default 1000, CUTE's size; at least 2): N, the number of variables.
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

*   Source: a generalization of problem 20 in
*   M. J. D. Powell
*   "On the quadratic progamming algorithm of Goldfarb and Idnani",
*   Mathematical Programmimg Study 25 (1985) 46-61.

*   SIF input: Nick Gould, August 1994.

*   classification QLR2-AN-V-V

* [testing repository: the size is the option --dimension, default CUTE's; the sizes that depend on it are computed from it]
$if not set dimension $set dimension 1000
$ifE %dimension%<2 $abort 'dimension must be at least 2'
$set N %dimension%
$eval N1 %dimension%-1
$eval N2 %dimension%-0.5


Set I              /i1*i%N%/;
Set Left(i) /i1*i%N1%/;

Variable  x[i]  , f ;
Equation cons1(i) , cons2 , Def_obj ;

cons1(i)$Left(i) .. x[i+1]-x[i] =g= -0.5 + power((-1),ord(i)) * ord(i);
cons2..             x['i1']-x['i%N%'] =g= %N2%;

Def_obj..  f =e= 0.001*0.5*sum{i,sqr(x[i])};

x.l[i] = 0 ;

Model powell20  /all/;

* [testing repository: commented out, the NLP solve; the model is solved using EMP below]
* Solve powell20    using nlp minimazing f ;
embeddedCode reshop:
opt: min f x cons1 cons2 Def_obj
equ: Nash(opt)
endEmbeddedCode
* ReSHOP syntax needs the ReSHOP EMP solver (JAMS, the default, cannot read it):
option emp = reshop;
solve powell20 using emp;

f.l = f.l*1000;
display f.l ; display x.l ;

*! title: The 2-D version, large
*! source: CUTE problem AUG2DC, from PrincetonLib (GAMS World)
*! reference: Bongartz, Conn, Gould and Toint, ACM TOMS 21 (1995) 123-160
*! math-type: AVI
*! tags: scalable
* Testing repository version of aug2dc.gms from the CUTE models in PrincetonLib (GAMS World,
*   https://github.com/GAMS-dev/gamsworld, commit 3d680c4; MIT licence), a GAMS translation of H.
*   Y. Benson's AMPL version (https://vanderbei.princeton.edu/ampl/nlmodels/cute/) of a CUTE
*   problem.
* CUTE problem AUG2DC: The 2-D version, large. CUTE classification QLR2-AN-V-V.
* Reference: I. Bongartz, A. R. Conn, N. I. M. Gould and Ph. L. Toint, CUTE: Constrained and
*   unconstrained testing environment, ACM Transactions on Mathematical Software 21 (1995)
*   123-160.
* The NLP solve is commented out. In its place, EMP annotations in ReSHOP syntax put the single
*   minimizing agent in Nash(), so ReSHOP forms its KKT conditions and solves them as an MCP;
*   option emp = reshop is needed for that syntax.
* Option --dimension (default 101, CUTE's size; at least 4): grid points per direction (nx = ny).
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
$if not set dimension $set dimension 101
$ifE %dimension%<4 $abort 'dimension must be at least 4'
$set nx %dimension%
$set ny %dimension%
$eval DX1 %dimension%-1
$eval DX2 %dimension%-2


Set i /i0*i%nx%/;
Set j /j0*j%ny%/;


$set nx1 i%DX1%
$set ny1 j%DX1%

$set nx2 i%DX2%
$set ny2 j%DX2%


Set inside_i(i) /i1*i%DX2%/;
Set inside_j(j) /j1*j%DX2%/;

Set inside_1_i(i) /i1*i%DX1%/;
Set inside_1_j(j) /j1*j%DX1%/;

Set in_i(i) /i2*i%DX2%/;
Set in_j(j) /j2*j%DX2%/;

Variable     x[i,j],y[i,j],f ;

Equation Eq_1(i,j),Eq_2(i),Eq_3(i),Eq_4(j),Eq_5(j),Def_obj;


Eq_1(i,j)$((in_i(i)) and (in_j(j)))..
                     (x[i,j]    -  x[i-1,j])+ (y[i,j]     - y[i,j-1] )-1     =e= 0;

Eq_2(i)$(in_i(i))..
x[i,'j0']    + (x[i,'j1']   -  x[i-1,'j1'] ) + y[i,'j1']        -1 =e= 0;

Eq_3(i)$(in_i(i))..
x[i,'j%ny%'] + (x[i,'%ny1%']  -  x[i-1,'%ny1%']) - y[i,'%ny2%']-1=e= 0;

Eq_4(j)$(in_j(j))..
y['i0',j]    + (y['i1',j]   -  y['i1',j-1] ) + x['i1',j]        -1 =e= 0;
Eq_5(j)$(in_j(j))..
y['i%nx%',j] + (y['%nx1%',j]  -  y['%nx1%',j-1]) - x['%nx2%',j]-1=e= 0;


Def_obj.. f=e=
              (   sum{(i,j)$((inside_i(i)) and (inside_j(j))), sqr(x[i,j] -1)}
                + sum{(i,j)$((inside_i(i)) and (inside_j(j))), sqr(y[i,j] -1)}

                + sum{i$(inside_i(i)),sqr(x[i,'%ny1%'] - 1)}
                + sum{j$(inside_j(j)),sqr(y['%nx1%',j] - 1)}

        + sum {i$inside_1_i(i),  sqr(x[i,'j0'] - 1)    }
        + sum {i$inside_1_i(i),  sqr(x[i,'j%ny%'] - 1)  }
        + sum {j$inside_1_j(j),  sqr(y['i0',j] - 1)    }
        + sum {j$inside_1_j(j),  sqr(y['i%nx%',j] - 1)  }

              )
               / 2;

x.lo[i,'%ny1%']$inside_i(i) =1.0;
y.lo['%nx1%',j]$inside_j(j) =1.0;

Model aug2dc /all/;

* [testing repository: commented out, the NLP solve; the model is solved using EMP below]
* Solve aug2dc using nlp minimize f;
embeddedCode reshop:
opt: min f x y Eq_1 Eq_2 Eq_3 Eq_4 Eq_5 Def_obj
equ: Nash(opt)
endEmbeddedCode
* ReSHOP syntax needs the ReSHOP EMP solver (JAMS, the default, cannot read it):
option emp = reshop;
solve aug2dc using emp;

display x.l;
display f.l;

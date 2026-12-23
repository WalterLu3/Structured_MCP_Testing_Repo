*! title: Hock and Schittkowski problem 48
*! source: Hock and Schittkowski suite in PrincetonLib (GAMS World), hs048
*! reference: Hock and Schittkowski, Test Examples for Nonlinear Programming Codes, Lecture Notes in Economics and Mathematical Systems 187, Springer (1981)
*! math-type: AVI
*! tags: linear-equations
* Testing repository version of hs048.gms from the Hock and Schittkowski Suite in PrincetonLib
*   (GAMS World, https://github.com/GAMS-dev/gamsworld, commit 3d680c4; MIT licence), a GAMS
*   translation of Vanderbei's AMPL models (https://vanderbei.princeton.edu/ampl/nlmodels/hs/).
* Problem 48 of Hock and Schittkowski: an NLP minimizing obj, with its KKT conditions formed by
*   EMP.
* Reference: Hock, W, and Schittkowski, K, Test Examples for Nonlinear Programming Codes. Lecture
*   Notes in Economics and Mathematical Systems 187, Springer, 1981.
* The NLP solve is commented out. In its place, EMP annotations in ReSHOP syntax put the single
*   minimizing agent in Nash(), so ReSHOP forms its KKT conditions and solves them as an MCP;
*   option emp = reshop is needed for that syntax.
* Change: the objective's last term is squared, (x4 - x5)^2, as in Hock and Schittkowski's problem
*   48; the translation had (x4 - x5), which makes the NLP unbounded (the file's own comment gives
*   the optimal obj = 0).
* Shitkovski AMPL model  (translation to GAMS)

Set I /1*5/;

Variable  x[I], Obj;

Equation Eq_1,Eq_2,Def_obj;


Eq_1..              Sum{i,x[i]}             =e=  5;
Eq_2..              x['3']-2*(x['4']+x['5'])=e= -3;
* [testing repository: corrected, the last term squared as in Hock and Schittkowski's problem 48; the translation had (x4 - x5), which makes the NLP unbounded]
Def_obj..
Obj =e= sqr(x['1']-1)+sqr(x['2']-x['3'])+sqr(x['4']-x['5']);


x.l['1']  =  3;
x.l['2']  =  5;
x.l['3']  = -3;
x.l['4']  =  2;
x.l['5']  = -2;

Model hs048 /all/;
* [testing repository: commented out, the NLP solve; the model is solved using EMP below]
* Solve hs048 using nlp minimaze Obj;
embeddedCode reshop:
opt: min Obj x Eq_1 Eq_2 Def_obj
equ: Nash(opt)
endEmbeddedCode
* ReSHOP syntax needs the ReSHOP EMP solver (JAMS, the default, cannot read it):
option emp = reshop;
solve hs048 using emp;
display x.l  ;
display obj.l;

* optimal     obj =  0

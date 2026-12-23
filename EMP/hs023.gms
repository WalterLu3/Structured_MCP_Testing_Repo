*! title: Hock and Schittkowski problem 23
*! source: Hock and Schittkowski suite in PrincetonLib (GAMS World), hs023
*! reference: Hock and Schittkowski, Test Examples for Nonlinear Programming Codes, Lecture Notes in Economics and Mathematical Systems 187, Springer (1981)
*! math-type: MCP
* Testing repository version of hs023.gms from the Hock and Schittkowski Suite in PrincetonLib
*   (GAMS World, https://github.com/GAMS-dev/gamsworld, commit 3d680c4; MIT licence), a GAMS
*   translation of Vanderbei's AMPL models (https://vanderbei.princeton.edu/ampl/nlmodels/hs/).
* Problem 23 of Hock and Schittkowski: an NLP minimizing obj, with its KKT conditions formed by
*   EMP.
* Reference: Hock, W, and Schittkowski, K, Test Examples for Nonlinear Programming Codes. Lecture
*   Notes in Economics and Mathematical Systems 187, Springer, 1981.
* The NLP solve is commented out. In its place, EMP annotations in ReSHOP syntax put the single
*   minimizing agent in Nash(), so ReSHOP forms its KKT conditions and solves them as an MCP;
*   option emp = reshop is needed for that syntax.
* Shitkovski AMPL model  (translation to GAMS)

Set I /1,2/;

Variable  x[I],Obj;

Equation Eq_1,Eq_2,Eq_3,Eq_4,Eq_5,Def_obj;

Eq_1..       x['1']  + x['2']        =g= 1;
Eq_2..   sqr(x['1']) + sqr(x['2'])   =g= 1;
Eq_3.. 9*sqr(x['1']) + sqr(x['2'])   =g= 9;
Eq_4..   sqr(x['1']) - x['2']        =g= 0;
Eq_5..   sqr(x['2']) - x['1']        =g= 0;

Def_obj.. Obj =e=sqr(x['1']) + sqr(x['2']);


x.lo[I] = -50;
x.up[I] =  50;
x.l['1'] =  3;
x.l['2'] =  1;

* "optimal solution as starting point ";
*x.l['1'] =  1;
*x.l['2'] =  1;

Model hs023 /all/;
* [testing repository: commented out, the NLP solve; the model is solved using EMP below]
* Solve hs023 using nlp minimaze obj;
embeddedCode reshop:
opt: min obj x Eq_1 Eq_2 Eq_3 Eq_4 Eq_5 Def_obj
equ: Nash(opt)
endEmbeddedCode
* ReSHOP syntax needs the ReSHOP EMP solver (JAMS, the default, cannot read it):
option emp = reshop;
solve hs023 using emp;
display x.l  ;
display obj.l;

* optimal obj =  + 2;

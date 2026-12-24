*! title: Hock and Schittkowski problem 13
*! source: Hock and Schittkowski suite in PrincetonLib (GAMS World), hs013
*! reference: Hock and Schittkowski, Test Examples for Nonlinear Programming Codes, Lecture Notes in Economics and Mathematical Systems 187, Springer (1981)
*! math-type: NCP
* Testing repository version of hs013.gms from the Hock and Schittkowski Suite in PrincetonLib
*   (GAMS World, https://github.com/GAMS-dev/gamsworld, commit 3d680c4; MIT licence), a GAMS
*   translation of Vanderbei's AMPL models (https://vanderbei.princeton.edu/ampl/nlmodels/hs/).
* Problem 13 of Hock and Schittkowski: an NLP minimizing obj, with its KKT conditions formed by
*   EMP.
* Reference: Hock, W, and Schittkowski, K, Test Examples for Nonlinear Programming Codes. Lecture
*   Notes in Economics and Mathematical Systems 187, Springer, 1981.
* The NLP solve is commented out. In its place, EMP annotations in ReSHOP syntax put the single
*   minimizing agent in Nash(), so ReSHOP forms its KKT conditions and solves them as an MCP;
*   option emp = reshop is needed for that syntax.
* Shitkovski AMPL model  (translation to GAMS)

Set I /1,2/;

Positive variable  x[I];
Variable            Obj;

Equation Eq_1,Def_obj;

Eq_1..    (1-x['1'])*(1-x['1'])*(1-x['1']) =g= x['2'];
Def_obj.. Obj=e=sqr(x['1']-2)+sqr(x['2']);

x.l['1'] = -2;
x.l['2'] = -2;

* x.l['1'] = 1;
* x.l['2'] = 0;

Model hs013 /all/;
* [testing repository: commented out, the NLP solve; the model is solved using EMP below]
* Solve hs013 using nlp minimaze obj;
embeddedCode reshop:
opt: min obj x Eq_1 Def_obj
equ: Nash(opt)
endEmbeddedCode
* ReSHOP syntax needs the ReSHOP EMP solver (JAMS, the default, cannot read it):
option emp = reshop;
solve hs013 using emp;

display x.l  ;
display obj.l;
*optimal obj =  1

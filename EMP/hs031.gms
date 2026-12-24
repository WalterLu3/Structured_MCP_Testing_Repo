*! title: Hock and Schittkowski problem 31
*! source: Hock and Schittkowski suite in PrincetonLib (GAMS World), hs031
*! reference: Hock and Schittkowski, Test Examples for Nonlinear Programming Codes, Lecture Notes in Economics and Mathematical Systems 187, Springer (1981)
*! math-type: MCP
* Testing repository version of hs031.gms from the Hock and Schittkowski Suite in PrincetonLib
*   (GAMS World, https://github.com/GAMS-dev/gamsworld, commit 3d680c4; MIT licence), a GAMS
*   translation of Vanderbei's AMPL models (https://vanderbei.princeton.edu/ampl/nlmodels/hs/).
* Problem 31 of Hock and Schittkowski: an NLP minimizing obj, with its KKT conditions formed by
*   EMP.
* Reference: Hock, W, and Schittkowski, K, Test Examples for Nonlinear Programming Codes. Lecture
*   Notes in Economics and Mathematical Systems 187, Springer, 1981.
* The NLP solve is commented out. In its place, EMP annotations in ReSHOP syntax put the single
*   minimizing agent in Nash(), so ReSHOP forms its KKT conditions and solves them as an MCP;
*   option emp = reshop is needed for that syntax.
* Shitkovski AMPL model  (translation to GAMS)

Set I /1*3/;

Variable  x[I], Obj;

Equation Eq_1,Def_obj;

Eq_1..      x['1']*x['2']  =g= 1;
Def_obj..   Obj  =e=9*sqr(x['1']) + sqr(x['2']) + 9*sqr(x['3']);

x.lo['1'] =   -10;    x.up['1'] =   10;
x.lo['2'] =     1;    x.up['2'] =   10;
x.lo['3'] =   -10;    x.up['3'] =    1;

x.l['1'] =   1   ;
x.l['2'] =   1   ;
x.l['3'] =   1   ;

*"optimal solution as starting point ";
*x.l['1'] =   0.57735;
*x.l['2'] =   1.73205;
*x.l['3'] =   0;

Model hs031 /all/;
* [testing repository: commented out, the NLP solve; the model is solved using EMP below]
* Solve hs031 using nlp minimaze obj;
embeddedCode reshop:
opt: min obj x Eq_1 Def_obj
equ: Nash(opt)
endEmbeddedCode
* ReSHOP syntax needs the ReSHOP EMP solver (JAMS, the default, cannot read it):
option emp = reshop;
solve hs031 using emp;
display x.l  ;
display obj.l;

* optimal obj =    6          ;

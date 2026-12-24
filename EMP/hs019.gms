*! title: Hock and Schittkowski problem 19
*! source: Hock and Schittkowski suite in PrincetonLib (GAMS World), hs019
*! reference: Hock and Schittkowski, Test Examples for Nonlinear Programming Codes, Lecture Notes in Economics and Mathematical Systems 187, Springer (1981)
*! math-type: MCP
* Testing repository version of hs019.gms from the Hock and Schittkowski Suite in PrincetonLib
*   (GAMS World, https://github.com/GAMS-dev/gamsworld, commit 3d680c4; MIT licence), a GAMS
*   translation of Vanderbei's AMPL models (https://vanderbei.princeton.edu/ampl/nlmodels/hs/).
* Problem 19 of Hock and Schittkowski: an NLP minimizing obj, with its KKT conditions formed by
*   EMP.
* Reference: Hock, W, and Schittkowski, K, Test Examples for Nonlinear Programming Codes. Lecture
*   Notes in Economics and Mathematical Systems 187, Springer, 1981.
* The NLP solve is commented out. In its place, EMP annotations in ReSHOP syntax put the single
*   minimizing agent in Nash(), so ReSHOP forms its KKT conditions and solves them as an MCP;
*   option emp = reshop is needed for that syntax.
* Shitkovski AMPL model  (translation to GAMS)

Set I /1,2/;

Variable  x[I],Obj;

Equation Eq_1,Eq_2,Def_obj;

Eq_1..  sqr(x['1'] - 5) + sqr(x['2'] - 5) =g= 100  ;
Eq_2..  sqr(x['2'] - 5) + sqr(x['1'] - 6) =l= 82.81;

Def_obj..
Obj =e=(x['1']-10)*(x['1']-10)*(x['1']-10)+(x['2']-20)*(x['2']-20)*(x['2']-20);

x.lo['1'] =  13  ;
x.up['1'] = 100  ;
x.lo['2'] =   0  ;
x.up['2'] = 100  ;

x.l['1'] =  20.1;
x.l['2'] =   5.84;

* "optimal solution as starting point \n";
*x.l['1'] =  14.095;
*x.l['2'] =   0.84296079;

Model hs019 /all/;
* [testing repository: commented out, the NLP solve; the model is solved using EMP below]
* Solve hs019 using nlp minimaze obj;
embeddedCode reshop:
opt: min obj x Eq_1 Eq_2 Def_obj
equ: Nash(opt)
endEmbeddedCode
* ReSHOP syntax needs the ReSHOP EMP solver (JAMS, the default, cannot read it):
option emp = reshop;
solve hs019 using emp;

display x.l  ;
display obj.l;

*optimal obj = -6961.81381  ;

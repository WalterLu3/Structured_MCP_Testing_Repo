*! title: Hock and Schittkowski problem 20
*! source: Hock and Schittkowski suite in PrincetonLib (GAMS World), hs020
*! reference: Hock and Schittkowski, Test Examples for Nonlinear Programming Codes, Lecture Notes in Economics and Mathematical Systems 187, Springer (1981)
*! math-type: MCP
*! tags: multiple-solutions
* Testing repository version of hs020.gms from the Hock and Schittkowski Suite in PrincetonLib
*   (GAMS World, https://github.com/GAMS-dev/gamsworld, commit 3d680c4; MIT licence), a GAMS
*   translation of Vanderbei's AMPL models (https://vanderbei.princeton.edu/ampl/nlmodels/hs/).
* Problem 20 of Hock and Schittkowski: an NLP minimizing obj, with its KKT conditions formed by
*   EMP.
* Reference: Hock, W, and Schittkowski, K, Test Examples for Nonlinear Programming Codes. Lecture
*   Notes in Economics and Mathematical Systems 187, Springer, 1981.
* The NLP solve is commented out. In its place, EMP annotations in ReSHOP syntax put the single
*   minimizing agent in Nash(), so ReSHOP forms its KKT conditions and solves them as an MCP;
*   option emp = reshop is needed for that syntax.
* Shitkovski AMPL model  (translation to GAMS)

Set I /1,2/;

Variable  x[I],Obj;

Equation Eq_1,Eq_2,Eq_3,Def_obj;

Def_obj.. Obj =e= 100*sqr(x['2'] - sqr(x['1'])) + sqr(1-x['1']);

Eq_1..              x['1'] + sqr(x['2']) =g= 0;
Eq_2..              sqr(x['1']) + x['2'] =g= 0;
Eq_3..              sqr(x['1']) + sqr(x['2']) =g= 1;

x.lo['1'] = -1/2 ;
x.up['1'] =  1/2 ;

x.l['1'] =  -0;
x.l['2'] =   0;

* "optimal solution as starting point \n";
*x.l['1'] =  1/2;
*x.l['2'] =  1/(2*sqrt(3));

Model hs020 /all/;
* [testing repository: commented out, the NLP solve; the model is solved using EMP below]
* Solve hs020 using nlp minimaze obj;
embeddedCode reshop:
opt: min obj x Eq_1 Eq_2 Eq_3 Def_obj
equ: Nash(opt)
endEmbeddedCode
* ReSHOP syntax needs the ReSHOP EMP solver (JAMS, the default, cannot read it):
option emp = reshop;
solve hs020 using emp;

display x.l  ;
display obj.l;
parameter a; a= -(-81.5+25*sqrt(3));
display a    ;

*optimal obj =  -(-81.5+25*sqrt(3));

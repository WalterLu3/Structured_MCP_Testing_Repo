*! title: Hock and Schittkowski problem 49
*! source: Hock and Schittkowski suite in PrincetonLib (GAMS World), hs049
*! reference: Hock and Schittkowski, Test Examples for Nonlinear Programming Codes, Lecture Notes in Economics and Mathematical Systems 187, Springer (1981)
*! math-type: MCP
*! tags: nonlinear-equations, multiple-solutions
* Testing repository version of hs049.gms from the Hock and Schittkowski Suite in PrincetonLib
*   (GAMS World, https://github.com/GAMS-dev/gamsworld, commit 3d680c4; MIT licence), a GAMS
*   translation of Vanderbei's AMPL models (https://vanderbei.princeton.edu/ampl/nlmodels/hs/).
* Problem 49 of Hock and Schittkowski: an NLP minimizing obj, with its KKT conditions formed by
*   EMP.
* Reference: Hock, W, and Schittkowski, K, Test Examples for Nonlinear Programming Codes. Lecture
*   Notes in Economics and Mathematical Systems 187, Springer, 1981.
* The NLP solve is commented out. In its place, EMP annotations in ReSHOP syntax put the single
*   minimizing agent in Nash(), so ReSHOP forms its KKT conditions and solves them as an MCP;
*   option emp = reshop is needed for that syntax.
* Shitkovski AMPL model  (translation to GAMS)

Set I /1*5/;

Variable  x[I], Obj;

Equation Eq_1,Eq_2,Def_obj;

Def_obj..
Obj =e=sqr(x['1']-x['2'])+sqr(x['3']-1)+sqr(sqr(x['4']-1))+power((x['5']-1),6);

Eq_1.. sum{i$(ord(i) ne card(i)),(x[i] + 3*x['4'])} =e= 7;
Eq_2.. x['3'] + 5*x['5'] =e= 6;

x.l['1']    =10  ;
x.l['2']    = 7  ;
x.l['3']    = 2  ;
x.l['4']    =-3  ;
x.l['5']    = 0.8;

Model hs049 /all/;
* [testing repository: commented out, the NLP solve; the model is solved using EMP below]
* Solve hs049 using nlp minimaze Obj;
embeddedCode reshop:
opt: min Obj x Eq_1 Eq_2 Def_obj
equ: Nash(opt)
endEmbeddedCode
* ReSHOP syntax needs the ReSHOP EMP solver (JAMS, the default, cannot read it):
option emp = reshop;
solve hs049 using emp;
display x.l  ;
display obj.l;

* optimal     obj =  0

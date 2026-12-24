*! title: Hock and Schittkowski problem 50
*! source: Hock and Schittkowski suite in PrincetonLib (GAMS World), hs050
*! reference: Hock and Schittkowski, Test Examples for Nonlinear Programming Codes, Lecture Notes in Economics and Mathematical Systems 187, Springer (1981)
*! math-type: MCP
*! tags: nonlinear-equations
* Testing repository version of hs050.gms from the Hock and Schittkowski Suite in PrincetonLib
*   (GAMS World, https://github.com/GAMS-dev/gamsworld, commit 3d680c4; MIT licence), a GAMS
*   translation of Vanderbei's AMPL models (https://vanderbei.princeton.edu/ampl/nlmodels/hs/).
* Problem 50 of Hock and Schittkowski: an NLP minimizing obj, with its KKT conditions formed by
*   EMP.
* Reference: Hock, W, and Schittkowski, K, Test Examples for Nonlinear Programming Codes. Lecture
*   Notes in Economics and Mathematical Systems 187, Springer, 1981.
* The NLP solve is commented out. In its place, EMP annotations in ReSHOP syntax put the single
*   minimizing agent in Nash(), so ReSHOP forms its KKT conditions and solves them as an MCP;
*   option emp = reshop is needed for that syntax.
* Shitkovski AMPL model  (translation to GAMS)

Set I /1*5/;

Variable  x[I], Obj;

Equation Eq_1,Eq_2,Eq_3,Def_obj;

Eq_1.. x['1'] + 2*x['2'] + 3*x['3'] =e= 6;
Eq_2.. x['2'] + 2*x['3'] + 3*x['4'] =e= 6;
Eq_3.. x['3'] + 2*x['4'] + 3*x['5'] =e= 6;

Def_obj..
       Obj=e= sqr(x['1']-x['2'])+sqr(x['2']-x['3'])
             +sqr(sqr(x['3']-x['4']))
             +sqr(x['4']-x['5'])                    ;


x.l['1']    =  35;
x.l['2']    = -31;
x.l['3']    =  11;
x.l['4']    =   5;
x.l['5']    =  -5;

Model hs050 /all/;
* [testing repository: commented out, the NLP solve; the model is solved using EMP below]
* Solve hs050 using nlp minimaze Obj;
embeddedCode reshop:
opt: min Obj x Eq_1 Eq_2 Eq_3 Def_obj
equ: Nash(opt)
endEmbeddedCode
* ReSHOP syntax needs the ReSHOP EMP solver (JAMS, the default, cannot read it):
option emp = reshop;
solve hs050 using emp;
display x.l  ;
display obj.l;

* optimal     obj =  0

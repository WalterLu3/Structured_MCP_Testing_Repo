*! title: Hock and Schittkowski problem 35
*! source: Hock and Schittkowski suite in PrincetonLib (GAMS World), hs035
*! reference: Hock and Schittkowski, Test Examples for Nonlinear Programming Codes, Lecture Notes in Economics and Mathematical Systems 187, Springer (1981)
*! math-type: LCP
* Testing repository version of hs035.gms from the Hock and Schittkowski Suite in PrincetonLib
*   (GAMS World, https://github.com/GAMS-dev/gamsworld, commit 3d680c4; MIT licence), a GAMS
*   translation of Vanderbei's AMPL models (https://vanderbei.princeton.edu/ampl/nlmodels/hs/).
* Problem 35 of Hock and Schittkowski: an NLP minimizing obj, with its KKT conditions formed by
*   EMP.
* Reference: Hock, W, and Schittkowski, K, Test Examples for Nonlinear Programming Codes. Lecture
*   Notes in Economics and Mathematical Systems 187, Springer, 1981.
* The NLP solve is commented out. In its place, EMP annotations in ReSHOP syntax put the single
*   minimizing agent in Nash(), so ReSHOP forms its KKT conditions and solves them as an MCP;
*   option emp = reshop is needed for that syntax.
* Shitkovski AMPL model  (translation to GAMS)

Set I /1*3/;

Positive Variable  x[I];
Variable            Obj;

Equation Eq_1,Def_obj;

Eq_1..  x['1'] + x['2'] + 2*x['3'] =l= 3;
Def_obj..  Obj=e= 9-8*x['1']-6*x['2']-4*x['3']+2*sqr(x['1'])+2*sqr(x['2'])+
                      sqr(x['3'])+2*x['1']*x['2']+2*x['1']*x['3']         ;

x.l['1'] = 0.5;
x.l['2'] = 0.5;
x.l['3'] = 0.5;

*"optimal solution as starting point ";
*x.l['1'] = 4/3;
*x.l['2'] = 7/9;
*x.l['3'] = 4/9;

Model hs035 /all/;
* [testing repository: commented out, the NLP solve; the model is solved using EMP below]
* Solve hs035 using nlp minimaze Obj;
embeddedCode reshop:
opt: min Obj x Eq_1 Def_obj
equ: Nash(opt)
endEmbeddedCode
* ReSHOP syntax needs the ReSHOP EMP solver (JAMS, the default, cannot read it):
option emp = reshop;
solve hs035 using emp;
display x.l  ;
display obj.l;

* optimal     obj = 1/9
  parameter a;a   = 1/9  ;
  display a;

display a;

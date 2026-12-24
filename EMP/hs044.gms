*! title: Hock and Schittkowski problem 44
*! source: Hock and Schittkowski suite in PrincetonLib (GAMS World), hs044
*! reference: Hock and Schittkowski, Test Examples for Nonlinear Programming Codes, Lecture Notes in Economics and Mathematical Systems 187, Springer (1981)
*! math-type: LCP
*! tags: multiple-solutions
* Testing repository version of hs044.gms from the Hock and Schittkowski Suite in PrincetonLib
*   (GAMS World, https://github.com/GAMS-dev/gamsworld, commit 3d680c4; MIT licence), a GAMS
*   translation of Vanderbei's AMPL models (https://vanderbei.princeton.edu/ampl/nlmodels/hs/).
* Problem 44 of Hock and Schittkowski: an NLP minimizing obj, with its KKT conditions formed by
*   EMP.
* Reference: Hock, W, and Schittkowski, K, Test Examples for Nonlinear Programming Codes. Lecture
*   Notes in Economics and Mathematical Systems 187, Springer, 1981.
* The NLP solve is commented out. In its place, EMP annotations in ReSHOP syntax put the single
*   minimizing agent in Nash(), so ReSHOP forms its KKT conditions and solves them as an MCP;
*   option emp = reshop is needed for that syntax.
* Shitkovski AMPL model  (translation to GAMS)

Set I /1*4/;

Positive Variable  x[I];
         Variable   Obj;

Equation Eq_1   ,
         Eq_2   ,
         Eq_3   ,
         Eq_4   ,
         Eq_5   ,
         Eq_6   ,
         Def_obj;

Def_obj..  Obj=e= x['1']-x['2']-x['3']
                 -x['1']*x['3']
                 +x['1']*x['4']
                 +x['2']*x['3']
                 -x['2']*x['4']       ;


Eq_1.. x['1']   + 2*x['2'] =l= 8 ;
Eq_2.. 4*x['1'] +   x['2'] =l= 12;
Eq_3.. 3*x['1'] + 4*x['2'] =l= 12;
Eq_4.. 2*x['3'] +   x['4'] =l= 8 ;
Eq_5.. x['3']   + 2*x['4'] =l= 8 ;
Eq_6.. x['3']   +   x['4'] =l= 5 ;

x.l['1'] =  0;
x.l['2'] =  0;
x.l['3'] =  0;
x.l['4'] =  0;

* "optimal solution as starting point ";
*x.l['1'] =  0;
*x.l['2'] =  3;
*x.l['3'] =  0;
*x.l['4'] =  4;

Model hs044 /all/;
* [testing repository: commented out, the NLP solve; the model is solved using EMP below]
* Solve hs044 using nlp minimaze Obj;
embeddedCode reshop:
opt: min Obj x Eq_1 Eq_2 Eq_3 Eq_4 Eq_5 Eq_6 Def_obj
equ: Nash(opt)
endEmbeddedCode
* ReSHOP syntax needs the ReSHOP EMP solver (JAMS, the default, cannot read it):
option emp = reshop;
solve hs044 using emp;
display x.l  ;
display obj.l;

* optimal     obj =  -15

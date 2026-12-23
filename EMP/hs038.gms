*! title: Hock and Schittkowski problem 38
*! source: Hock and Schittkowski suite in PrincetonLib (GAMS World), hs038
*! reference: Hock and Schittkowski, Test Examples for Nonlinear Programming Codes, Lecture Notes in Economics and Mathematical Systems 187, Springer (1981)
*! math-type: MCP
*! tags: multiple-solutions
* Testing repository version of hs038.gms from the Hock and Schittkowski Suite in PrincetonLib
*   (GAMS World, https://github.com/GAMS-dev/gamsworld, commit 3d680c4; MIT licence), a GAMS
*   translation of Vanderbei's AMPL models (https://vanderbei.princeton.edu/ampl/nlmodels/hs/).
* Problem 38 of Hock and Schittkowski: an NLP minimizing obj, with its KKT conditions formed by
*   EMP.
* Reference: Hock, W, and Schittkowski, K, Test Examples for Nonlinear Programming Codes. Lecture
*   Notes in Economics and Mathematical Systems 187, Springer, 1981.
* The NLP solve is commented out. In its place, EMP annotations in ReSHOP syntax put the single
*   minimizing agent in Nash(), so ReSHOP forms its KKT conditions and solves them as an MCP;
*   option emp = reshop is needed for that syntax.
* Shitkovski AMPL model  (translation to GAMS)

Set I /1*4/;

Variable  x[I],
           Obj;

Equation
*        Eq_1,
*        Eq_2,
         Def_obj;

         Def_obj.. Obj=e= 100*sqr(x['2']-sqr(x['1']))
                              +sqr(1-x['1'])
                              +90*sqr(x['4']-sqr(x['3']))
                              +sqr(1-x['3'])
                              +10.1*( sqr(x['2']-1)
                              +sqr(x['4']-1))
                              +19.8*(x['2']-1)*(x['4']-1)   ;

*Eq_1..  x['1'] + 2*x['2'] + 2*x['3'] =l= 72;
*Eq_2..  x['1'] + 2*x['2'] + 2*x['3'] =g=  0;


x.lo[I] =-10;
x.up[I] = 10;

x.l['1'] =  -3;
x.l['2'] =  -1;
x.l['3'] =  -3;
x.l['4'] =  -1;

* "optimal solution as starting point ";
*x.l['1'] =  1;
*x.l['2'] =  1;
*x.l['3'] =  1;
*x.l['4'] =  1;

Model hs038 /all/;
* [testing repository: commented out, the NLP solve; the model is solved using EMP below]
* Solve hs038 using nlp minimaze Obj;
embeddedCode reshop:
opt: min Obj x Def_obj
equ: Nash(opt)
endEmbeddedCode
* ReSHOP syntax needs the ReSHOP EMP solver (JAMS, the default, cannot read it):
option emp = reshop;
solve hs038 using emp;
display x.l  ;
display obj.l;

* optimal     obj =    0

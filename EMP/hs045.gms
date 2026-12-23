*! title: Hock and Schittkowski problem 45
*! source: Hock and Schittkowski suite in PrincetonLib (GAMS World), hs045
*! reference: Hock and Schittkowski, Test Examples for Nonlinear Programming Codes, Lecture Notes in Economics and Mathematical Systems 187, Springer (1981)
*! math-type: MCP
* Testing repository version of hs045.gms from the Hock and Schittkowski Suite in PrincetonLib
*   (GAMS World, https://github.com/GAMS-dev/gamsworld, commit 3d680c4; MIT licence), a GAMS
*   translation of Vanderbei's AMPL models (https://vanderbei.princeton.edu/ampl/nlmodels/hs/).
* Problem 45 of Hock and Schittkowski: an NLP minimizing obj, with its KKT conditions formed by
*   EMP.
* Reference: Hock, W, and Schittkowski, K, Test Examples for Nonlinear Programming Codes. Lecture
*   Notes in Economics and Mathematical Systems 187, Springer, 1981.
* The NLP solve is commented out. In its place, EMP annotations in ReSHOP syntax put the single
*   minimizing agent in Nash(), so ReSHOP forms its KKT conditions and solves them as an MCP;
*   option emp = reshop is needed for that syntax.
* Shitkovski AMPL model  (translation to GAMS)

Set I /1*5/;

Positive Variable  x[I];
         Variable   Obj;

Equation
*       Eq_1   ,
        Def_obj;

*Eq_1.. x['1'] + 2*x['2'] =l= 8;
Def_obj.. Obj=e=2-prod{i,(x[i])}/120;
* below string important for GAMS version of model
x.lo[i]   = 0.2        ;
x.up[i]   = ord(i)     ;
x.l[i]     = 0         ;

Model hs045 /all/;
* [testing repository: commented out, the NLP solve; the model is solved using EMP below]
* Solve hs045 using nlp minimaze Obj;
embeddedCode reshop:
opt: min Obj x Def_obj
equ: Nash(opt)
endEmbeddedCode
* ReSHOP syntax needs the ReSHOP EMP solver (JAMS, the default, cannot read it):
option emp = reshop;
solve hs045 using emp;
display x.l  ;
display obj.l;

* optimal     obj =  1

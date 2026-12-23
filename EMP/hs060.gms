*! title: Hock and Schittkowski problem 60
*! source: Hock and Schittkowski suite in PrincetonLib (GAMS World), hs060
*! reference: Hock and Schittkowski, Test Examples for Nonlinear Programming Codes, Lecture Notes in Economics and Mathematical Systems 187, Springer (1981)
*! math-type: MCP
* Testing repository version of hs060.gms from the Hock and Schittkowski Suite in PrincetonLib
*   (GAMS World, https://github.com/GAMS-dev/gamsworld, commit 3d680c4; MIT licence), a GAMS
*   translation of Vanderbei's AMPL models (https://vanderbei.princeton.edu/ampl/nlmodels/hs/).
* Problem 60 of Hock and Schittkowski: an NLP minimizing obj, with its KKT conditions formed by
*   EMP.
* Reference: Hock, W, and Schittkowski, K, Test Examples for Nonlinear Programming Codes. Lecture
*   Notes in Economics and Mathematical Systems 187, Springer, 1981.
* The NLP solve is commented out. In its place, EMP annotations in ReSHOP syntax put the single
*   minimizing agent in Nash(), so ReSHOP forms its KKT conditions and solves them as an MCP;
*   option emp = reshop is needed for that syntax.
$Set N 3
Set I /i1*i%N%/;
Variable x(i) , obj ;

Equation constr1 , Def_obj ;

Def_obj..
obj=e= sqr(x['i1'] - 1      ) +
       sqr(x['i1'] - x['i2']) +
    power((x['i2'] - x['i3']),4)  ;

constr1..  x['i1']*(1+sqr(x['i2']))+power(x['i3'],4)=e=4+3*sqrt(2);

x.lo[i] = -10 ;
x.up[i] =  10 ;

x.l['i1'] = 2 ;
x.l['i2'] = 2 ;
x.l['i3'] = 2 ;

* x[1] := 1.104859024;
* x[2] := 1.196674194;
* x[3] := 1.535262257;
Model hs60 /all/;

* [testing repository: commented out, the NLP solve; the model is solved using EMP below]
* Solve hs60 using nlp minimazing obj;
embeddedCode reshop:
opt: min obj x constr1 Def_obj
equ: Nash(opt)
endEmbeddedCode
* ReSHOP syntax needs the ReSHOP EMP solver (JAMS, the default, cannot read it):
option emp = reshop;
solve hs60 using emp;

display x.l;

obj.l = obj.l - 0.03256820025;

display obj.l ;

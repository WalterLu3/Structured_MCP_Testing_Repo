*! title: Hock and Schittkowski problem 111
*! source: Hock and Schittkowski suite in PrincetonLib (GAMS World), hs111
*! reference: Hock and Schittkowski, Test Examples for Nonlinear Programming Codes, Lecture Notes in Economics and Mathematical Systems 187, Springer (1981)
*! math-type: MCP
*! tags: multiple-solutions
* Testing repository version of hs111.gms from the Hock and Schittkowski Suite in PrincetonLib
*   (GAMS World, https://github.com/GAMS-dev/gamsworld, commit 3d680c4; MIT licence), a GAMS
*   translation of Vanderbei's AMPL models (https://vanderbei.princeton.edu/ampl/nlmodels/hs/).
* Problem 111 of Hock and Schittkowski: an NLP minimizing obj, with its KKT conditions formed by
*   EMP.
* Reference: Hock, W, and Schittkowski, K, Test Examples for Nonlinear Programming Codes. Lecture
*   Notes in Economics and Mathematical Systems 187, Springer, 1981.
* The NLP solve is commented out. In its place, EMP annotations in ReSHOP syntax put the single
*   minimizing agent in Nash(), so ReSHOP forms its KKT conditions and solves them as an MCP;
*   option emp = reshop is needed for that syntax.
$Set N 10
Set i/i1*i%N%/;
Alias(i,k);
Parameter c(i) / i1  -6.089 , i2 -17.164 , i3 -34.054 , i4  -5.914 ,  i5 -24.721 ,
                 i6 -14.986 , i7 -24.100 , i8 -10.708 , i9 -26.662 , i10 -22.179 / ;

Variable x(i) , obj ;
Equation  cons1 , cons2 , cons3 , Def_obj ;

cons1.. exp(x['i1']) +2*exp(x['i2']) +2*exp(x['i3']) +  exp(x['i6']) +exp(x['i10']) =e= 2;
cons2.. exp(x['i4']) +2*exp(x['i5']) +  exp(x['i6']) +  exp(x['i7'])                =e= 1;
cons3.. exp(x['i3']) +  exp(x['i7']) +  exp(x['i8']) +2*exp(x['i9']) +exp(x['i10']) =e= 1;

Def_obj..  obj =e= sum{i,(exp(x[i])*(c[i]+x[i]-log(sum{k,exp(x[k])})))};

x.lo[i] = -100.0 ;
x.up[i] =  100.0 ;
x.l[i]  =   -2.3 ;

Model hs111 /all/ ;

* [testing repository: commented out, the NLP solve; the model is solved using EMP below]
* Solve hs111 using nlp minimazing obj ;
embeddedCode reshop:
opt: min obj x cons1 cons2 cons3 Def_obj
equ: Nash(opt)
endEmbeddedCode
* ReSHOP syntax needs the ReSHOP EMP solver (JAMS, the default, cannot read it):
option emp = reshop;
solve hs111 using emp;

obj.l = obj.l + 47.76109026;

display obj.l;

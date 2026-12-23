*! title: Hock and Schittkowski problem 72
*! source: Hock and Schittkowski suite in PrincetonLib (GAMS World), hs072
*! reference: Hock and Schittkowski, Test Examples for Nonlinear Programming Codes, Lecture Notes in Economics and Mathematical Systems 187, Springer (1981)
*! math-type: NCP
* Testing repository version of hs072.gms from the Hock and Schittkowski Suite in PrincetonLib
*   (GAMS World, https://github.com/GAMS-dev/gamsworld, commit 3d680c4; MIT licence), a GAMS
*   translation of Vanderbei's AMPL models (https://vanderbei.princeton.edu/ampl/nlmodels/hs/).
* Problem 72 of Hock and Schittkowski: an NLP minimizing obj, with its KKT conditions formed by
*   EMP.
* Reference: Hock, W, and Schittkowski, K, Test Examples for Nonlinear Programming Codes. Lecture
*   Notes in Economics and Mathematical Systems 187, Springer, 1981.
* The NLP solve is commented out. In its place, EMP annotations in ReSHOP syntax put the single
*   minimizing agent in Nash(), so ReSHOP forms its KKT conditions and solves them as an MCP;
*   option emp = reshop is needed for that syntax.
$Set N 4
Set I /i1*i%N%/;

$Set M 2
Set J /j1*j%M%/;

Parameter a(j,i) ; a('j1','i1') = 4.0 ;
                   a('j2','i1') = 0.16;
                   a('j1','i2') = 2.25;
                   a('j2','i2') = 0.36;
                   a('j1','i3') = 1.0 ;
                   a('j2','i3') = 0.64;
                   a('j1','i4') = 0.25;
                   a('j2','i4') = 0.64;

Parameter b(j) / j1 0.0401  , j2 0.010085 /;

Variable x(i) , obj ;

Equation constr(j) , ub(i) , Def_obj ;

constr(j).. sum{i,(a[j,i]/x[i])} =l= b[j] ;
ub(i)..     x[i] =l= (5-ord(i))*1.0e5  ;
Def_obj..   obj  =e= 1 + sum{i, x[i] }  ;

x.lo[i] = 0.001 ;
x.l['i1'] = 1  ;
x.l['i2'] = 1  ;
x.l['i3'] = 1  ;
x.l['i4'] = 1  ;

* "optimal solution as starting point \n";
*x.fx['i1'] = 193.4071 ;
*x.fx['i2'] = 179.5475 ;
*x.fx['i3'] = 185.0186 ;
*x.fx['i4'] = 168.7062 ;

Model hs072 /all/;

* [testing repository: commented out, the NLP solve; the model is solved using EMP below]
* Solve hs072 using nlp minimazing obj ;
embeddedCode reshop:
opt: min obj x constr ub Def_obj
equ: Nash(opt)
endEmbeddedCode
* ReSHOP syntax needs the ReSHOP EMP solver (JAMS, the default, cannot read it):
option emp = reshop;
solve hs072 using emp;

obj.l = obj.l - 727.67937;
display x.l;
display obj.l;

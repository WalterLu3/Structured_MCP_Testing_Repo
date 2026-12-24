*! title: Braess's paradox
*! source: Traffic equilibrium models in PrincetonLib (GAMS World), braess
*! math-type: AVI
* Testing repository version of braess.gms from the Traffic Equilibrium models in PrincetonLib
*   (GAMS World, https://github.com/GAMS-dev/gamsworld, commit 3d680c4; MIT licence), a GAMS
*   translation of Vanderbei's AMPL models
*   (https://vanderbei.princeton.edu/ampl/nlmodels/braess/).
* Braess's paradox: the Beckmann program of a traffic equilibrium on a four-node network with
*   demand 6 from a to d and link costs fixed_time + factor*flow.
* Instances (--run, default 1): 1 = the four roads a-b, a-c, b-d, c-d; 2 = with the new road c-b,
*   which lowers the Beckmann objective but raises every traveller's time (the paradox). The
*   original solves both in one run.
* The NLP solve is commented out. In its place, EMP annotations in ReSHOP syntax put the single
*   minimizing agent in Nash(), so ReSHOP forms its KKT conditions, the Wardrop equilibrium
*   conditions, and solves them as an MCP; option emp = reshop is needed for that syntax.
$if not set run $set run 1
* Objective: convex quadratic
* Constraints: linear

Set i /a,b,c,d/;
Alias (j,i);
Set origin(i) /a/;
Set destin(i) /d/;

Set intersect(i) /a,b,c,d/                     ;
Set other(i)                                   ;
other(i)=intersect(i)-origin(i)-destin(i)      ;

parameter demand;   demand=6;

set roads(i,j) /  a.b,  a.c,  b.d,  c.d/ ;

parameter fixed_time(i,j),           factor(i,j);

     fixed_time('a','b')=    50;     factor('a','b')=     1;
     fixed_time('a','c')=     0;     factor('a','c')=    10;
     fixed_time('b','d')=     0;     factor('b','d')=    10;
     fixed_time('c','d')=    50;     factor('c','d')=     1;

Positive variable
            Flow(i,j);
Variable    obj      ;

Equation
      balance(i),
      arrive    ,
      leave     ,
      defobj    ;

defobj..      obj=e= sum{(i,j)$(roads(i,j)),
                     ((fixed_time[i,j]*Flow[i,j])+
                     (1/2*factor[i,j]*sqr(Flow[i,j])))
                    };
leave..    sum((i,j)$(origin(i) and roads(i,j)),Flow[i,j])=e=demand;
arrive..   sum((i,j)$(destin(j) and roads(i,j)),Flow[i,j])=e=demand;
balance(i)$other(i)..
           sum(j$(roads(i,j)),Flow[i,j])=e=sum(j$(roads(j,i)),Flow[j,i]);
model braess /all/;

$ifThen %run%==2
**********************************************
*  If new road 'c.b' will be build
**********************************************
set new(i,j) /c.b/;
roads(i,j)=roads(i,j)+new(i,j);
fixed_time('c','b')=    10;     factor('c','b')=     1;
$endIf

* [testing repository: commented out, the NLP solve; the model is solved using EMP below]
* solve braess using nlp minimizing obj;
embeddedCode reshop:
opt: min obj Flow balance arrive leave defobj
equ: Nash(opt)
endEmbeddedCode
* ReSHOP syntax needs the ReSHOP EMP solver (JAMS, the default, cannot read it):
option emp = reshop;
solve braess using emp;

file demo /output/;  put demo;
$ifThen %run%==1


Put "   Before new road is build"; Put /;
Put "obj        = ",        obj.l:20:10;  Put /;
Put "---------------------------"; Put /;
Put "  start    finish     flow "; Put /;
Put "  point    point           "; Put /;
Put "---------------------------"; Put /;
Loop(i,Loop(j$(roads(i,j)),
Put "   ", Put i.tl:5, Put "=>  ", Put j.tl:1,Put flow.l(i,j):12:2, Put /;
    );     );
$else

Put /;Put "   With new road 'b=>c'   "; Put /;
Put "obj        = ",        obj.l:20:10;  Put /;
Put "---------------------------"; Put /;
Put "  start    finish     flow "; Put /;
Put "  point    point           "; Put /;
Put "---------------------------"; Put /;
Loop(i,Loop(j$(roads(i,j)),
Put "   ", Put i.tl:5, Put "=>  ", Put j.tl:1,Put flow.l(i,j):12:2, Put /;
    );     );
$endIf

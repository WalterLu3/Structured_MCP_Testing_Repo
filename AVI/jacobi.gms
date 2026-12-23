*! title: Asynchronous Jacobi Methods
*! source: GAMS Model Library, jacobi (SEQ=329)
*! tags: linear-equations, scalable
$title Asynchronous Jacobi Methods (JACOBI,SEQ=329)
* Testing repository version of JACOBI from the GAMS Model Library (SEQ=329, GAMS 54.3).
* The test problem is the linear system lin, which the library file solves
* first as the big problem and then by serial, parallel and asynchronous
* Gauss-Seidel and Jacobi schemes with timings. Only that first solve is kept;
* the options --parts and --iters, used only by the schemes, are removed.
* Option --dimension (default 50; --vars in the library file) sets the number of variables.

$onText
This example outlines procedures for implementing various serial and
parallel iterative schemes. For simplicity, a system of linear equations
is selected. This schema extends naturally to other problem types like
nonlinear systems and mixed complementarity problems.

We will implement various ways to solve the problem:

   Gauss Seidel      serial
   Jacobi - parallel sub problems
   Gauss-Seidel      Asynchronous


Bertsekas, D P, and Tsitsiklis, J N, Parallel and distributed
computation: numerical methods. Prentice-Hall, Inc., Upper Saddle
River, NJ, USA, 1989.

Keywords: mixed complementarity problem, Jacobi method, Gauss Seidel method,
          parallel algorithms, dynamic programming, distributed algorithms,
          mathematics
$offText

$ifE %system.gamsversion%<231 $abort Version too old! Need 231 or higher
$eolCom //

$setDDList dimension              // acceptable double dash parameters
$if not set dimension $set dimension 50 // number of variables
$if not errorfree $abort wrong double dash parameters: --dimension=n

Set i 'problem size' / i1*i%dimension% /;

Alias (i,j);

Variable x(i);

Equation e(i);

Parameter A(i,j), b(i);

e(i).. sum(j, A(i,j)*x(j)) =e= b(i);

Model lin / e.x /;

b(i)   = 1;
A(i,i) = 1;
A(i,j)$(not sameas(i,j)) = 0.001;

solve lin using mcp;

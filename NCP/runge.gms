*! title: One-variable Runge problem as an NCP from seven starting points
*! source: MCPLIB, runge
*! reference: Dirkse and Ferris, Optimization Methods and Software 5 (1995) 319-345
* Testing repository version of runge.gms from MCPLIB (Dirkse and Ferris 1995; Michael Ferris's master copy, December 2026).
* Source: not recorded in the MCPLIB file.
* The solves are instances: the file runs as in MCPLIB up to the selected solve, skipping the solves before it, and stops after it.
* Instances, selected with --run (default 1):
*   run=1  x = 1
*   run=2  x = 2
*   run=3  x = 4
*   run=4  x = 8
*   run=5  x = 16
*   run=6  x = 32
*   run=7  x = 64
$if not set run $set run 1
$ifE (%run%<1)or(%run%>7) $abort --run must be between 1 and 7
* GAMS program for testing path solver on Runge problem

positive variables
  x ;

equations
  feas feasibility ;

feas..   5000*x/((1+x**2)**2) =G= 0 ;

model runge /feas.x/ ;

x.l = 1 ;  
$if %run% == 1 solve runge using mcp ;
$if %run% == 1 $exit
display x.l ;

x.l = 2 ;  
$if %run% == 2 solve runge using mcp ;
$if %run% == 2 $exit
display x.l ;

x.l = 4 ;  
$if %run% == 3 solve runge using mcp ;
$if %run% == 3 $exit
display x.l ;

x.l = 8 ;  
$if %run% == 4 solve runge using mcp ;
$if %run% == 4 $exit
display x.l ;

x.l = 16 ;  
$if %run% == 5 solve runge using mcp ;
$if %run% == 5 $exit
display x.l ;

x.l = 32 ;  
$if %run% == 6 solve runge using mcp ;
$if %run% == 6 $exit
display x.l ;

x.l = 64 ;  
$if %run% == 7 solve runge using mcp ;
display x.l ;
$ontext
$offtext



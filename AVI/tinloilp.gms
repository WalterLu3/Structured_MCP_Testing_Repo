*! title: Elastoplastic analysis of a 234-member double-layer truss (Tin-Loi)
*! source: MCPLIB, tinloilp
*! reference: Dirkse and Ferris, Optimization Methods and Software 5 (1995) 319-345
* Testing repository version of tinloilp.gms from MCPLIB (Dirkse and Ferris 1995; Michael Ferris's master copy, December 2026).
* Source: F. Tin-Loi, 29 Sep 98 (comments below).
* The four solves are instances; each runs the solves before it, as in MCPLIB, since each
* variant changes the data of the one before and starts from its solution.
* Solver statistics (time, iterations, status) recorded in summary are commented out.
* Solver limits commented out.
* Instances, selected with --run (default 1):
*   run=1  sdpl: perfect plasticity
*   run=2  sdkh: with kinematic hardening (H set)
*   run=3  ea: elastic analysis (hardening 0, ro fixed)
*   run=4  la: the limit analysis LP, as its KKT conditions
$if not set run $set run 1
$ifE (%run%<1)or(%run%>4) $abort --run must be between 1 and 4
* ex3_sta1.gms (T, cm)
* SD : Perfect plasticity, isotropic hardening, kinematic hardening
* Elastic, plastic
* No bounds
* Double layer truss
*
* 2-d and 3-d trusses, tension positive
* F. Tin-Loi : 29 Sep 98

* z-freedom for top nodes
*
*             0    0    0    0
*
*          0    9    12   15    0
*
*       0    22   25   28   31    0
*
*     0   36   39   42   45   48    0
*
*       0    53   56   59   62    0
*
*          0   69    72   75    0
*
*             0    0    0    0

* Members  234
* Nodes     64
* Dof      162

$onlisting offsymxref offsymlist
option sysout=off, solprint=off;
option limrow = 0, limcol = 0;
* [testing repository: commented out, a solver limit]
* option iterlim = 10000;
option decimals = 7;

sets
  dof     'No. structure dof'               / d1*d162 /
  members 'No. members'                     / m1*m234 /
  yield   'No. yield functions per member'  / y1*y2 /
  LC      'No. load cases per cycle'        / c1*c20 /

  mdof    'No. member dof'                  / f1*f6 /
  proj    'Truss coord projections'         / dx,dy,dz /;

alias
  (yield,yield1);

set top(members)  / m1*m30, m52*m81, m103*m132 /;
set bot(members)  / m31*m51, m82*m102, m133*m153 /;
set dia(members)  / m154*m234 /;

scalar E      'Young modulus'     / 2000 /;
scalar sigma  'Yield limit'       / 3 /;

parameter A(members);
  A(members) = 15;

parameter F(LC,dof)
  / c2.d9    1.6
    c3.d12   1.6
    c4.d15   1.6
    c5.d22   1.6
    c6.d25   1.6
    c7.d28   1.6
    c8.d31   1.6
    c9.d36   1.6
    c10.d39  1.6
    c11.d42  1.6
    c12.d45  1.6
    c13.d48  1.6
    c14.d53  1.6
    c15.d56  1.6
    c16.d59  1.6
    c17.d62  1.6
    c18.d69  1.6
    c19.d72  1.6
    c20.d75  1.6  /;

parameter N(members,yield);
  N(members,"y1") = 1.0;
  N(members,"y2") = -1.0;

parameter truss(members,proj)  x y z projections
  / m1*m51.dx       300
    m1*m51.dy         0
    m1*m51.dz         0
    m52*m102.dx    -150
    m52*m102.dy     259.8076212
    m52*m102.dz       0
    m103*m153.dx    150
    m103*m153.dy    259.8076212
    m103*m153.dz      0
    m154*m180.dx      0
    m154*m180.dy    173.2050808
    m154*m180.dz    244.9489741
    m181*m207.dx    150
    m181*m207.dy    -86.6025403
    m181*m207.dz    244.9489741
    m208*m234.dx   -150
    m208*m234.dy    -86.6025403
    m208*m234.dz    244.9489741 /;

table lv(members,mdof)      location vectors
           f1    f2    f3    f4    f5    f6
     m1     0     0     0     1     2     0
     m2     1     2     0     3     4     0
     m3     3     4     0     0     0     0
     m4     5     6     0     7     8     9
     m5     7     8     9    10    11    12
     m6    10    11    12    13    14    15
     m7    13    14    15    16    17     0
     m8    18    19     0    20    21    22
     m9    20    21    22    23    24    25
    m10    23    24    25    26    27    28
    m11    26    27    28    29    30    31
    m12    29    30    31    32    33     0
    m13     0     0     0    34    35    36
    m14    34    35    36    37    38    39
    m15    37    38    39    40    41    42
    m16    40    41    42    43    44    45
    m17    43    44    45    46    47    48
    m18    46    47    48     0     0     0
    m19    49    50     0    51    52    53
    m20    51    52    53    54    55    56
    m21    54    55    56    57    58    59
    m22    57    58    59    60    61    62
    m23    60    61    62    63    64     0
    m24    65    66     0    67    68    69
    m25    67    68    69    70    71    72
    m26    70    71    72    73    74    75
    m27    73    74    75    76    77     0
    m28     0     0     0    78    79     0
    m29    78    79     0    80    81     0
    m30    80    81     0     0     0     0
    m31    82    83    84    85    86    87
    m32    85    86    87    88    89    90
    m33    88    89    90    91    92    93
    m34    94    95    96    97    98    99
    m35    97    98    99   100   101   102
    m36   100   101   102   103   104   105
    m37   103   104   105   106   107   108
    m38   109   110   111   112   113   114
    m39   112   113   114   115   116   117
    m40   115   116   117   118   119   120
    m41   118   119   120   121   122   123
    m42   121   122   123   124   125   126
    m43   127   128   129   130   131   132
    m44   130   131   132   133   134   135
    m45   133   134   135   136   137   138
    m46   136   137   138   139   140   141
    m47   142   143   144   145   146   147
    m48   145   146   147   148   149   150
    m49   148   149   150   151   152   153
    m50   154   155   156   157   158   159
    m51   157   158   159   160   161   162
    m52     0     0     0     5     6     0
    m53     1     2     0     7     8     9
    m54     3     4     0    10    11    12
    m55     0     0     0    13    14    15
    m56     5     6     0    18    19     0
    m57     7     8     9    20    21    22
    m58    10    11    12    23    24    25
    m59    13    14    15    26    27    28
    m60    16    17     0    29    30    31
    m61    18    19     0     0     0     0
    m62    20    21    22    34    35    36
    m63    23    24    25    37    38    39
    m64    26    27    28    40    41    42
    m65    29    30    31    43    44    45
    m66    32    33     0    46    47    48
    m67    34    35    36    49    50     0
    m68    37    38    39    51    52    53
    m69    40    41    42    54    55    56
    m70    43    44    45    57    58    59
    m71    46    47    48    60    61    62
    m72     0     0     0    63    64     0
    m73    51    52    53    65    66     0
    m74    54    55    56    67    68    69
    m75    57    58    59    70    71    72
    m76    60    61    62    73    74    75
    m77    63    64     0    76    77     0
    m78    67    68    69     0     0     0
    m79    70    71    72    78    79     0
    m80    73    74    75    80    81     0
    m81    76    77     0     0     0     0
    m82    82    83    84    94    95    96
    m83    85    86    87    97    98    99
    m84    88    89    90   100   101   102
    m85    91    92    93   103   104   105
    m86    94    95    96   109   110   111
    m87    97    98    99   112   113   114
    m88   100   101   102   115   116   117
    m89   103   104   105   118   119   120
    m90   106   107   108   121   122   123
    m91   112   113   114   127   128   129
    m92   115   116   117   130   131   132
    m93   118   119   120   133   134   135
    m94   121   122   123   136   137   138
    m95   124   125   126   139   140   141
    m96   130   131   132   142   143   144
    m97   133   134   135   145   146   147
    m98   136   137   138   148   149   150
    m99   139   140   141   151   152   153
   m100   145   146   147   154   155   156
   m101   148   149   150   157   158   159
   m102   151   152   153   160   161   162
   m103     0     0     0     7     8     9
   m104     1     2     0    10    11    12
   m105     3     4     0    13    14    15
   m106     0     0     0    16    17     0
   m107     5     6     0    20    21    22
   m108     7     8     9    23    24    25
   m109    10    11    12    26    27    28
   m110    13    14    15    29    30    31
   m111    16    17     0    32    33     0
   m112    18    19     0    34    35    36
   m113    20    21    22    37    38    39
   m114    23    24    25    40    41    42
   m115    26    27    28    43    44    45
   m116    29    30    31    46    47    48
   m117    32    33     0     0     0     0
   m118     0     0     0    49    50     0
   m119    34    35    36    51    52    53
   m120    37    38    39    54    55    56
   m121    40    41    42    57    58    59
   m122    43    44    45    60    61    62
   m123    46    47    48    63    64     0
   m124    49    50     0    65    66     0
   m125    51    52    53    67    68    69
   m126    54    55    56    70    71    72
   m127    57    58    59    73    74    75
   m128    60    61    62    76    77     0
   m129    65    66     0     0     0     0
   m130    67    68    69    78    79     0
   m131    70    71    72    80    81     0
   m132    73    74    75     0     0     0
   m133    82    83    84    97    98    99
   m134    85    86    87   100   101   102
   m135    88    89    90   103   104   105
   m136    91    92    93   106   107   108
   m137    94    95    96   112   113   114
   m138    97    98    99   115   116   117
   m139   100   101   102   118   119   120
   m140   103   104   105   121   122   123
   m141   106   107   108   124   125   126
   m142   109   110   111   127   128   129
   m143   112   113   114   130   131   132
   m144   115   116   117   133   134   135
   m145   118   119   120   136   137   138
   m146   121   122   123   139   140   141
   m147   127   128   129   142   143   144
   m148   130   131   132   145   146   147
   m149   133   134   135   148   149   150
   m150   136   137   138   151   152   153
   m151   142   143   144   154   155   156
   m152   145   146   147   157   158   159
   m153   148   149   150   160   161   162
   m154     0     0     0    82    83    84
   m155     1     2     0    85    86    87
   m156     3     4     0    88    89    90
   m157     0     0     0    91    92    93
   m158     5     6     0    94    95    96
   m159     7     8     9    97    98    99
   m160    10    11    12   100   101   102
   m161    13    14    15   103   104   105
   m162    16    17     0   106   107   108
   m163    18    19     0   109   110   111
   m164    20    21    22   112   113   114
   m165    23    24    25   115   116   117
   m166    26    27    28   118   119   120
   m167    29    30    31   121   122   123
   m168    32    33     0   124   125   126
   m169    34    35    36   127   128   129
   m170    37    38    39   130   131   132
   m171    40    41    42   133   134   135
   m172    43    44    45   136   137   138
   m173    46    47    48   139   140   141
   m174    51    52    53   142   143   144
   m175    54    55    56   145   146   147
   m176    57    58    59   148   149   150
   m177    60    61    62   151   152   153
   m178    67    68    69   154   155   156
   m179    70    71    72   157   158   159
   m180    73    74    75   160   161   162
   m181     5     6     0    82    83    84
   m182     7     8     9    85    86    87
   m183    10    11    12    88    89    90
   m184    13    14    15    91    92    93
   m185    18    19     0    94    95    96
   m186    20    21    22    97    98    99
   m187    23    24    25   100   101   102
   m188    26    27    28   103   104   105
   m189    29    30    31   106   107   108
   m190     0     0     0   109   110   111
   m191    34    35    36   112   113   114
   m192    37    38    39   115   116   117
   m193    40    41    42   118   119   120
   m194    43    44    45   121   122   123
   m195    46    47    48   124   125   126
   m196    49    50     0   127   128   129
   m197    51    52    53   130   131   132
   m198    54    55    56   133   134   135
   m199    57    58    59   136   137   138
   m200    60    61    62   139   140   141
   m201    65    66     0   142   143   144
   m202    67    68    69   145   146   147
   m203    70    71    72   148   149   150
   m204    73    74    75   151   152   153
   m205     0     0     0   154   155   156
   m206    78    79     0   157   158   159
   m207    80    81     0   160   161   162
   m208     7     8     9    82    83    84
   m209    10    11    12    85    86    87
   m210    13    14    15    88    89    90
   m211    16    17     0    91    92    93
   m212    20    21    22    94    95    96
   m213    23    24    25    97    98    99
   m214    26    27    28   100   101   102
   m215    29    30    31   103   104   105
   m216    32    33     0   106   107   108
   m217    34    35    36   109   110   111
   m218    37    38    39   112   113   114
   m219    40    41    42   115   116   117
   m220    43    44    45   118   119   120
   m221    46    47    48   121   122   123
   m222     0     0     0   124   125   126
   m223    51    52    53   127   128   129
   m224    54    55    56   130   131   132
   m225    57    58    59   133   134   135
   m226    60    61    62   136   137   138
   m227    63    64     0   139   140   141
   m228    67    68    69   142   143   144
   m229    70    71    72   145   146   147
   m230    73    74    75   148   149   150
   m231    76    77     0   151   152   153
   m232    78    79     0   154   155   156
   m233    80    81     0   157   158   159
   m234     0     0     0   160   161   162

* Generate C
parameter
  C(members,dof)      'Structure C',
  mC(members,mdof)    'Elements C',
  L(members)          'Bar lengths',
  ll(members), mm(members), nn(members);

  L(members) = sqrt(sqr(truss(members,"dx"))
    +sqr(truss(members,"dy"))+sqr(truss(members,"dz")));
  ll(members) = truss(members,"dx")/L(members);
  mm(members) = truss(members,"dy")/L(members);
  nn(members) = truss(members,"dz")/L(members);
  mC(members,"f1") = -ll(members);
  mC(members,"f2") = -mm(members);
  mC(members,"f3") = -nn(members);
  mC(members,"f4") = ll(members);
  mC(members,"f5") = mm(members);
  mC(members,"f6") = nn(members);

loop(members,
  loop(dof,
    loop(mdof$(ord(dof) eq lv(members,mdof)),
      C(members,dof) = mC(members,mdof);
    );
  );
);

* display L;
* display C;

parameter S(members);
  S(members) = E*A(members)/L(members);

parameter R(members,yield);
  R(members,yield) = sigma*A(members);

parameter H(members,yield,yield);

variables
  obj                    'Objective function',
  xi                     'SD factor'
  ro1(members)           'Selfstress member forces',
  Qe(LC,members)         'Purely elastic member forces for each LC',
  ue(LC,dof)             'Purely elastic displacemnts for each LC',
  lambda1(members,yield) 'Plastic multipliers for eta1';

positive variables
  xi,lambda1;

equations
  cost,
  phi1(LC,members,yield),
  selfstr1(dof),
  equilF(LC,dof),
  compatF(LC,members);

cost ..
  obj =e= -xi;

phi1(LC,members,yield) ..
  N(members,yield)*Qe(LC,members) + N(members,yield)*ro1(members)
  - sum(yield1,H(members,yield,yield1)*lambda1(members,yield1))
  - R(members,yield) =l= 0;

selfstr1(dof) ..
  sum(members,C(members,dof)*ro1(members)) =e= 0;

equilF(LC,dof) ..
  sum(members,C(members,dof)*Qe(LC,members)) - xi*F(LC,dof) =e= 0;

compatF(LC,members) ..
  Qe(LC,members) - S(members)*sum(dof,C(members,dof)*ue(LC,dof)) =e= 0;

parameter summary(*,*)  solution summary;

*** Shakedown analysis perfect plasticity
H(members,yield1,yield) = 0;
model sdpl /all/;
* solve sdpl using lp minimizing obj;


alias(members,a_members);
alias(LC,a_LC);
alias(dof,a_dof);
alias(yield,a_yield);


equations
    d_xi,
    d_ro1(a_members),
    d_Qe(a_LC,a_members),
    d_ue(a_LC,a_dof),
    d_lambda1(a_members,a_yield);

variables
    m_compatF(LC,members),
    m_selfstr1(dof),
    m_equilF(LC,dof);

negative variables
    m_phi1(LC,members,yield);


d_xi .. -1

 -SUM((lc,dof),m_equilf(lc,dof)*(-f(lc,dof))) 

 =g= 0;

d_ro1(a_members) .. 

 -SUM((yield,lc),m_phi1(lc,a_members,yield)*n(a_members,yield
 ))

 -SUM(dof,m_selfstr1(dof)*c(a_members,dof)) 

 =e= 0;

d_Qe(a_LC,a_members) .. 

 -m_compatf(a_lc,a_members)

 -SUM(yield,m_phi1(a_lc,a_members,yield)*n(a_members,yield)
 )

 -SUM(dof,m_equilf(a_lc,dof)*c(a_members,dof)) 

 =e= 0;

d_ue(a_LC,a_dof) .. 

 -SUM(members,m_compatf(a_lc,members)*(-s(members)*(c(members
 ,a_dof)))) 

 =e= 0;

d_lambda1(a_members,a_yield)$sum(yield$H(a_members,yield,a_yield),1) .. 
* d_lambda1(a_members,a_yield) ..

 -SUM((yield,lc),m_phi1(lc,a_members,yield)*(-(H(a_members,yield,a_yield)))) 

 =g= 0;


model m_sdpl /
    d_xi.xi,
    d_ro1.ro1,
    d_Qe.Qe,
    d_ue.ue,
    d_lambda1.lambda1,
    compatF.m_compatF,
    phi1.m_phi1,
    selfstr1.m_selfstr1,
    equilF.m_equilF
/;


solve m_sdpl using mcp;
$if %run% == 1 $exit


summary("sdpl","xi") = xi.l;
* [testing repository: commented out, solver statistics]
* summary("sdpl","resusd") = m_sdpl.resusd;
* summary("sdpl","iters") = m_sdpl.iterusd;
* summary("sdpl","status") = m_sdpl.solvestat;

*** Shakedown analysis kinematic hardening plasticity
H(members,"y1","y1") = 0.1*E*A(members)/L(members);
H(members,"y2","y2") = 0.1*E*A(members)/L(members);
H(members,"y1","y2") = -0.1*E*A(members)/L(members);
H(members,"y2","y1") = -0.1*E*A(members)/L(members);
* solve sdpl using lp minimizing obj;
solve m_sdpl using mcp;
$if %run% == 2 $exit

summary("sdkh","xi") = xi.l;
* [testing repository: commented out, solver statistics]
* summary("sdkh","resusd") = m_sdpl.resusd;
* summary("sdkh","iters") = m_sdpl.iterusd;
* summary("sdkh","status") = m_sdpl.solvestat;

*** Elastic analysis
H(members,yield1,yield) = 0;
ro1.fx(members) = 0;
* solve sdpl using lp minimizing obj;

* MCF:  using PATH 4.0, a bunch of zero rows/cols, remove
m_selfstr1.fx(dof) = 0;
solve m_sdpl using mcp;
$if %run% == 3 $exit

summary("ea","xi") = xi.l;
* [testing repository: commented out, solver statistics]
* summary("ea","resusd") = m_sdpl.resusd;
* summary("ea","iters") = m_sdpl.iterusd;
* summary("ea","status") = m_sdpl.solvestat;

*** Limit analysis - perfectly plastic
variables
  Lro(Lc,members);
equations
  Lphi(LC,members,yield),
  Lself(LC,dof);

Lphi(LC,members,yield) ..
  N(members,yield)*Qe(LC,members) + N(members,yield)*Lro(LC,members)
  - R(members,yield) =l= 0;
Lself(LC,dof) ..
  sum(members,C(members,dof)*Lro(LC,members)) =e= 0;

model la /cost,Lphi,Lself,equilF,compatF/;
* solve la using lp minimizing obj;

equations
    d_Lro(a_Lc,a_members);

variables
    m_Lself(LC,dof);


d_Lro(a_Lc,a_members) .. 

 -SUM(yield,m_phi1(a_lc,a_members,yield)*n(a_members,yield)
 )

 -SUM(dof,m_lself(a_lc,dof)*c(a_members,dof)) 

 =e= 0;


model m_la /
    d_xi.xi,
    d_Qe.Qe,
    d_ue.ue,
    d_Lro.Lro,
    compatF.m_compatF,
    Lphi.m_phi1,
    Lself.m_Lself,
    equilF.m_equilF
/;


solve m_la using mcp;

summary("la","xi") = xi.l;
* [testing repository: commented out, solver statistics]
* summary("la","resusd") = m_la.resusd;
* summary("la","iters") = m_la.iterusd;
* summary("la","status") = m_la.solvestat;

*** Results
display summary;

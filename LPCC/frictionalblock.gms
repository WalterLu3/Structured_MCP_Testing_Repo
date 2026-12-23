*! title: Frictional block assembly with six data sets (Ferris and Tin-Loi)
*! source: MPECLib (GAMS World), frictionalblock
*! reference: Ferris and Tin-Loi (MPECLib changelog, 4 Jan 2002): a frictional block assembly. MPECLib's references.md gives a paper on military airlift (KORBX) for frictionalblock, which does not describe it
* Testing repository version of misc/frictionalblock.gms, misc/fr_genct.gms, misc/fr_block1-6.dat
*   from MPECLib (GAMS World, https://github.com/GAMS-dev/gamsworld, commit 3d680c4; MIT licence).
* MPECLib instances: frictionalblock_1, frictionalblock_2, frictionalblock_3, frictionalblock_4,
*   frictionalblock_5, frictionalblock_6.
* Source: Ferris and Tin-Loi (MPECLib changelog, 4 Jan 2002): a frictional block assembly.
*   MPECLib's references.md gives a paper on military airlift (KORBX) for frictionalblock, which
*   does not describe it.
* MPECLib's option --case is --run; the six data files and fr_genct.gms are folded in.
* Instances, selected with --run (default 1):
*   run=1  data fr_block1.dat (frictionalblock_1)
*   run=2  data fr_block2.dat (frictionalblock_2)
*   run=3  data fr_block3.dat (frictionalblock_3)
*   run=4  data fr_block4.dat (frictionalblock_4)
*   run=5  data fr_block5.dat (frictionalblock_5)
*   run=6  data fr_block6.dat (frictionalblock_6)
$if not set run $set run 1
$ifE (%run%<1)or(%run%>6) $abort --run must be between 1 and 6
set dof             /f1*f3/;
set datain          /typ,e1*e6/;
set resolve         /t,n,mw/;
set block;
set contact;
parameter data(block,datain);

$if set run $goto caseset

$error "you must $set the case"
$exit

$label caseset
$ifThen %run% == 1
* --- begin fr_block1.dat (folded in from the MPECLib data file)
set block           /b1*b33/;
set contact         /c1*c83/;

table data(block,datain)
    typ e1  e2  e3  e4  e5  e6
b1  3       1   7   12
b2  1   7   2   8   14  13
b3  1   8   3   9   16  15
b4  1   9   4   10  18  17
b5  1   10  5   11  20  19
b6  3   11  6       21
b7  2       12  13  22  27  26
b8  2   22  14  15  23  29  28
b9  2   23  16  17  24  31  30
b10 2   24  18  19  25  33  32
b11 2   25  20  21      35  34
b12 3       26  36  41
b13 2   36  27  28  37  43  42
b14 2   37  29  30  38  45  44
b15 2   38  31  32  39  47  46
b16 2   39  33  34  40  49  48
b17 3   40  35      50
b18 2       41  42  51  56  55
b19 2   51  43  44  52  58  57
b20 2   52  45  46  53  60  59
b21 2   53  47  48  54  62  61
b22 2   54  49  50      64  63
b23 3       55  65  70
b24 2   65  56  57  66  72  71
b25 2   66  58  59  67  74  73
b26 2   67  60  61  68  76  75
b27 2   68  62  63  69  78  77
b28 3   69  64      79
b29 2       70  71  80
b30 2   80  72  73  81
b31 2   81  74  75  82
b32 2   82  76  77  83
b33 2   83  78  79
;
* --- end fr_block1.dat
$elseIf %run% == 2
* --- begin fr_block2.dat (folded in from the MPECLib data file)
set block	    /b1*b55/;
set contact         /c1*c141/;

table data(block,datain)
    typ e1  e2  e3  e4  e5  e6
b1  3       1   7   12
b2  1   7   2   8   14  13
b3  1   8   3   9   16  15
b4  1   9   4   10  18  17
b5  1   10  5   11  20  19
b6  3   11  6       21
b7  2       12  13  22  27  26
b8  2   22  14  15  23  29  28
b9  2   23  16  17  24  31  30
b10 2   24  18  19  25  33  32
b11 2   25  20  21      35  34
b12 3       26  36  41
b13 2   36  27  28  37  43  42
b14 2   37  29  30  38  45  44
b15 2   38  31  32  39  47  46
b16 2   39  33  34  40  49  48
b17 3   40  35      50
b18 2       41  42  51  56  55
b19 2   51  43  44  52  58  57
b20 2   52  45  46  53  60  59
b21 2   53  47  48  54  62  61
b22 2   54  49  50      64  63
b23 3       55  65  70
b24 2   65  56  57  66  72  71
b25 2   66  58  59  67  74  73
b26 2   67  60  61  68  76  75
b27 2   68  62  63  69  78  77
b28 3   69  64      79
b29 2       70  71  80  85  84
b30 2   80  72  73  81  87  86
b31 2   81  74  75  82  89  88
b32 2   82  76  77  83  91  90
b33 2   83  78  79      93  92
b34 3       84  94  99
b35 2   94  85  86  95  101 100
b36 2   95  87  88  96  103 102
b37 2   96  89  90  97  105 104
b38 2   97  91  92  98  107 106
b39 3   98  93      108
b40 2       99  100 109 114 113
b41 2   109 101 102 110 116 115
b42 2   110 103 104 111 118 117
b43 2   111 105 106 112 120 119
b44 2   112 107 108     122 121
b45 3       113 123 128
b46 2   123 114 115 124 130 129
b47 2   124 116 117 125 132 131
b48 2   125 118 119 126 134 133
b49 2   126 120 121 127 136 135
b50 3   127 122     137
b51 2       128 129 138
b52 2   138 130 131 139
b53 2   139 132 133 140
b54 2   140 134 135 141
b55 2   141 136 137
;
* --- end fr_block2.dat
$elseIf %run% == 3
* --- begin fr_block3.dat (folded in from the MPECLib data file)
set block           /b1*b46/;
set contact         /c1*c102/;

table data(block,datain)
    typ e1  e2  e3  e4  e5  e6
b1  1       1   5   9   8
b2  1   5   2   6   11  10
b3  1   6   3   7   13  12
b4  1   7   4       15  14
b5  3       8   16  20
b6  2   16  9   10  17  22  21
b7  2   17  11  12  18  24  23
b8  2   18  13  14  19  26  25
b9  3   19  15      27
b10 2       20  21  28  32  31
b11 2   28  22  23  29      33
b12 2   29  24  25  30  34
b13 2   30  26  27      36  35
b14 3       31  37  39
b15 2   37  32  33      41  40
b16 2       34  35  38  43  42
b17 3   38  36      44
b18 2       39  40  45  48  47
b19 3   45  41      49
b20 3       42  46  50
b21 2   46  43  44      52  51
b22 3       47  53  55
b23 2   53  48  49      57  56
b24 2       50  51  54  59  58
b25 3   54  52      60
b26 2       55  56  61  64  63
b27 3   61  57      65
b28 3       58  62  66
b29 2   62  59  60      68  67
b30 3       63  69  71
b31 2   69  64  65      73  72
b32 2       66  67  70  75  74
b33 3   70  68      76
b34 2       71  72  77  81  80
b35 2   77  73      78  83  82
b36 2   78      74  79  85  84
b37 2   79  75  76      87  86
b38 3       80  88  92
b39 2   88  81  82  89  94  93
b40 2   89  83  84  90  96  95
b41 2   90  85  86  91  98  97
b42 3   91  87      99
b43 2       92  93  100
b44 2   100 94  95  101
b45 2   101 96  97  102
b46 2   102 98  99
;
* --- end fr_block3.dat
$elseIf %run% == 4
* --- begin fr_block4.dat (folded in from the MPECLib data file)
set block           /b1*b55/;
set contact         /c1*c116/;

table data(block,datain)
    typ e1  e2  e3  e4  e5  e6
b1  3       1   7   12
b2  1   7   2   8   14  13
b3  1   8   3   9   16  15
b4  1   9   4   10  18  17
b5  1   10  5   11  20  19
b6  3   11  6       21
b7  2       12  13  22  27  26
b8  2   22  14  15  23  29  28
b9  2   23  16  17  24  31  30
b10 2   24  18  19  25  33  32
b11 2   25  20  21      35  34
b12 3       26  36  41
b13 2   36  27  28  37      42
b14 2   37  29  30  38  43
b15 2   38  31  32  39      44
b16 2   39  33  34  40  45
b17 3   40  35      46
b18 2       41  42      48  47
b19 2       43  44      50  49
b20 2       45  46      52  51
b21 3       47  53  56
b22 3   53  48      57
b23 3       49  54  58
b24 3   54  50      59
b25 3       51  55  60
b26 3   55  52      61
b27 2       56  57      63  62
b28 2       58  59      65  64
b29 2       60  61      67  66
b30 3       62  68  71
b31 3   68  63      72
b32 3       64  69  73
b33 3   69  65      74
b34 3       66  70  75
b35 3   70  67      76
b36 2       71  72      78  77
b37 2       73  74      80  79
b38 2       75  76      82  81
b39 3       77  83  88
b40 2   83  78      84  90  89
b41 2   84      79  85  92  91
b42 2   85  80      86  94  93
b43 2   86      81  87  96  95
b44 3   87  82      97
b45 2       88  89  98  103 102
b46 2   98  90  91  99  105 104
b47 2   99  92  93  100 107 106
b48 2   100 94  95  101 109 108
b49 2   101 96  97      111 110
b50 3       102 112
b51 2   112 103 104 113
b52 2   113 105 106 114
b53 2   114 107 108 115
b54 2   115 109 110 116
b55 3   116 111
;
* --- end fr_block4.dat
$elseIf %run% == 5
* --- begin fr_block5.dat (folded in from the MPECLib data file)
set block           /b1*b61/;
set contact         /c1*c120/;

table data(block,datain)
    typ e1  e2  e3  e4  e5  e6
b1  3       1   5   8
b2  1   5   2   6   10  9
b3  1   6   3   7   12  11
b4  3   7   4       13
b5  2       8   9   14  17  16
b6  2   14  10  11  15  19  18
b7  2   15  12  13      21  20
b8  3       16  22  25
b9  2   22  17  18  23      26
b10 2   23  19  20  24  27
b11 3   24  21      28
b12 2       25  26      30  29
b13 2       27  28      32  31
b14 3       29  33  35
b15 3   33  30      36
b16 3       31  34  37
b17 3   34  32      38
b18 2       35  36      40  39
b19 2       37  38      42  41
b20 3       39  43  45
b21 3   43  40      46
b22 3       41  44  47
b23 3   44  42      48
b24 2       45  46      50  49
b25 2       47  48      52  51
b26 3       49  53  56
b27 2   53  50      54  58  57
b28 2   54      51  55  60  59
b29 3   55  52      61
b30 2       56  57  62  65  64
b31 2   62  58  59  63  67  66
b32 2   63  60  61      69  68
b33 3       64  70  73
b34 2   70  65  66  71      74
b35 2   71  67  68  72  75
b36 3   72  69      76
b37 2       73  74      78  77
b38 2       75  76      80  79
b39 3       77  81  83
b40 3   81  78      84
b41 3       79  82  85
b42 3   82  80      86
b43 2       83  84      88  87
b44 2       85  86      90  89
b45 3       87  91  93
b46 3   91  88      94
b47 3       89  92  95
b48 3   92  90      96
b49 2       93  94      98  97
b50 2       95  96      100 99
b51 3       97  101 104
b52 2   101 98      102 106 105
b53 2   102     99  103 108 107
b54 3   103 100     109
b55 2       104 105 110 113 112
b56 2   110 106 107 111 115 114
b57 2   111 108 109     117 116
b58 3       112 118
b59 2   118 113 114 119
b60 2   119 115 116 120
b61 3   120 117
;
* --- end fr_block5.dat
$elseIf %run% == 6
* --- begin fr_block6.dat (folded in from the MPECLib data file)
set block           /b1*b146/;
set contact         /c1*c345/;

table data(block,datain)
      typ e1  e2  e3  e4  e5  e6
b1    3       1   9   16
b2    1   9   2   10  18  17
b3    1   10  3   11  20  19
b4    1   11  4   12  22  21
b5    1   12  5   13  24  23
b6    1   13  6   14  26  25
b7    1   14  7   15  28  27
b8    3   15  8       29
b9    2       16  17  30  37  36
b10   2   30  18  19  31  39  38
b11   2   31  20  21  32  41  40
b12   2   32  22  23  33  43  42
b13   2   33  24  25  34  45  44
b14   2   34  26  27  35  47  46
b15   2   35  28  29      49  48
b16   3       36  50  57
b17   2   50  37  38  51  59  58
b18   2   51  39  40  52  61  60
b19   2   52  41  42  53  63  62
b20   2   53  43  44  54  65  64
b21   2   54  45  46  55  67  66
b22   2   55  47  48  56  69  68
b23   3   56  49      70
b24   2       57  58  71  78  77
b25   2   71  59  60  72      79
b26   2   72  61  62  73  80
b27   2   73  63  64  74  82  81
b28   2   74  65  66  75      83
b29   2   75  67  68  76  84
b30   2   76  69  70      86  85
b31   3       77  87  90
b32   2   87  78  79      92  91
b33   2       80  81  88  94  93
b34   2   88  82  83      96  95
b35   2       84  85  89  98  97
b36   3   89  86      99
b37   2       90  91  100 105 104
b38   3   100 92      106
b39   3       93  101 107
b40   2   101 94  95  102 109 108
b41   3   102 96      110
b42   3       97  103 111
b43   2   103 98  99      113 112
b44   3       104 114 117
b45   2   114 105 106     119 118
b46   2       107 108 115 121 120
b47   2   115 109 110     123 122
b48   2       111 112 116 125 124
b49   3   116 113     126
b50   2       117 118 127 132 131
b51   3   127 119     133
b52   3       120 128 134
b53   2   128 121 122 129 136 135
b54   3   129 123     137
b55   3       124 130 138
b56   2   130 125 126     140 139
b57   3       131 141 144
b58   2   141 132 133     146 145
b59   2       134 135 142 148 147
b60   2   142 136 137     150 149
b61   2       138 139 143 152 151
b62   3   143 140     153
b63   2       144 145 154 161 160
b64   2   154 146     155 163 162
b65   2   155     147 156 165 164
b66   2   156 148 149 157 167 166
b67   2   157 150     158 169 168
b68   2   158     151 159 171 170
b69   2   159 152 153     173 172
b70   3       160 174 181
b71   2   174 161 162 175 183 182
b72   2   175 163 164 176 185 184
b73   2   176 165 166 177 187 186
b74   2   177 167 168 178 189 188
b75   2   178 169 170 179 191 190
b76   2   179 171 172 180 193 192
b77   3   180 173     194
b78   2       181 182 195 202 201
b79   2   195 183 184 196     203
b80   2   196 185 186 197 204
b81   2   197 187 188 198 206 205
b82   2   198 189 190 199     207
b83   2   199 191 192 200 208
b84   2   200 193 194     210 209
b85   3       201 211 214
b86   2   211 202 203     216 215
b87   2       204 205 212 218 217
b88   2   212 206 207     220 219
b89   2       208 209 213 222 221
b90   3   213 210     223
b91   2       214 215 224 229 228
b92   3   224 216     230
b93   3       217 225 231
b94   2   225 218 219 226 233 232
b95   3   226 220     234
b96   3       221 227 235
b97   2   227 222 223     237 236
b98   3       228 238 241
b99   2   238 229 230     243 242
b100  2       231 232 239 245 244
b101  2   239 233 234     247 246
b102  2       235 236 240 249 248
b103  3   240 237     250
b104  2       241 242 251 256 255
b105  3   251 243     257
b106  3       244 252 258
b107  2   252 245 246 253 260 259
b108  3   253 247     261
b109  3       248 254 262
b110  2   254 249 250     264 263
b111  3       255 265 268
b112  2   265 256 257     270 269
b113  2       258 259 266 272 271
b114  2   266 260 261     274 273
b115  2       262 263 267 276 275
b116  3   267 264     277
b117  2       268 269 278 285 284
b118  2   278 270     279 287 286
b119  2   279     271 280 289 288
b120  2   280 272 273 281 291 290
b121  2   281 274     282 293 292
b122  2   282     275 283 295 294
b123  2   283 276 277     297 296
b124  3       284 298 305
b125  2   298 285 286 299 307 306
b126  2   299 287 288 300 309 308
b127  2   300 289 290 301 311 310
b128  2   301 291 292 302 313 312
b129  2   302 293 294 303 315 314
b130  2   303 295 296 304 317 316
b131  3   304 297     318
b132  2       305 306 319 326 325
b133  2   319 307 308 320 328 327
b134  2   320 309 310 321 330 329
b135  2   321 311 312 322 332 331
b136  2   322 313 314 323 334 333
b137  2   323 315 316 324 336 335
b138  2   324 317 318     338 337
b139  3       325 339
b140  2   339 326 327 340
b141  2   340 328 329 341
b142  2   341 330 331 342
b143  2   342 332 333 343
b144  2   343 334 335 344
b145  2   344 336 337 345
b146  3   345 338
;
* --- end fr_block6.dat
$endIf

$if defined block $goto alldefined

$error "you must $set the case to a valid value"
$exit

$label alldefined
$setglobal lx 4
$setglobal ly 1.75

parameter CT(block,dof,contact,resolve);
* --- begin fr_genct.gms (folded in from the MPECLib include file)
$offlisting
* If new elements are generated, just update element,
* eltype and elct

set element(datain) /e1*e6/,
    eltype          /one,two,three/;

parameter elct(eltype,dof,element,resolve) /
one.f1.e1.n -1
one.f2.e1.t 1
one.f1.e2.t -1
one.f2.e2.n -1
one.f1.e3.n 1
one.f2.e3.t -1
one.f1.e4.t 1
one.f2.e4.n 1
one.f1.e5.t 1
one.f2.e5.n 1
two.f1.e1.n -1
two.f2.e1.t 1
two.f1.e2.t -1
two.f2.e2.n -1
two.f1.e3.t -1
two.f2.e3.n -1
two.f1.e4.n 1
two.f2.e4.t -1
two.f1.e5.t 1
two.f2.e5.n 1
two.f1.e6.t 1
two.f2.e6.n 1
three.f1.e1.n -1
three.f2.e1.t 1
three.f1.e2.t -1
three.f2.e2.n -1
three.f1.e3.n 1
three.f2.e3.t -1
three.f1.e4.t 1
three.f2.e4.n 1
/;

elct('one','f3','e1','t')  = %lx%/2;
elct('one','f3','e1','mw') = %ly%/2;
elct('one','f3','e2','t')  = -%ly%/2;
elct('one','f3','e2','mw') = -%lx%/2;
elct('one','f3','e3','t')  = -%lx%/2;
elct('one','f3','e3','mw') = -%ly%/2;
elct('one','f3','e4','t')  = -%ly%/2;
elct('one','f3','e4','n')  = %lx%/2;
elct('one','f3','e4','mw') = %lx%/4;
elct('one','f3','e5','t')  = -%ly%/2;
elct('one','f3','e5','n')  = -%lx%/4;
elct('one','f3','e5','mw') = %lx%/4;

elct('two','f3','e1','t')  = -%lx%/2;
elct('two','f3','e1','mw') = %ly%/2;
elct('two','f3','e2','t')  = -%ly%/2;
elct('two','f3','e2','n')  = %lx%/4;
elct('two','f3','e2','mw') = -%lx%/4;
elct('two','f3','e3','t')  = -%ly%/2;
elct('two','f3','e3','n')  = -%lx%/4;
elct('two','f3','e3','mw') = -%lx%/4;
elct('two','f3','e4','t')  = -%lx%/2;
elct('two','f3','e4','mw') = -%ly%/2;
elct('two','f3','e5','t')  = -%ly%/2;
elct('two','f3','e5','n')  = %lx%/4;
elct('two','f3','e5','mw') = %lx%/4;
elct('two','f3','e6','t')  = -%ly%/2;
elct('two','f3','e6','n')  = -%lx%/4;
elct('two','f3','e6','mw') = %lx%/4;

elct('three','f3','e1','t')  = -%lx%/4;
elct('three','f3','e1','mw') = %ly%/2;
elct('three','f3','e2','t')  = -%ly%/2;
elct('three','f3','e2','mw') = -%lx%/4;
elct('three','f3','e3','t')  = -%lx%/4;
elct('three','f3','e3','mw') = -%ly%/2;
elct('three','f3','e4','t')  = -%ly%/2;
elct('three','f3','e4','mw') = %lx%/4;

set current(contact),
    type(eltype);

loop(block,
  type(eltype) = yes$(ord(eltype) eq data(block,'typ'));
  loop(element,
    current(contact) = yes$(ord(contact) eq data(block,element));
    ct(block,dof,current,resolve) =
      sum(type,elct(type,dof,element,resolve));
  )
);

$onlisting
* --- end fr_genct.gms
* display CT;

parameter fL(block,dof);
fL(block,'f1') = 0.5$(data(block,'typ') eq 3)
    + 1$(data(block,'typ') ne 3);

parameter f0(block,dof);
f0(block,'f2') = -0.5$(data(block,'typ') eq 3)
    - 1$(data(block,'typ') ne 3);

scalar
  pi    Pi
  phi   Friction angle
  phi0  Normality         /0/
  psi   Toppling angle    /45/;

pi = 4*arctan(1);
phi  = arctan(0.65);
phi0 = phi0*pi/180;
* setting phi0 to phi gives an LP
* phi0 = phi;
psi  = psi*pi/180;

set contype contact type /sp,sm,rp,rm/;

parameter NT(contype,resolve);
  NT('sp','t') = cos(phi);
  NT('sp','n') = -sin(phi);
  NT('sm','t') = -cos(phi);
  NT('sm','n') = -sin(phi);
  NT('rp','n') = -sin(psi);
  NT('rp','mw') = cos(psi);
  NT('rm','n') = -sin(psi);
  NT('rm','mw') = -cos(psi);

parameter V(resolve,contype);
  V('t','sp') = cos(phi0);
  V('t','sm') = -cos(phi0);
  V('n','sp') = -sin(phi0);
  V('n','sm') = -sin(phi0);
  V('n','rp') = -sin(psi);
  V('n','rm') = -sin(psi);
  V('mw','rp') = cos(psi);
  V('mw','rm') = -cos(psi);

free variable obj;
variables
  alpha,u(block,dof),lambda(contact,contype),x(contact,resolve);

positive variables
  lambda;

equation cost;
equations
  eq1,eq2(contact,resolve),eq3(block,dof),eq4(contact,contype);


eq1 ..
  sum((block,dof),fL(block,dof)*u(block,dof)) - 1
  =e= 0;

eq2(contact,resolve) ..
  - sum((block,dof),CT(block,dof,contact,resolve)*u(block,dof))
  + sum(contype,V(resolve,contype)*lambda(contact,contype))
  =e= 0;

eq3(block,dof) ..
  - alpha*fL(block,dof)
  + sum((contact,resolve),CT(block,dof,contact,resolve)*x(contact,resolve))
  - f0(block,dof)
  =e= 0;

eq4(contact,contype) ..
  - sum(resolve,NT(contype,resolve)*x(contact,resolve))
  =g= 0;

cost..
  obj =e= alpha;

model mpecblock / cost, eq1.alpha, eq2.x, eq3.u, eq4.lambda /;

solve mpecblock using mpec minimizing obj;

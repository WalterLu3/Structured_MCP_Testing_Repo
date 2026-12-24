*! title: Two-country model, four firm types with multinationals, 19 by 19 endowment grid
*! source: MCPLIB, box
*! reference: Dirkse and Ferris, Optimization Methods and Software 5 (1995) 319-345
*! math-type: NCP
*! tags: fixed-vars
* Testing repository version of box.gms from MCPLIB (Dirkse and Ferris 1995; Michael Ferris's master copy, December 2026).
* Source: not recorded in the MCPLIB file.
* The solves are instances: the file runs as in MCPLIB up to the selected solve, earlier
* solves included (they give it its starting point), and stops after it.
* The file solves the model on a 19 by 19 grid of endowments (scenario SC = column, R = row),
* going up and down the columns, each solve starting from the one before.
* Solver limits and option files are commented out.
* Instances, selected with --run (default 1):
*   run=1  grid point 1 in the order solved (column 1)
*   run=2  grid point 2 in the order solved (column 1)
*   run=3  grid point 3 in the order solved (column 1)
*   run=4  grid point 4 in the order solved (column 1)
*   run=5  grid point 5 in the order solved (column 1)
*   run=6  grid point 6 in the order solved (column 1)
*   run=7  grid point 7 in the order solved (column 1)
*   run=8  grid point 8 in the order solved (column 1)
*   run=9  grid point 9 in the order solved (column 1)
*   run=10  grid point 10 in the order solved (column 1)
*   run=11  grid point 11 in the order solved (column 1)
*   run=12  grid point 12 in the order solved (column 1)
*   run=13  grid point 13 in the order solved (column 1)
*   run=14  grid point 14 in the order solved (column 1)
*   run=15  grid point 15 in the order solved (column 1)
*   run=16  grid point 16 in the order solved (column 1)
*   run=17  grid point 17 in the order solved (column 1)
*   run=18  grid point 18 in the order solved (column 1)
*   run=19  grid point 19 in the order solved (column 1)
*   run=20  grid point 20 in the order solved (column 2)
*   run=21  grid point 21 in the order solved (column 2)
*   run=22  grid point 22 in the order solved (column 2)
*   run=23  grid point 23 in the order solved (column 2)
*   run=24  grid point 24 in the order solved (column 2)
*   run=25  grid point 25 in the order solved (column 2)
*   run=26  grid point 26 in the order solved (column 2)
*   run=27  grid point 27 in the order solved (column 2)
*   run=28  grid point 28 in the order solved (column 2)
*   run=29  grid point 29 in the order solved (column 2)
*   run=30  grid point 30 in the order solved (column 2)
*   run=31  grid point 31 in the order solved (column 2)
*   run=32  grid point 32 in the order solved (column 2)
*   run=33  grid point 33 in the order solved (column 2)
*   run=34  grid point 34 in the order solved (column 2)
*   run=35  grid point 35 in the order solved (column 2)
*   run=36  grid point 36 in the order solved (column 2)
*   run=37  grid point 37 in the order solved (column 2)
*   run=38  grid point 38 in the order solved (column 2)
*   run=39  grid point 39 in the order solved (column 3)
*   run=40  grid point 40 in the order solved (column 3)
*   run=41  grid point 41 in the order solved (column 3)
*   run=42  grid point 42 in the order solved (column 3)
*   run=43  grid point 43 in the order solved (column 3)
*   run=44  grid point 44 in the order solved (column 3)
*   run=45  grid point 45 in the order solved (column 3)
*   run=46  grid point 46 in the order solved (column 3)
*   run=47  grid point 47 in the order solved (column 3)
*   run=48  grid point 48 in the order solved (column 3)
*   run=49  grid point 49 in the order solved (column 3)
*   run=50  grid point 50 in the order solved (column 3)
*   run=51  grid point 51 in the order solved (column 3)
*   run=52  grid point 52 in the order solved (column 3)
*   run=53  grid point 53 in the order solved (column 3)
*   run=54  grid point 54 in the order solved (column 3)
*   run=55  grid point 55 in the order solved (column 3)
*   run=56  grid point 56 in the order solved (column 3)
*   run=57  grid point 57 in the order solved (column 3)
*   run=58  grid point 58 in the order solved (column 4)
*   run=59  grid point 59 in the order solved (column 4)
*   run=60  grid point 60 in the order solved (column 4)
*   run=61  grid point 61 in the order solved (column 4)
*   run=62  grid point 62 in the order solved (column 4)
*   run=63  grid point 63 in the order solved (column 4)
*   run=64  grid point 64 in the order solved (column 4)
*   run=65  grid point 65 in the order solved (column 4)
*   run=66  grid point 66 in the order solved (column 4)
*   run=67  grid point 67 in the order solved (column 4)
*   run=68  grid point 68 in the order solved (column 4)
*   run=69  grid point 69 in the order solved (column 4)
*   run=70  grid point 70 in the order solved (column 4)
*   run=71  grid point 71 in the order solved (column 4)
*   run=72  grid point 72 in the order solved (column 4)
*   run=73  grid point 73 in the order solved (column 4)
*   run=74  grid point 74 in the order solved (column 4)
*   run=75  grid point 75 in the order solved (column 4)
*   run=76  grid point 76 in the order solved (column 4)
*   run=77  grid point 77 in the order solved (column 5)
*   run=78  grid point 78 in the order solved (column 5)
*   run=79  grid point 79 in the order solved (column 5)
*   run=80  grid point 80 in the order solved (column 5)
*   run=81  grid point 81 in the order solved (column 5)
*   run=82  grid point 82 in the order solved (column 5)
*   run=83  grid point 83 in the order solved (column 5)
*   run=84  grid point 84 in the order solved (column 5)
*   run=85  grid point 85 in the order solved (column 5)
*   run=86  grid point 86 in the order solved (column 5)
*   run=87  grid point 87 in the order solved (column 5)
*   run=88  grid point 88 in the order solved (column 5)
*   run=89  grid point 89 in the order solved (column 5)
*   run=90  grid point 90 in the order solved (column 5)
*   run=91  grid point 91 in the order solved (column 5)
*   run=92  grid point 92 in the order solved (column 5)
*   run=93  grid point 93 in the order solved (column 5)
*   run=94  grid point 94 in the order solved (column 5)
*   run=95  grid point 95 in the order solved (column 5)
*   run=96  grid point 96 in the order solved (column 6)
*   run=97  grid point 97 in the order solved (column 6)
*   run=98  grid point 98 in the order solved (column 6)
*   run=99  grid point 99 in the order solved (column 6)
*   run=100  grid point 100 in the order solved (column 6)
*   run=101  grid point 101 in the order solved (column 6)
*   run=102  grid point 102 in the order solved (column 6)
*   run=103  grid point 103 in the order solved (column 6)
*   run=104  grid point 104 in the order solved (column 6)
*   run=105  grid point 105 in the order solved (column 6)
*   run=106  grid point 106 in the order solved (column 6)
*   run=107  grid point 107 in the order solved (column 6)
*   run=108  grid point 108 in the order solved (column 6)
*   run=109  grid point 109 in the order solved (column 6)
*   run=110  grid point 110 in the order solved (column 6)
*   run=111  grid point 111 in the order solved (column 6)
*   run=112  grid point 112 in the order solved (column 6)
*   run=113  grid point 113 in the order solved (column 6)
*   run=114  grid point 114 in the order solved (column 6)
*   run=115  grid point 115 in the order solved (column 7)
*   run=116  grid point 116 in the order solved (column 7)
*   run=117  grid point 117 in the order solved (column 7)
*   run=118  grid point 118 in the order solved (column 7)
*   run=119  grid point 119 in the order solved (column 7)
*   run=120  grid point 120 in the order solved (column 7)
*   run=121  grid point 121 in the order solved (column 7)
*   run=122  grid point 122 in the order solved (column 7)
*   run=123  grid point 123 in the order solved (column 7)
*   run=124  grid point 124 in the order solved (column 7)
*   run=125  grid point 125 in the order solved (column 7)
*   run=126  grid point 126 in the order solved (column 7)
*   run=127  grid point 127 in the order solved (column 7)
*   run=128  grid point 128 in the order solved (column 7)
*   run=129  grid point 129 in the order solved (column 7)
*   run=130  grid point 130 in the order solved (column 7)
*   run=131  grid point 131 in the order solved (column 7)
*   run=132  grid point 132 in the order solved (column 7)
*   run=133  grid point 133 in the order solved (column 7)
*   run=134  grid point 134 in the order solved (column 8)
*   run=135  grid point 135 in the order solved (column 8)
*   run=136  grid point 136 in the order solved (column 8)
*   run=137  grid point 137 in the order solved (column 8)
*   run=138  grid point 138 in the order solved (column 8)
*   run=139  grid point 139 in the order solved (column 8)
*   run=140  grid point 140 in the order solved (column 8)
*   run=141  grid point 141 in the order solved (column 8)
*   run=142  grid point 142 in the order solved (column 8)
*   run=143  grid point 143 in the order solved (column 8)
*   run=144  grid point 144 in the order solved (column 8)
*   run=145  grid point 145 in the order solved (column 8)
*   run=146  grid point 146 in the order solved (column 8)
*   run=147  grid point 147 in the order solved (column 8)
*   run=148  grid point 148 in the order solved (column 8)
*   run=149  grid point 149 in the order solved (column 8)
*   run=150  grid point 150 in the order solved (column 8)
*   run=151  grid point 151 in the order solved (column 8)
*   run=152  grid point 152 in the order solved (column 8)
*   run=153  grid point 153 in the order solved (column 9)
*   run=154  grid point 154 in the order solved (column 9)
*   run=155  grid point 155 in the order solved (column 9)
*   run=156  grid point 156 in the order solved (column 9)
*   run=157  grid point 157 in the order solved (column 9)
*   run=158  grid point 158 in the order solved (column 9)
*   run=159  grid point 159 in the order solved (column 9)
*   run=160  grid point 160 in the order solved (column 9)
*   run=161  grid point 161 in the order solved (column 9)
*   run=162  grid point 162 in the order solved (column 9)
*   run=163  grid point 163 in the order solved (column 9)
*   run=164  grid point 164 in the order solved (column 9)
*   run=165  grid point 165 in the order solved (column 9)
*   run=166  grid point 166 in the order solved (column 9)
*   run=167  grid point 167 in the order solved (column 9)
*   run=168  grid point 168 in the order solved (column 9)
*   run=169  grid point 169 in the order solved (column 9)
*   run=170  grid point 170 in the order solved (column 9)
*   run=171  grid point 171 in the order solved (column 9)
*   run=172  grid point 172 in the order solved (column 10)
*   run=173  grid point 173 in the order solved (column 10)
*   run=174  grid point 174 in the order solved (column 10)
*   run=175  grid point 175 in the order solved (column 10)
*   run=176  grid point 176 in the order solved (column 10)
*   run=177  grid point 177 in the order solved (column 10)
*   run=178  grid point 178 in the order solved (column 10)
*   run=179  grid point 179 in the order solved (column 10)
*   run=180  grid point 180 in the order solved (column 10)
*   run=181  grid point 181 in the order solved (column 10)
*   run=182  grid point 182 in the order solved (column 10)
*   run=183  grid point 183 in the order solved (column 10)
*   run=184  grid point 184 in the order solved (column 10)
*   run=185  grid point 185 in the order solved (column 10)
*   run=186  grid point 186 in the order solved (column 10)
*   run=187  grid point 187 in the order solved (column 10)
*   run=188  grid point 188 in the order solved (column 10)
*   run=189  grid point 189 in the order solved (column 10)
*   run=190  grid point 190 in the order solved (column 10)
*   run=191  grid point 191 in the order solved (column 11)
*   run=192  grid point 192 in the order solved (column 11)
*   run=193  grid point 193 in the order solved (column 11)
*   run=194  grid point 194 in the order solved (column 11)
*   run=195  grid point 195 in the order solved (column 11)
*   run=196  grid point 196 in the order solved (column 11)
*   run=197  grid point 197 in the order solved (column 11)
*   run=198  grid point 198 in the order solved (column 11)
*   run=199  grid point 199 in the order solved (column 11)
*   run=200  grid point 200 in the order solved (column 11)
*   run=201  grid point 201 in the order solved (column 11)
*   run=202  grid point 202 in the order solved (column 11)
*   run=203  grid point 203 in the order solved (column 11)
*   run=204  grid point 204 in the order solved (column 11)
*   run=205  grid point 205 in the order solved (column 11)
*   run=206  grid point 206 in the order solved (column 11)
*   run=207  grid point 207 in the order solved (column 11)
*   run=208  grid point 208 in the order solved (column 11)
*   run=209  grid point 209 in the order solved (column 11)
*   run=210  grid point 210 in the order solved (column 12)
*   run=211  grid point 211 in the order solved (column 12)
*   run=212  grid point 212 in the order solved (column 12)
*   run=213  grid point 213 in the order solved (column 12)
*   run=214  grid point 214 in the order solved (column 12)
*   run=215  grid point 215 in the order solved (column 12)
*   run=216  grid point 216 in the order solved (column 12)
*   run=217  grid point 217 in the order solved (column 12)
*   run=218  grid point 218 in the order solved (column 12)
*   run=219  grid point 219 in the order solved (column 12)
*   run=220  grid point 220 in the order solved (column 12)
*   run=221  grid point 221 in the order solved (column 12)
*   run=222  grid point 222 in the order solved (column 12)
*   run=223  grid point 223 in the order solved (column 12)
*   run=224  grid point 224 in the order solved (column 12)
*   run=225  grid point 225 in the order solved (column 12)
*   run=226  grid point 226 in the order solved (column 12)
*   run=227  grid point 227 in the order solved (column 12)
*   run=228  grid point 228 in the order solved (column 12)
*   run=229  grid point 229 in the order solved (column 13)
*   run=230  grid point 230 in the order solved (column 13)
*   run=231  grid point 231 in the order solved (column 13)
*   run=232  grid point 232 in the order solved (column 13)
*   run=233  grid point 233 in the order solved (column 13)
*   run=234  grid point 234 in the order solved (column 13)
*   run=235  grid point 235 in the order solved (column 13)
*   run=236  grid point 236 in the order solved (column 13)
*   run=237  grid point 237 in the order solved (column 13)
*   run=238  grid point 238 in the order solved (column 13)
*   run=239  grid point 239 in the order solved (column 13)
*   run=240  grid point 240 in the order solved (column 13)
*   run=241  grid point 241 in the order solved (column 13)
*   run=242  grid point 242 in the order solved (column 13)
*   run=243  grid point 243 in the order solved (column 13)
*   run=244  grid point 244 in the order solved (column 13)
*   run=245  grid point 245 in the order solved (column 13)
*   run=246  grid point 246 in the order solved (column 13)
*   run=247  grid point 247 in the order solved (column 13)
*   run=248  grid point 248 in the order solved (column 14)
*   run=249  grid point 249 in the order solved (column 14)
*   run=250  grid point 250 in the order solved (column 14)
*   run=251  grid point 251 in the order solved (column 14)
*   run=252  grid point 252 in the order solved (column 14)
*   run=253  grid point 253 in the order solved (column 14)
*   run=254  grid point 254 in the order solved (column 14)
*   run=255  grid point 255 in the order solved (column 14)
*   run=256  grid point 256 in the order solved (column 14)
*   run=257  grid point 257 in the order solved (column 14)
*   run=258  grid point 258 in the order solved (column 14)
*   run=259  grid point 259 in the order solved (column 14)
*   run=260  grid point 260 in the order solved (column 14)
*   run=261  grid point 261 in the order solved (column 14)
*   run=262  grid point 262 in the order solved (column 14)
*   run=263  grid point 263 in the order solved (column 14)
*   run=264  grid point 264 in the order solved (column 14)
*   run=265  grid point 265 in the order solved (column 14)
*   run=266  grid point 266 in the order solved (column 14)
*   run=267  grid point 267 in the order solved (column 15)
*   run=268  grid point 268 in the order solved (column 15)
*   run=269  grid point 269 in the order solved (column 15)
*   run=270  grid point 270 in the order solved (column 15)
*   run=271  grid point 271 in the order solved (column 15)
*   run=272  grid point 272 in the order solved (column 15)
*   run=273  grid point 273 in the order solved (column 15)
*   run=274  grid point 274 in the order solved (column 15)
*   run=275  grid point 275 in the order solved (column 15)
*   run=276  grid point 276 in the order solved (column 15)
*   run=277  grid point 277 in the order solved (column 15)
*   run=278  grid point 278 in the order solved (column 15)
*   run=279  grid point 279 in the order solved (column 15)
*   run=280  grid point 280 in the order solved (column 15)
*   run=281  grid point 281 in the order solved (column 15)
*   run=282  grid point 282 in the order solved (column 15)
*   run=283  grid point 283 in the order solved (column 15)
*   run=284  grid point 284 in the order solved (column 15)
*   run=285  grid point 285 in the order solved (column 15)
*   run=286  grid point 286 in the order solved (column 16)
*   run=287  grid point 287 in the order solved (column 16)
*   run=288  grid point 288 in the order solved (column 16)
*   run=289  grid point 289 in the order solved (column 16)
*   run=290  grid point 290 in the order solved (column 16)
*   run=291  grid point 291 in the order solved (column 16)
*   run=292  grid point 292 in the order solved (column 16)
*   run=293  grid point 293 in the order solved (column 16)
*   run=294  grid point 294 in the order solved (column 16)
*   run=295  grid point 295 in the order solved (column 16)
*   run=296  grid point 296 in the order solved (column 16)
*   run=297  grid point 297 in the order solved (column 16)
*   run=298  grid point 298 in the order solved (column 16)
*   run=299  grid point 299 in the order solved (column 16)
*   run=300  grid point 300 in the order solved (column 16)
*   run=301  grid point 301 in the order solved (column 16)
*   run=302  grid point 302 in the order solved (column 16)
*   run=303  grid point 303 in the order solved (column 16)
*   run=304  grid point 304 in the order solved (column 16)
*   run=305  grid point 305 in the order solved (column 17)
*   run=306  grid point 306 in the order solved (column 17)
*   run=307  grid point 307 in the order solved (column 17)
*   run=308  grid point 308 in the order solved (column 17)
*   run=309  grid point 309 in the order solved (column 17)
*   run=310  grid point 310 in the order solved (column 17)
*   run=311  grid point 311 in the order solved (column 17)
*   run=312  grid point 312 in the order solved (column 17)
*   run=313  grid point 313 in the order solved (column 17)
*   run=314  grid point 314 in the order solved (column 17)
*   run=315  grid point 315 in the order solved (column 17)
*   run=316  grid point 316 in the order solved (column 17)
*   run=317  grid point 317 in the order solved (column 17)
*   run=318  grid point 318 in the order solved (column 17)
*   run=319  grid point 319 in the order solved (column 17)
*   run=320  grid point 320 in the order solved (column 17)
*   run=321  grid point 321 in the order solved (column 17)
*   run=322  grid point 322 in the order solved (column 17)
*   run=323  grid point 323 in the order solved (column 17)
*   run=324  grid point 324 in the order solved (column 18)
*   run=325  grid point 325 in the order solved (column 18)
*   run=326  grid point 326 in the order solved (column 18)
*   run=327  grid point 327 in the order solved (column 18)
*   run=328  grid point 328 in the order solved (column 18)
*   run=329  grid point 329 in the order solved (column 18)
*   run=330  grid point 330 in the order solved (column 18)
*   run=331  grid point 331 in the order solved (column 18)
*   run=332  grid point 332 in the order solved (column 18)
*   run=333  grid point 333 in the order solved (column 18)
*   run=334  grid point 334 in the order solved (column 18)
*   run=335  grid point 335 in the order solved (column 18)
*   run=336  grid point 336 in the order solved (column 18)
*   run=337  grid point 337 in the order solved (column 18)
*   run=338  grid point 338 in the order solved (column 18)
*   run=339  grid point 339 in the order solved (column 18)
*   run=340  grid point 340 in the order solved (column 18)
*   run=341  grid point 341 in the order solved (column 18)
*   run=342  grid point 342 in the order solved (column 18)
*   run=343  grid point 343 in the order solved (column 19)
*   run=344  grid point 344 in the order solved (column 19)
*   run=345  grid point 345 in the order solved (column 19)
*   run=346  grid point 346 in the order solved (column 19)
*   run=347  grid point 347 in the order solved (column 19)
*   run=348  grid point 348 in the order solved (column 19)
*   run=349  grid point 349 in the order solved (column 19)
*   run=350  grid point 350 in the order solved (column 19)
*   run=351  grid point 351 in the order solved (column 19)
*   run=352  grid point 352 in the order solved (column 19)
*   run=353  grid point 353 in the order solved (column 19)
*   run=354  grid point 354 in the order solved (column 19)
*   run=355  grid point 355 in the order solved (column 19)
*   run=356  grid point 356 in the order solved (column 19)
*   run=357  grid point 357 in the order solved (column 19)
*   run=358  grid point 358 in the order solved (column 19)
*   run=359  grid point 359 in the order solved (column 19)
*   run=360  grid point 360 in the order solved (column 19)
*   run=361  grid point 361 in the order solved (column 19)
$if not set run $set run 1
$ifE (%run%<1)or(%run%>361) $abort --run must be between 1 and 361
scalar instance_ 'solves done (testing repository: --run selects the instance)' /0/;
* BOX2.GMS. FOUR FIRM TYPES - MNES BY COUNTRY
* 
*

SET SC /P1*P19/;
SET R /R1*R19/;

*	The following are used to manipulate the order in which
*	we loop through the cases in order to assure that we take
*	small steps:

ALIAS (R,RR);
SCALAR UP /0/;

PARAMETERS
 MCH
 MCF
 FMH
 FMF
 ENDOWHL
 ENDOWFL
 ENDOWHK
 ENDOWFK
 FDH
 FDF
 TCOST
 RATIO
 SWITCH
 ROW
 COL
 SCALE(R)
 TMC(R,SC)
 MNHE(R,SC)
 MNFE(R,SC)
 NEH(R,SC)
 NEF(R,SC)
 MH(R,SC)
 MF(R,SC)
 DH(R,SC)
 DF(R,SC)
 XVOT(R,SC)
 MVOT(R,SC)
 RMX(R,SC)
 YVOT(R,SC)
 TVOT(R,SC)
 XNET(R,SC)
 INTRA(R,SC)
 TBAL(R,SC)
 TBALCK(R,SC)
 REG(R,SC)
 REGIME(R,SC)
 WELFAREH(R,SC) 
 WELFAREF(R,SC) 
 WAGEH(R,SC) 
 WAGEF(R,SC)
 SHAREHM(R,SC)
 SHAREFM(R,SC)
 MSHARE(R,SC) 
 MODELSTAT(R,SC);

MCH = 1.0;
MCF = 1.0;
FMH = 12;
FMF = 12;
FDH = 7.5;
FDF = 7.5;
ENDOWHL = 1.;
ENDOWFL = 1.;
ENDOWHK = 1.;
ENDOWFK = 1.;
TCOST = 1.5;

$ONTEXT
$MODEL:ONE

$SECTORS:
 YH    YF     
 WH    WF
 XMHH   XMHF
 XDH
 XDHH
 XDHF
 XDF
 XDFH
 XDFF
 NMH  NMF
 NH   NF

$COMMODITIES:
 CY
 UTILH UTILF
 LH    LF
 KH    KF
 CXH   CXF
 CXDH
 CXDF
 FCMH 
 FCH   FCF

$CONSUMERS:
 CONSH   CONSF
 ENTMH   
 ENTH    ENTF

$AUXILIARY:
 NMHT
 NMFT
 NHT
 NFT
 MARKMHH
 MARKMHF
 MARKDHH
 MARKDHF
 MARKDFH
 MARKDFF

$PROD:YH   s:5.0
 O:CY     Q:200.0
 I:LH     Q:100.0
 I:KH     Q:100.0

$PROD:YF   s:5.0
 O:CY     Q:200.0
 I:LF     Q:100.0
 I:KF     Q:100.0

$PROD:XMHH
 O:CXH    Q:180.      A:ENTMH   N:MARKMHH
 I:LH     Q:(180.*MCH)

$PROD:XMHF
 O:CXF    Q:180.      A:ENTMH   N:MARKMHF
 I:LF     Q:(180.*MCF)

$PROD:XDH
 O:CXDH   Q:180.
 I:LH     Q:(180.*MCH)

$PROD:XDHH
 O:CXH    Q:180.    A:ENTH   N:MARKDHH
 I:CXDH   Q:180.

$PROD:XDHF s:0.0
 O:CXF    Q:180.    A:ENTH   N:MARKDHF
 I:CXDH   Q:180.
 I:LH     Q:(18.*TCOST)

$PROD:XDF
 O:CXDF   Q:180.
 I:LF     Q:(180.*MCF)

$PROD:XDFH
 O:CXH    Q:180.    A:ENTF   N:MARKDFH
 I:CXDF   Q:180.
 I:LF     Q:(18.*TCOST)

$PROD:XDFF s:0.0
 O:CXF    Q:180.    A:ENTF   N:MARKDFF
 I:CXDF   Q:180.
               
$PROD:NMH  s:0.0
 O:FCMH
 I:LH     Q:(.625*FMH)
 I:LF     Q:(.375*FMH)

$PROD:NMF  s:0.0
 O:FCMH
 I:LF     Q:(.625*FMF)
 I:LH     Q:(.375*FMF)

$PROD:NH 
 O:FCH
 I:LH     Q:FDH

$PROD:NF
 O:FCF
 I:LF     Q:FDF

$PROD:WH   s:1.0
 O:UTILH  Q:400.
 I:CXH    Q:180.  P:(20/18)
 I:CY     Q:200.

$PROD:WF   s:1.0
 O:UTILF  Q:400.
 I:CXF    Q:180.  P:(20/18)
 I:CY     Q:200.

$DEMAND:CONSH 
 D:UTILH
 E:LH     Q:(600.*ENDOWHL)
 E:KH     Q:(200.*ENDOWHK)
 
$DEMAND:CONSF
 D:UTILF
 E:LF     Q:(600.*ENDOWFL)
 E:KF     Q:(200.*ENDOWFK)
 
$DEMAND:ENTMH
 D:FCMH

$DEMAND:ENTH
 D:FCH

$DEMAND:ENTF
 D:FCF

$CONSTRAINT:NMHT
 NMHT =G= NMH;

$CONSTRAINT:NMFT
 NMFT =G= NMF;

$CONSTRAINT:NHT
 NHT =G= NH;

$CONSTRAINT:NFT
 NFT =G= NF;

$CONSTRAINT:MARKMHH
 MARKMHH*(NMHT+NMFT)*(XMHH + XDHH + XDFH) =G= XMHH; 

$CONSTRAINT:MARKMHF
 MARKMHF*(NMHT+NMFT)*(XMHF + XDHF + XDFF) =G= XMHF; 

$CONSTRAINT:MARKDHH
 MARKDHH*(NHT)*(XMHH + XDHH + XDFH) =G= XDHH;

$CONSTRAINT:MARKDHF
 MARKDHF*(NHT)*(XMHF + XDHF + XDFF) =G= XDHF;

$CONSTRAINT:MARKDFH
 MARKDFH*(NFT)*(XMHH + XDHH + XDFH) =G= XDFH;

$CONSTRAINT:MARKDFF
 MARKDFF*(NFT)*(XMHF + XDHF + XDFF) =G= XDFF;


$OFFTEXT

$SYSINCLUDE mpsgeset ONE

CXH.L = 1.1111111;
CXF.L = 1.1111111;

MARKMHH.L = .1;
MARKMHF.L = .1;

MARKDHH.L = .1;
MARKDFH.L = .1;
MARKDFH.L = .1;
MARKDFF.L = .1;

NMH.L = 0.;
NMHT.L = 0.;
NMF.L = 0.;
NMFT.L = 0.;
XMHH.L = .0;
XMHF.L = 0.;

NH.L = 5.0;
NF.L = 5.0;
NHT.L = 5.0;
NFT.L = 5.0;

XDH.L = 2.0;
XDHH.L = 1.0;
XDHF.L = 1.0;
XDF.L = 2.0;
XDFH.L = 1.0;
XDFF.L = 1.0;

CY.FX = 1.0;
NMHT.LO = 0.001;
NHT.LO = 0.001;
NFT.LO = 0.001;

CONSH.L = 800.;
CONSF.L = 800.;
ENTMH.L = 0.1;
ENTH.L = 10.0;
ENTF.L = 10.0;

* [testing repository: commented out, a solver limit]
* ONE.ITERLIM = 5000;
OPTION SOLPRINT=OFF;
OPTION LIMROW=0;
OPTION LIMCOL=0;
$OFFSYMLIST OFFSYMXREF OFFUELLIST OFFUELXREF


LOOP(SC,

  LOOP(RR,

*	If we are going down a column, then R=RR.

*	If we are going up a column, then R = NR - RR + 1

    LOOP(R$(  (1-UP)$(ORD(R) EQ ORD(RR)          ) +
    		  UP$(ORD(R) EQ CARD(R)-ORD(RR)+1)  ),


ROW = ORD(R);
COL = ORD(SC);

ENDOWHL = (COL)*.1;
ENDOWHK = (2 - .1*ROW);
ENDOWFL = (2 - .1*COL);
ENDOWFK = (ROW)*.1;

UTILH.L = MAX(UTILH.L, 1.E-4);
UTILF.L = MAX(UTILF.L, 1.E-4);
FCMH.L = MAX(FCMH.L, 1.E-4);
FCH.L = MAX(FCH.L, 1.E-4);
FCF.L = MAX(FCF.L, 1.E-4);

$INCLUDE ONE.GEN

SOLVE ONE USING MCP;
instance_ = instance_ + 1; abort.noError$(instance_ = %run%) 'instance %run% solved';

MODELSTAT(R,SC) = ONE.MODELSTAT - 1.;

WELFAREH(R,SC) = WH.L;
WELFAREF(R,SC) = WF.L;
WAGEH(R,SC) = LH.L;
WAGEF(R,SC) = LF.L;

MNHE(R,SC)$(NMH.L GE 0.3) = 10.;
MNFE(R,SC)$(NMF.L GE 0.3) = 1.0;
NEH(R,SC)$(NH.L GE 0.3) = .1;
NEF(R,SC)$(NF.L GE 0.3) = .01;

MH(R,SC) = NMH.L;
MF(R,SC) = NMF.L;
DH(R,SC) = NH.L;
DF(R,SC) = NF.L;

REGIME(R,SC) = MNHE(R,SC) + MNFE(R,SC) + NEH(R,SC) + NEF(R,SC);

XVOT(R,SC) = (CXF.L*XDHF.L*180. + CXH.L*XDFH.L*180.)/CY.L;
XNET(R,SC) = (CXF.L*XDHF.L*180. - CXH.L*XDFH.L*180.)/CY.L;
INTRA(R,SC)$(XNET(R,SC)) = 1 - ABS(XNET(R,SC))/(XVOT(R,SC));

SHAREFM(R,SC)$(NMH.L + NMF.L) = NMF.L/(NMF.L + NMH.L);
SHAREHM(R,SC)$(NMH.L + NMF.L) = NMH.L/(NMF.L + NMH.L);
MVOT(R,SC) = (CXH.L*XMHH.L*SHAREFM(R,SC) + 
  CXF.L*XMHF.L*SHAREHM(R,SC))*180./CY.L;
YVOT(R,SC) = (CXH.L*(XMHH.L +  XDHH.L + XDFH.L)*180. 
   - CY.L*YH.L*200.)/CY.L;
TVOT(R,SC) = XVOT(R,SC) + ABS(YVOT(R,SC));

MSHARE(R,SC) = (MH(R,SC)+MF(R,SC))/(MH(R,SC)+MF(R,SC)+DH(R,SC)
     +DF(R,SC));

TBAL(R,SC) = 2*CXH.L*(XMHH.L + XDHH.L + XDFH.L)*180.
            - LH.L*ENDOWHL*600 - KH.L*ENDOWHK*200;

TBALCK(R,SC)$(TBAL(R,SC) GE 0.0001) = 1.0;

$ontext
* RESET START VALUES FOR TESTING ONLY
* this would be good, but cannot solve any of the problems
YH.L  = 0;
YF.L  = 0;
WH.L  = 0;
WF.L  = 0;
XDH.L = 2.0;
XDHH.L = 1.0;
XDHF.L = 1.0;
XDF.L = 2.0;
XDFH.L = 1.0;
XDFF.L = 1.0;
XMHH.L  = 0;
XMHF.L  = 0;
NH.L = 5.0;
NF.L = 5.0;
NMH.L  = 0;
NMF.L  = 0;
UTILH.L  = 0;
UTILF.L  = 0;
LH.L  = 0;
LF.L  = 0;
KH.L  = 0;
KF.L  = 0;
CXH.L = 1.1111111;
CXF.L = 1.1111111;
CXDH.L  = 0;
CXDF.L  = 0;
FCMH.L  = 0;
FCH.L  = 0;
FCF.L  = 0;
CONSH.L = 800.;
CONSF.L = 800.;
ENTMH.L = 0.1;
ENTH.L = 10.0;
ENTF.L = 10.0;
NMHT.L  = 0;
NMFT.L  = 0;
NHT.L = 5.0;
NFT.L = 5.0;
MARKMHH.L = .1;
MARKMHF.L = .1;
MARKDHH.L = .1;
MARKDFH.L = .1;
MARKDFH.L = .1;
MARKDFF.L = .1;
$offtext

	);
  );

*	We have finished a column, so the next column 
*	changes direction:

  IF (UP, UP = 0; ELSE  UP = 1; );

);

*$LIBINCLUDE SSDUMP  REGIME REGIME.XLS

DISPLAY MH, MF, DH, DF;

DISPLAY WELFAREH, WELFAREF;

DISPLAY XVOT, MVOT, TVOT, INTRA, MSHARE; 

DISPLAY REGIME;
DISPLAY TBALCK, MODELSTAT;

0 BEGIN PGM G550_PP_Commisioning MM
1 ; G550 PP Commisioning. Read README. Start at block 0.
2 ; Stationary, referenced, A0 B0, clear retract path.
3 FN 0: QL0 = +1 ; Set up WCS 1 in clear air before start
4 FN 0: QL1 = +0 ; 1 = include overhead sweep
5 FN 0: QL2 = +0 ; 1 = T102 work probe fitted
6 FN 0: QL3 = +0 ; 1 = fitted M33/M34 air options
7 FN 0: QL4 = +0 ; 1 = compare A-30/B0 and A-150/B180 paths
8 FN 0: QL5 = +0 ; 0 = skip Cycle 331, or verified load class 1/2/3
9 FN 0: QL6 = +0 ; 1 = fitted 100 percent extraction option
10 FN 0: QL7 = +0 ; 1 = approved machine Y+555 end park
11 FN 12: IF QL0 LT +1 GOTO LBL 90
12 FN 11: IF QL0 GT +65535 GOTO LBL 90
13 ; 01 Select WCS 1 - verify DRO
14 ; Start selects the commissioning preset. Check active row and XYZ.
15 M0 ; NEXT 01 Select WCS 1 - verify DRO
16 CYCL DEF 247 DATUM SETTING ~
  Q339=QL0
17 ; 02 Reset frame and retract Z
18 ; Verify active WCS 1 and clear M140 retract path.
19 M0 ; NEXT 02 Reset frame and retract Z
20 M127
21 M5
22 M9
23 TOOL CALL Z
24 FUNCTION RESET TCPM
25 CYCL DEF 7.0 DATUM SHIFT
26 CYCL DEF 7.1 X+0
27 CYCL DEF 7.2 Y+0
28 CYCL DEF 7.3 Z+0
29 PLANE RESET STAY
30 L M140 MB MAX F300
31 FN 9: IF QL5 EQU +1 GOTO LBL 75
32 FN 9: IF QL5 EQU +2 GOTO LBL 75
33 FN 10: IF QL5 NE +3 GOTO LBL 76
34 LBL 75
35 ; 02A Cycle 331 table load
36 ; Verify fixture plus workpiece class. No restore at program end.
37 M0 ; NEXT 02A Cycle 331 table load
38 CYCL DEF 331 Gewichtsbeladung ~
  Q1591=QL5
39 LBL 76
40 ; 03 Load T100 and preselect T101
41 ; ATC runs. Expect T100 in spindle and T101 preselected.
42 M0 ; NEXT 03 Load T100 and preselect T101
43 ; M47 presents the tool before the first load.
44 M47
45 TOOL CALL 100 Z S200
46 M126
47 TOOL DEF 101
48 ; Check tunnel clearance with the incoming tool at M47.
49 PLANE RESET STAY
50 M47
51 M11
52 L A+0 B+0 R0 F60 M94
53 M10
54 CYCL DEF 332 Tuning ~
  Q395=0
55 ; 04 Spindle clockwise 200 rpm
56 ; Observe CW on display, then spindle stop.
57 M0 ; NEXT 04 Spindle clockwise 200 rpm
58 M3
59 CYCL DEF 9.0 DWELL TIME
60 CYCL DEF 9.1 DWELL 4
61 M5
62 ; 05 Spindle reverse 200 rpm
63 ; Observe CCW on display, then spindle stop.
64 M0 ; NEXT 05 Spindle reverse 200 rpm
65 M4
66 CYCL DEF 9.0 DWELL TIME
67 CYCL DEF 9.1 DWELL 4
68 M5
69 ; 06 Optional stop input M1
70 ; M1 pauses only with optional stop enabled. Next M0 always stops.
71 M0 ; NEXT 06 Optional stop input M1
72 M1
73 ; 07 Manual conveyor M51 / M50
74 ; Conveyor runs for 3 s then stops.
75 M0 ; NEXT 07 Manual conveyor M51 / M50
76 M51
77 CYCL DEF 9.0 DWELL TIME
78 CYCL DEF 9.1 DWELL 3
79 M50
80 ; 08 Conveyor continuous
81 ; Expect continuous motion for 3 s, then M50.
82 M0 ; NEXT 08 Conveyor continuous
83 CYCL DEF 329 Spaenefoerderer ~
  Q1508=5 ~
  Q1509=0
84 CYCL DEF 9.0 DWELL TIME
85 CYCL DEF 9.1 DWELL 3
86 M50
87 ; 09 Conveyor timed 5 on / 5 off
88 ; Observe run, pause and restart, then stop.
89 M0 ; NEXT 09 Conveyor timed 5 on / 5 off
90 CYCL DEF 329 Spaenefoerderer ~
  Q1508=5 ~
  Q1509=5
91 CYCL DEF 9.0 DWELL TIME
92 CYCL DEF 9.1 DWELL 13
93 M50
94 ; 10 Enclosure extraction
95 ; Observe extraction status for 5 s, then off.
96 M0 ; NEXT 10 Enclosure extraction
97 M41
98 CYCL DEF 9.0 DWELL TIME
99 CYCL DEF 9.1 DWELL 5
100 M40
101 FN 10: IF QL6 NE +1 GOTO LBL 77
102 ; 10A Full extraction M42
103 ; Expect full extraction for 5 s, then M40.
104 M0 ; NEXT 10A Full extraction M42
105 M42
106 CYCL DEF 9.0 DWELL TIME
107 CYCL DEF 9.1 DWELL 5
108 M40
109 LBL 77
110 ; 11 Enclosure washdown
111 ; Observe washdown for 4 s, then off.
112 M0 ; NEXT 11 Enclosure washdown
113 M52
114 CYCL DEF 9.0 DWELL TIME
115 CYCL DEF 9.1 DWELL 4
116 M53
117 ; 12 M8 low external flood
118 ; External outlet only, then M9.
119 M0 ; NEXT 12 M8 low external flood
120 M8
121 CYCL DEF 9.0 DWELL TIME
122 CYCL DEF 9.1 DWELL 4
123 M9
124 ; 13 M17 high external flood
125 ; External HP outlet only, then M9.
126 M0 ; NEXT 13 M17 high external flood
127 M17
128 CYCL DEF 9.0 DWELL TIME
129 CYCL DEF 9.1 DWELL 4
130 M9
131 FN 10: IF QL3 NE +1 GOTO LBL 73
132 ; 14 M34 external air
133 ; Expect external air only, then off.
134 M0 ; NEXT 14 M34 external air
135 M34
136 CYCL DEF 9.0 DWELL TIME
137 CYCL DEF 9.1 DWELL 3
138 M9
139 ; 15 M33 through-tool air
140 ; Expect air through T100, then off.
141 M0 ; NEXT 15 M33 through-tool air
142 M33
143 CYCL DEF 9.0 DWELL TIME
144 CYCL DEF 9.1 DWELL 3
145 M9
146 LBL 73
147 ; 16 Through-tool coolant at P3
148 ; Check T100 P3 and open passage. Watch pressure and outlet.
149 M0 ; NEXT 16 Through-tool coolant at P3
150 CYCL DEF 330 M7 Druckaenderung ~
  Q1540=0 ~
  Q1541=0
151 M7
152 CYCL DEF 9.0 DWELL TIME
153 CYCL DEF 9.1 DWELL 5
154 M9
155 ; 17 Cycle 330 - 5 bar
156 ; Verify internal outlet and 5 bar setpoint, then restore P3.
157 M0 ; NEXT 17 Cycle 330 - 5 bar
158 CYCL DEF 330 M7 Druckaenderung ~
  Q1540=5 ~
  Q1541=1
159 CYCL DEF 9.0 DWELL TIME
160 CYCL DEF 9.1 DWELL 5
161 CYCL DEF 330 M7 Druckaenderung ~
  Q1540=0 ~
  Q1541=0
162 M9
163 ; 18 Both outlets / extraction / wash
164 ; M17 plus internal 8 bar. Watch both outlets and status.
165 M0 ; NEXT 18 Both outlets / extraction / wash
166 M41
167 M52
168 M17
169 CYCL DEF 330 M7 Druckaenderung ~
  Q1540=8 ~
  Q1541=1
170 CYCL DEF 9.0 DWELL TIME
171 CYCL DEF 9.1 DWELL 5
172 CYCL DEF 330 M7 Druckaenderung ~
  Q1540=0 ~
  Q1541=0
173 M9
174 M53
175 M40
176 ; 19 Check return to P3
177 ; M7 alone must request the T100 table pressure again.
178 M0 ; NEXT 19 Check return to P3
179 M7
180 CYCL DEF 9.0 DWELL TIME
181 CYCL DEF 9.1 DWELL 5
182 M9
183 ; 20 Load T101 and approach air zero
184 ; M47 presents T100 at M1. Resume to load T101 and index.
185 M0 ; NEXT 20 Load T101 and approach air zero
186 M5
187 M9
188 FUNCTION RESET TCPM
189 ; Inspect T100 at the tunnel entrance.
190 M47
191 M1
192 TOOL CALL 101 Z S200
193 M126
194 ; Check tunnel clearance with the incoming tool at M47.
195 PLANE RESET STAY
196 M47
197 M11
198 L A+0 B+0 R0 F60 M94
199 M10
200 CYCL DEF 332 Tuning ~
  Q395=0
201 L X+0 Y+0 R0 F150
202 L Z+10 R0 F100
203 ; 21 Datum shift plus 2 mm X
204 ; Shift X origin, command local X0, undo shift and return.
205 M0 ; NEXT 21 Datum shift plus 2 mm X
206 CYCL DEF 7.0 DATUM SHIFT
207 CYCL DEF 7.1 X+2
208 CYCL DEF 7.2 Y+0
209 CYCL DEF 7.3 Z+0
210 L X+0 Y+0 R0 F80
211 CYCL DEF 7.0 DATUM SHIFT
212 CYCL DEF 7.1 X+0
213 CYCL DEF 7.2 Y+0
214 CYCL DEF 7.3 Z+0
215 L X+0 Y+0 R0 F80
216 ; 22 Short XY line and return
217 ; At Z+10 move X+4 Y+2 then return to center.
218 M0 ; NEXT 22 Short XY line and return
219 L X+4 Y+2 R0 F80
220 L X+0 Y+0 R0 F80
221 ; 23 Helical entry in air
222 ; One turn about X0 Y0, descending from Z+10 to Z+9.
223 M0 ; NEXT 23 Helical entry in air
224 L X+3 Y+0 R0 F80
225 CC X+0 Y+0
226 CP IPA+360 Z+9 DR+ F80
227 L Z+10 R0 F100
228 L X+0 Y+0 R0 F100
229 ; 24 200 spot / drill
230 ; One feed stroke to Z-4 and return.
231 M0 ; NEXT 24 200 spot / drill
232 TOOL CALL Z S200
233 M3
234 L X+0 Y+0 R0 F100
235 CYCL DEF 200 DRILLING ~
  Q200=2 ~
  Q201=-4 ~
  Q206=60 ~
  Q202=4 ~
  Q210=0 ~
  Q203=0 ~
  Q204=10 ~
  Q211=0 ~
  Q395=0
236 CYCL CALL
237 L Z+10 R0 F100
238 M5
239 ; 24A Cycle 240 centering by depth
240 ; Check one centering stroke to local Z-2, then Z+10.
241 M0 ; NEXT 24A Cycle 240 centering by depth
242 TOOL CALL Z S200
243 M3
244 L X+0 Y+0 R0 F100
245 CYCL DEF 240 CENTERING ~
  Q200=2 ~
  Q343=0 ~
  Q201=-2 ~
  Q344=0 ~
  Q206=60 ~
  Q211=0 ~
  Q203=0 ~
  Q204=10
246 CYCL CALL
247 L Z+10 R0 F100
248 M5
249 ; 25 200 counterbore with dwell
250 ; One stroke, 2 s bottom dwell, retract.
251 M0 ; NEXT 25 200 counterbore with dwell
252 TOOL CALL Z S200
253 M3
254 L X+0 Y+0 R0 F100
255 CYCL DEF 200 DRILLING ~
  Q200=2 ~
  Q201=-4 ~
  Q206=60 ~
  Q202=4 ~
  Q210=0 ~
  Q203=0 ~
  Q204=10 ~
  Q211=2 ~
  Q395=0
256 CYCL CALL
257 L Z+10 R0 F100
258 M5
259 ; 26 203 chip breaking
260 ; Small breaks and periodic clearance retracts.
261 M0 ; NEXT 26 203 chip breaking
262 TOOL CALL Z S200
263 M3
264 L X+0 Y+0 R0 F100
265 CYCL DEF 203 UNIVERSAL DRILLING ~
  Q200=2 ~
  Q201=-4 ~
  Q206=60 ~
  Q202=1 ~
  Q210=0 ~
  Q203=0 ~
  Q204=10 ~
  Q212=0 ~
  Q213=2 ~
  Q205=1 ~
  Q211=0 ~
  Q208=100 ~
  Q256=0.2 ~
  Q395=0
266 CYCL CALL
267 L Z+10 R0 F100
268 M5
269 ; 27 205 universal peck
270 ; Full pecks to Z-5. Check re-entry above last depth.
271 M0 ; NEXT 27 205 universal peck
272 TOOL CALL Z S200
273 M3
274 L X+0 Y+0 R0 F100
275 CYCL DEF 205 UNIVERSAL PECKING ~
  Q200=2 ~
  Q201=-5 ~
  Q206=60 ~
  Q202=2 ~
  Q203=0 ~
  Q204=10 ~
  Q212=0 ~
  Q205=1 ~
  Q258=0.5 ~
  Q259=0.5 ~
  Q257=0 ~
  Q256=0.2 ~
  Q211=0 ~
  Q379=0 ~
  Q253=100 ~
  Q208=100 ~
  Q395=0
276 CYCL CALL
277 L Z+10 R0 F100
278 M5
279 ; 28 201 reaming
280 ; Feed in, dwell, feed out.
281 M0 ; NEXT 28 201 reaming
282 TOOL CALL Z S200
283 M3
284 L X+0 Y+0 R0 F100
285 CYCL DEF 201 REAMING ~
  Q200=2 ~
  Q201=-4 ~
  Q206=60 ~
  Q211=1 ~
  Q208=75 ~
  Q203=0 ~
  Q204=10
286 CYCL CALL
287 L Z+10 R0 F100
288 M5
289 ; 29 202 oriented boring
290 ; Spindle orients at depth and retracts.
291 M0 ; NEXT 29 202 oriented boring
292 TOOL CALL Z S200
293 M3
294 L X+0 Y+0 R0 F100
295 CYCL DEF 202 BORING ~
  Q200=2 ~
  Q201=-4 ~
  Q206=60 ~
  Q211=1 ~
  Q208=100 ~
  Q203=0 ~
  Q204=10 ~
  Q214=1 ~
  Q336=0
296 CYCL CALL
297 L Z+10 R0 F100
298 M5
299 ; 30 204 back boring in air
300 ; Orient, offset, pass through and back-bore toward face.
301 M0 ; NEXT 30 204 back boring in air
302 TOOL CALL Z S200
303 M3
304 L X+0 Y+0 R0 F100
305 CYCL DEF 204 BACK BORING ~
  Q200=2 ~
  Q249=1 ~
  Q250=4 ~
  Q251=0.5 ~
  Q252=1 ~
  Q253=100 ~
  Q254=60 ~
  Q255=1 ~
  Q203=0 ~
  Q204=10 ~
  Q214=1 ~
  Q336=0
306 CYCL CALL
307 L Z+10 R0 F100
308 M5
309 ; 31 241 drill with flood at pilot
310 ; Entry S200, drill S300 with M8, retract with M9.
311 M0 ; NEXT 31 241 drill with flood at pilot
312 TOOL CALL Z S200
313 M3
314 L X+0 Y+0 R0 F100
315 CYCL DEF 241 SINGLE-FLUTED DEEP-HOLE DRILLING ~
  Q200=2 ~
  Q201=-6 ~
  Q206=60 ~
  Q211=0 ~
  Q203=0 ~
  Q204=10 ~
  Q379=2 ~
  Q253=80 ~
  Q208=100 ~
  Q426=3 ~
  Q427=200 ~
  Q428=300 ~
  Q429=8 ~
  Q430=9 ~
  Q435=0
316 CYCL CALL
317 L Z+10 R0 F100
318 M5
319 M9
320 ; 32 208 helical bore D12
321 ; T101 D8: center orbits at radius 2 to Z-4.
322 M0 ; NEXT 32 208 helical bore D12
323 TOOL CALL Z S200
324 M3
325 L X+0 Y+0 R0 F100
326 CYCL DEF 208 BORE MILLING ~
  Q200=2 ~
  Q201=-4 ~
  Q206=60 ~
  Q334=1 ~
  Q203=0 ~
  Q204=10 ~
  Q335=12 ~
  Q342=0 ~
  Q351=1
327 CYCL CALL
328 L Z+10 R0 F100
329 M5
330 ; 33 252 circular pocket D16
331 ; Tuning roughing. Two 2 mm levels. Watch radial stepover.
332 M0 ; NEXT 33 252 circular pocket D16
333 CYCL DEF 332 Tuning ~
  Q395=3
334 TOOL CALL Z S200
335 M3
336 L X+0 Y+0 R0 F100
337 CYCL DEF 252 CIRCULAR POCKET ~
  Q215=0 ~
  Q223=16 ~
  Q368=0.2 ~
  Q207=100 ~
  Q351=1 ~
  Q201=-4 ~
  Q202=2 ~
  Q369=0.1 ~
  Q206=60 ~
  Q338=0 ~
  Q200=2 ~
  Q203=0 ~
  Q204=10 ~
  Q370=0.5 ~
  Q366=0 ~
  Q385=100
338 CYCL CALL
339 L Z+10 R0 F100
340 M5
341 CYCL DEF 332 Tuning ~
  Q395=0
342 ; 34 262 internal thread mill
343 ; Smooth tuning. D16 RH thread, 1 mm pitch and 4 mm depth.
344 M0 ; NEXT 34 262 internal thread mill
345 CYCL DEF 332 Tuning ~
  Q395=2
346 TOOL CALL Z S200
347 M3
348 L X+0 Y+0 R0 F100
349 CYCL DEF 262 THREAD MILLING ~
  Q335=16 ~
  Q239=1 ~
  Q201=-4 ~
  Q355=1 ~
  Q253=100 ~
  Q351=1 ~
  Q200=2 ~
  Q203=0 ~
  Q204=10 ~
  Q207=80 ~
  Q512=80
350 CYCL CALL
351 L Z+10 R0 F100
352 M5
353 CYCL DEF 332 Tuning ~
  Q395=0
354 ; 35 207 right-hand rigid tapping
355 ; Feed knob inactive. S100, pitch 1. Expect reversal at depth.
356 M0 ; NEXT 35 207 right-hand rigid tapping
357 TOOL CALL Z S100
358 M3
359 L X+0 Y+0 R0 F100
360 CYCL DEF 207 RIGID TAPPING NEW ~
  Q200=2 ~
  Q201=-4 ~
  Q239=1 ~
  Q203=0 ~
  Q204=10
361 CYCL CALL
362 L Z+10 R0 F100
363 M5
364 ; 36 207 left-hand rigid tapping
365 ; Feed knob inactive. S100, pitch 1. Expect reversal at depth.
366 M0 ; NEXT 36 207 left-hand rigid tapping
367 TOOL CALL Z S100
368 M4
369 L X+0 Y+0 R0 F100
370 CYCL DEF 207 RIGID TAPPING NEW ~
  Q200=2 ~
  Q201=-4 ~
  Q239=-1 ~
  Q203=0 ~
  Q204=10
371 CYCL CALL
372 L Z+10 R0 F100
373 M5
374 ; 37 209 tapping with chip breaks
375 ; Feed knob inactive. S100, pitch 1. Expect reversal at depth.
376 M0 ; NEXT 37 209 tapping with chip breaks
377 TOOL CALL Z S100
378 M3
379 L X+0 Y+0 R0 F100
380 CYCL DEF 209 TAPPING W/ CHIP BRKG ~
  Q200=2 ~
  Q201=-4 ~
  Q239=1 ~
  Q203=0 ~
  Q204=10 ~
  Q257=2 ~
  Q256=0.5 ~
  Q336=0 ~
  Q403=1
381 CYCL CALL
382 L Z+10 R0 F100
383 M5
384 ; 38 Index A-10 B+15 and clamp
385 ; After M140, watch M47 reach tunnel before M11, index and clamp.
386 M0 ; NEXT 38 Index A-10 B+15 and clamp
387 L M140 MB MAX F300
388 PLANE AXIAL A-10 B+15 STAY
389 M47
390 M11
391 L A-10 B+15 R0 F60 M94
392 M10
393 CYCL DEF 332 Tuning ~
  Q395=1
394 L X+0 Y+0 R0 F150
395 L Z+10 R0 F100
396 ; 39 Indexed 200 / accurate tuning
397 ; Drill to local Z-4 with external flood, then stop.
398 M0 ; NEXT 39 Indexed 200 / accurate tuning
399 M8
400 TOOL CALL Z S200
401 M3
402 L X+0 Y+0 R0 F100
403 CYCL DEF 200 DRILLING ~
  Q200=2 ~
  Q201=-4 ~
  Q206=60 ~
  Q202=4 ~
  Q210=0 ~
  Q203=0 ~
  Q204=10 ~
  Q211=0 ~
  Q395=0
404 CYCL CALL
405 L Z+10 R0 F100
406 M5
407 M9
408 ; 40 Change to T100 at same attitude
409 ; Inspect T101 at M1. Load T100, restore A-10 B+15.
410 M0 ; NEXT 40 Change to T100 at same attitude
411 M5
412 M9
413 FUNCTION RESET TCPM
414 ; Check that the A-10 B+15 plane is still active at M1.
415 M47
416 M1
417 TOOL CALL 100 Z S200
418 M126
419 ; Check tunnel clearance with the incoming tool at M47.
420 PLANE AXIAL A-10 B+15 STAY
421 M47
422 M11
423 L A-10 B+15 R0 F60 M94
424 M10
425 CYCL DEF 332 Tuning ~
  Q395=1
426 L X+0 Y+0 R0 F150
427 L Z+10 R0 F100
428 ; 41 Indexed 200 / T100 / both outlets
429 ; Same plane, M17 plus P3 through T100, one air hole.
430 M0 ; NEXT 41 Indexed 200 / T100 / both outlets
431 M17
432 M7
433 TOOL CALL Z S200
434 M3
435 L X+0 Y+0 R0 F100
436 CYCL DEF 200 DRILLING ~
  Q200=2 ~
  Q201=-4 ~
  Q206=60 ~
  Q202=4 ~
  Q210=0 ~
  Q203=0 ~
  Q204=10 ~
  Q211=0 ~
  Q395=0
437 CYCL CALL
438 L Z+10 R0 F100
439 M5
440 M9
441 FN 10: IF QL1 NE +1 GOTO LBL 71
442 ; 42 Overhead index A-95 B+15
443 ; Full swept clearance required. Index at retract only.
444 M0 ; NEXT 42 Overhead index A-95 B+15
445 L M140 MB MAX F300
446 PLANE AXIAL A-95 B+15 STAY
447 M47
448 M11
449 L A-95 B+15 R0 F60 M94
450 M10
451 LBL 71
452 FN 10: IF QL4 NE +1 GOTO LBL 74
453 ; 43 Conventional attitude - T100 L path
454 ; Trace the 4 mm then 3 mm legs at Z+6. Spindle stays off.
455 M0 ; NEXT 43 Conventional attitude - T100 L path
456 L M140 MB MAX F300
457 PLANE RESET STAY
458 PLANE AXIAL A-30 B+0 STAY
459 M47
460 M11
461 L A-30 B+0 R0 F60 M94
462 M10
463 CYCL DEF 332 Tuning ~
  Q395=0
464 L X+1 Y+2 R0 F150
465 L Z+10 R0 F100
466 L Z+6 R0 F80
467 L X+5 R0 F80
468 L Y+5 R0 F80
469 L Z+10 R0 F100
470 ; 44 Overhead attitude - T100 L path
471 ; Expect the same two legs on the part. X/Y signs reverse.
472 M0 ; NEXT 44 Overhead attitude - T100 L path
473 L M140 MB MAX F300
474 PLANE RESET STAY
475 PLANE AXIAL A-150 B+180 STAY
476 M47
477 M11
478 L A-150 B+180 R0 F60 M94
479 M10
480 CYCL DEF 332 Tuning ~
  Q395=0
481 L X-1 Y-2 R0 F150
482 L Z+10 R0 F100
483 L Z+6 R0 F80
484 L X-5 R0 F80
485 L Y-5 R0 F80
486 L Z+10 R0 F100
487 LBL 74
488 ; 45 Return A0 B0 and clamp
489 ; Retract then neutralize. Check both axis readouts.
490 M0 ; NEXT 45 Return A0 B0 and clamp
491 L M140 MB MAX F300
492 PLANE RESET STAY
493 M47
494 M11
495 L A+0 B+0 R0 F60 M94
496 M10
497 CYCL DEF 332 Tuning ~
  Q395=0
498 L X+0 Y+0 R0 F150
499 L Z+10 R0 F100
500 ; 46 Cyclic B across zero
501 ; At retract go B359 then B1 then B0 by short paths.
502 M0 ; NEXT 46 Cyclic B across zero
503 L M140 MB MAX F300
504 M126
505 M47
506 M11
507 L B+359 R0 F30 M94
508 L B+1 R0 F30 M94
509 L B+0 R0 F30 M94
510 M10
511 L X+0 Y+0 R0 F150
512 L Z+10 R0 F100
513 ; 47 TCPM small simultaneous path
514 ; Smooth 0.010 mm/deg. Watch the combined move and return.
515 M0 ; NEXT 47 TCPM small simultaneous path
516 CYCL DEF 332 Tuning ~
  Q395=2 ~
  Q396=0.010 ~
  Q397=0.010
517 M11
518 FUNCTION TCPM F TCP AXIS POS PATHCTRL AXIS
519 L X+2 Y+1 Z+10 A-2 B+3 R0 F60
520 L X+0 Y+0 Z+10 A+0 B+0 R0 F60
521 FUNCTION RESET TCPM
522 M10
523 ; 48 Legacy M128 / M129 comparison
524 ; Restore Standard. Compare the same M128 path and return to A0 B0.
525 M0 ; NEXT 48 Legacy M128 / M129 comparison
526 CYCL DEF 332 Tuning ~
  Q395=0
527 M11
528 M128
529 L X+2 Y+1 Z+10 A-2 B+3 R0 F60
530 L X+0 Y+0 Z+10 A+0 B+0 R0 F60
531 M129
532 M10
533 FN 10: IF QL2 NE +1 GOTO LBL 72
534 ; 49 Load calibrated probe T102
535 ; Inspect T100 at M1, then load T102. Spindle stays off.
536 M0 ; NEXT 49 Load calibrated probe T102
537 M5
538 M9
539 FUNCTION RESET TCPM
540 ; Inspect T100 before loading the probe.
541 M47
542 M1
543 TOOL CALL 102 Z S50
544 M126
545 ; Check tunnel clearance with the incoming tool at M47.
546 PLANE RESET STAY
547 M47
548 M11
549 L A+0 B+0 R0 F60 M94
550 M10
551 ; 50 Probe enable / disable
552 ; Watch probe ready then off. No contact or spindle start.
553 M0 ; NEXT 50 Probe enable / disable
554 M22
555 CYCL DEF 9.0 DWELL TIME
556 CYCL DEF 9.1 DWELL 5
557 M23
558 LBL 72
559 ; 51 End - restore Standard and park
560 ; End dry and clamped at neutral. Verify status before exit.
561 M0 ; NEXT 51 End - restore Standard and park
562 M5
563 M9
564 M50
565 M53
566 M40
567 CYCL DEF 332 Tuning ~
  Q395=0
568 FUNCTION RESET TCPM
569 L M140 MB MAX F300
570 PLANE RESET STAY
571 M47
572 M11
573 L A+0 B+0 R0 F60 M94
574 M10
575 FN 10: IF QL7 NE +1 GOTO LBL 78
576 ; 51A Park at machine Y+555
577 ; Verify the entire Y path at neutral and tunnel clearance.
578 M0 ; NEXT 51A Park at machine Y+555
579 L Y+555 R0 F150 M91
580 LBL 78
581 M127
582 M30
583 LBL 90
584 ; No valid commissioning preset configured. No tests executed.
585 M0 ; SET VALID PRESET IN QL0 AND RESTART
586 M30
587 END PGM G550_PP_Commisioning MM

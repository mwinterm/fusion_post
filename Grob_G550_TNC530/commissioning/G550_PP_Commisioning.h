0 BEGIN PGM G550_PP_Commisioning MM
1 ; G550 PP Commisioning. Read README. Start at block 0.
2 ; Stationary, referenced, A0 B0, clear retract path.
3 FN 0: QL0 = +1 ; Set up WCS 1 in clear air before start
4 FN 0: QL1 = +0 ; 1 = include overhead sweep
5 FN 0: QL2 = +0 ; 1 = T102 work probe fitted
6 FN 0: QL3 = +0 ; 1 = fitted M33/M34 air options
7 FN 0: QL4 = +0 ; 1 = compare A-30/B0 and A-150/B180 paths
8 FN 12: IF QL0 LT +1 GOTO LBL 90
9 FN 11: IF QL0 GT +65535 GOTO LBL 90
10 ; 01 Select WCS 1 - verify DRO
11 ; Start selects the commissioning preset. Check active row and XYZ.
12 M0 ; NEXT 01 Select WCS 1 - verify DRO
13 CYCL DEF 247 DATUM SETTING ~
  Q339=QL0
14 ; 02 Reset frame and retract Z
15 ; Verify active WCS 1 and clear M140 retract path.
16 M0 ; NEXT 02 Reset frame and retract Z
17 M5
18 M9
19 TOOL CALL Z
20 FUNCTION RESET TCPM
21 PLANE RESET STAY
22 L M140 MB MAX F300
23 ; 03 Load T100 and preselect T101
24 ; ATC runs. Expect T100 in spindle and T101 preselected.
25 M0 ; NEXT 03 Load T100 and preselect T101
26 PLANE RESET STAY
27 M48
28 TOOL CALL 100 Z S200
29 M126
30 TOOL DEF 101
31 L M140 MB MAX F300
32 PLANE RESET STAY
33 M11
34 L A+0 B+0 R0 F60 M94
35 M10
36 CYCL DEF 332 Tuning ~
  Q395=0
37 ; 04 Spindle clockwise 200 rpm
38 ; Observe CW on display, then spindle stop.
39 M0 ; NEXT 04 Spindle clockwise 200 rpm
40 M3
41 CYCL DEF 9.0 DWELL TIME
42 CYCL DEF 9.1 DWELL 4
43 M5
44 ; 05 Spindle reverse 200 rpm
45 ; Observe CCW on display, then spindle stop.
46 M0 ; NEXT 05 Spindle reverse 200 rpm
47 M4
48 CYCL DEF 9.0 DWELL TIME
49 CYCL DEF 9.1 DWELL 4
50 M5
51 ; 06 Optional stop input M1
52 ; M1 pauses only with optional stop enabled. Next M0 always stops.
53 M0 ; NEXT 06 Optional stop input M1
54 M1
55 ; 07 Manual conveyor M51 / M50
56 ; Conveyor runs for 3 s then stops.
57 M0 ; NEXT 07 Manual conveyor M51 / M50
58 M51
59 CYCL DEF 9.0 DWELL TIME
60 CYCL DEF 9.1 DWELL 3
61 M50
62 ; 08 Conveyor continuous
63 ; Expect continuous motion for 3 s, then M50.
64 M0 ; NEXT 08 Conveyor continuous
65 CYCL DEF 329 Spaenefoerderer ~
  Q1508=5 ~
  Q1509=0
66 CYCL DEF 9.0 DWELL TIME
67 CYCL DEF 9.1 DWELL 3
68 M50
69 ; 09 Conveyor timed 5 on / 5 off
70 ; Observe run, pause and restart, then stop.
71 M0 ; NEXT 09 Conveyor timed 5 on / 5 off
72 CYCL DEF 329 Spaenefoerderer ~
  Q1508=5 ~
  Q1509=5
73 CYCL DEF 9.0 DWELL TIME
74 CYCL DEF 9.1 DWELL 13
75 M50
76 ; 10 Enclosure extraction
77 ; Observe extraction status for 5 s, then off.
78 M0 ; NEXT 10 Enclosure extraction
79 M41
80 CYCL DEF 9.0 DWELL TIME
81 CYCL DEF 9.1 DWELL 5
82 M40
83 ; 11 Enclosure washdown
84 ; Observe washdown for 4 s, then off.
85 M0 ; NEXT 11 Enclosure washdown
86 M52
87 CYCL DEF 9.0 DWELL TIME
88 CYCL DEF 9.1 DWELL 4
89 M53
90 ; 12 M8 low external flood
91 ; External outlet only, then M9.
92 M0 ; NEXT 12 M8 low external flood
93 M8
94 CYCL DEF 9.0 DWELL TIME
95 CYCL DEF 9.1 DWELL 4
96 M9
97 ; 13 M17 high external flood
98 ; External HP outlet only, then M9.
99 M0 ; NEXT 13 M17 high external flood
100 M17
101 CYCL DEF 9.0 DWELL TIME
102 CYCL DEF 9.1 DWELL 4
103 M9
104 FN 10: IF QL3 NE +1 GOTO LBL 73
105 ; 14 M34 external air
106 ; Expect external air only, then off.
107 M0 ; NEXT 14 M34 external air
108 M34
109 CYCL DEF 9.0 DWELL TIME
110 CYCL DEF 9.1 DWELL 3
111 M9
112 ; 15 M33 through-tool air
113 ; Expect air through T100, then off.
114 M0 ; NEXT 15 M33 through-tool air
115 M33
116 CYCL DEF 9.0 DWELL TIME
117 CYCL DEF 9.1 DWELL 3
118 M9
119 LBL 73
120 ; 16 Through-tool coolant at P3
121 ; Check T100 P3 and open passage. Watch pressure and outlet.
122 M0 ; NEXT 16 Through-tool coolant at P3
123 CYCL DEF 330 M7 Druckaenderung ~
  Q1540=0 ~
  Q1541=0
124 M7
125 CYCL DEF 9.0 DWELL TIME
126 CYCL DEF 9.1 DWELL 5
127 M9
128 ; 17 Cycle 330 - 4 bar
129 ; Verify internal outlet and setpoint, then restore P3.
130 M0 ; NEXT 17 Cycle 330 - 4 bar
131 CYCL DEF 330 M7 Druckaenderung ~
  Q1540=4 ~
  Q1541=1
132 CYCL DEF 9.0 DWELL TIME
133 CYCL DEF 9.1 DWELL 5
134 CYCL DEF 330 M7 Druckaenderung ~
  Q1540=0 ~
  Q1541=0
135 M9
136 ; 18 Both outlets / extraction / wash
137 ; M17 plus internal 8 bar. Watch both outlets and status.
138 M0 ; NEXT 18 Both outlets / extraction / wash
139 M41
140 M52
141 M17
142 CYCL DEF 330 M7 Druckaenderung ~
  Q1540=8 ~
  Q1541=1
143 CYCL DEF 9.0 DWELL TIME
144 CYCL DEF 9.1 DWELL 5
145 CYCL DEF 330 M7 Druckaenderung ~
  Q1540=0 ~
  Q1541=0
146 M9
147 M53
148 M40
149 ; 19 Check return to P3
150 ; M7 alone must request the T100 table pressure again.
151 M0 ; NEXT 19 Check return to P3
152 M7
153 CYCL DEF 9.0 DWELL TIME
154 CYCL DEF 9.1 DWELL 5
155 M9
156 ; 20 Load T101 and approach air zero
157 ; ATC and neutral index. Move XY at retract then to Z+10.
158 M0 ; NEXT 20 Load T101 and approach air zero
159 M5
160 M9
161 FUNCTION RESET TCPM
162 L M140 MB MAX F300
163 PLANE RESET STAY
164 M48
165 TOOL CALL 101 Z S200
166 M126
167 L M140 MB MAX F300
168 PLANE RESET STAY
169 M11
170 L A+0 B+0 R0 F60 M94
171 M10
172 CYCL DEF 332 Tuning ~
  Q395=0
173 L X+0 Y+0 R0 F150
174 L Z+10 R0 F100
175 ; 21 Datum shift plus 2 mm X
176 ; Shift X origin, command local X0, undo shift and return.
177 M0 ; NEXT 21 Datum shift plus 2 mm X
178 CYCL DEF 7.0 DATUM SHIFT
179 CYCL DEF 7.1 X+2
180 CYCL DEF 7.2 Y+0
181 CYCL DEF 7.3 Z+0
182 L X+0 Y+0 R0 F80
183 CYCL DEF 7.0 DATUM SHIFT
184 CYCL DEF 7.1 X+0
185 CYCL DEF 7.2 Y+0
186 CYCL DEF 7.3 Z+0
187 L X+0 Y+0 R0 F80
188 ; 22 Short XY line and return
189 ; At Z+10 move X+4 Y+2 then return to center.
190 M0 ; NEXT 22 Short XY line and return
191 L X+4 Y+2 R0 F80
192 L X+0 Y+0 R0 F80
193 ; 23 Helical entry in air
194 ; One turn about X0 Y0, descending from Z+10 to Z+9.
195 M0 ; NEXT 23 Helical entry in air
196 L X+3 Y+0 R0 F80
197 CC X+0 Y+0
198 CP IPA+360 Z+9 DR+ F80
199 L Z+10 R0 F100
200 L X+0 Y+0 R0 F100
201 ; 24 200 spot / drill
202 ; One feed stroke to Z-4 and return.
203 M0 ; NEXT 24 200 spot / drill
204 TOOL CALL Z S200
205 M3
206 L X+0 Y+0 R0 F100
207 CYCL DEF 200 DRILLING ~
  Q200=2 ~
  Q201=-4 ~
  Q206=60 ~
  Q202=4 ~
  Q210=0 ~
  Q203=0 ~
  Q204=10 ~
  Q211=0 ~
  Q395=0
208 CYCL CALL
209 L Z+10 R0 F100
210 M5
211 ; 25 200 counterbore with dwell
212 ; One stroke, 2 s bottom dwell, retract.
213 M0 ; NEXT 25 200 counterbore with dwell
214 TOOL CALL Z S200
215 M3
216 L X+0 Y+0 R0 F100
217 CYCL DEF 200 DRILLING ~
  Q200=2 ~
  Q201=-4 ~
  Q206=60 ~
  Q202=4 ~
  Q210=0 ~
  Q203=0 ~
  Q204=10 ~
  Q211=2 ~
  Q395=0
218 CYCL CALL
219 L Z+10 R0 F100
220 M5
221 ; 26 203 chip breaking
222 ; Small breaks and periodic clearance retracts.
223 M0 ; NEXT 26 203 chip breaking
224 TOOL CALL Z S200
225 M3
226 L X+0 Y+0 R0 F100
227 CYCL DEF 203 UNIVERSAL DRILLING ~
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
228 CYCL CALL
229 L Z+10 R0 F100
230 M5
231 ; 27 205 universal peck
232 ; Full pecks to Z-5. Check re-entry above last depth.
233 M0 ; NEXT 27 205 universal peck
234 TOOL CALL Z S200
235 M3
236 L X+0 Y+0 R0 F100
237 CYCL DEF 205 UNIVERSAL PECKING ~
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
238 CYCL CALL
239 L Z+10 R0 F100
240 M5
241 ; 28 201 reaming
242 ; Feed in, dwell, feed out.
243 M0 ; NEXT 28 201 reaming
244 TOOL CALL Z S200
245 M3
246 L X+0 Y+0 R0 F100
247 CYCL DEF 201 REAMING ~
  Q200=2 ~
  Q201=-4 ~
  Q206=60 ~
  Q211=1 ~
  Q208=75 ~
  Q203=0 ~
  Q204=10
248 CYCL CALL
249 L Z+10 R0 F100
250 M5
251 ; 29 202 oriented boring
252 ; Spindle orients at depth and retracts.
253 M0 ; NEXT 29 202 oriented boring
254 TOOL CALL Z S200
255 M3
256 L X+0 Y+0 R0 F100
257 CYCL DEF 202 BORING ~
  Q200=2 ~
  Q201=-4 ~
  Q206=60 ~
  Q211=1 ~
  Q208=100 ~
  Q203=0 ~
  Q204=10 ~
  Q214=1 ~
  Q336=0
258 CYCL CALL
259 L Z+10 R0 F100
260 M5
261 ; 30 204 back boring in air
262 ; Orient, offset, pass through and back-bore toward face.
263 M0 ; NEXT 30 204 back boring in air
264 TOOL CALL Z S200
265 M3
266 L X+0 Y+0 R0 F100
267 CYCL DEF 204 BACK BORING ~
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
268 CYCL CALL
269 L Z+10 R0 F100
270 M5
271 ; 31 241 drill with flood at pilot
272 ; Entry S200, drill S300 with M8, retract with M9.
273 M0 ; NEXT 31 241 drill with flood at pilot
274 TOOL CALL Z S200
275 M3
276 L X+0 Y+0 R0 F100
277 CYCL DEF 241 SINGLE-FLUTED DEEP-HOLE DRILLING ~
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
278 CYCL CALL
279 L Z+10 R0 F100
280 M5
281 M9
282 ; 32 208 helical bore D12
283 ; T101 D8: center orbits at radius 2 to Z-4.
284 M0 ; NEXT 32 208 helical bore D12
285 TOOL CALL Z S200
286 M3
287 L X+0 Y+0 R0 F100
288 CYCL DEF 208 BORE MILLING ~
  Q200=2 ~
  Q201=-4 ~
  Q206=60 ~
  Q334=1 ~
  Q203=0 ~
  Q204=10 ~
  Q335=12 ~
  Q342=0 ~
  Q351=1
289 CYCL CALL
290 L Z+10 R0 F100
291 M5
292 ; 33 252 circular pocket D16
293 ; Tuning roughing. Two 2 mm levels. Watch radial stepover.
294 M0 ; NEXT 33 252 circular pocket D16
295 CYCL DEF 332 Tuning ~
  Q395=3
296 TOOL CALL Z S200
297 M3
298 L X+0 Y+0 R0 F100
299 CYCL DEF 252 CIRCULAR POCKET ~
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
300 CYCL CALL
301 L Z+10 R0 F100
302 M5
303 CYCL DEF 332 Tuning ~
  Q395=0
304 ; 34 262 internal thread mill
305 ; Smooth tuning. D16 RH thread, 1 mm pitch and 4 mm depth.
306 M0 ; NEXT 34 262 internal thread mill
307 CYCL DEF 332 Tuning ~
  Q395=2
308 TOOL CALL Z S200
309 M3
310 L X+0 Y+0 R0 F100
311 CYCL DEF 262 THREAD MILLING ~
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
312 CYCL CALL
313 L Z+10 R0 F100
314 M5
315 CYCL DEF 332 Tuning ~
  Q395=0
316 ; 35 207 right-hand rigid tapping
317 ; Feed knob inactive. S100, pitch 1. Expect reversal at depth.
318 M0 ; NEXT 35 207 right-hand rigid tapping
319 TOOL CALL Z S100
320 M3
321 L X+0 Y+0 R0 F100
322 CYCL DEF 207 RIGID TAPPING NEW ~
  Q200=2 ~
  Q201=-4 ~
  Q239=1 ~
  Q203=0 ~
  Q204=10
323 CYCL CALL
324 L Z+10 R0 F100
325 M5
326 ; 36 207 left-hand rigid tapping
327 ; Feed knob inactive. S100, pitch 1. Expect reversal at depth.
328 M0 ; NEXT 36 207 left-hand rigid tapping
329 TOOL CALL Z S100
330 M4
331 L X+0 Y+0 R0 F100
332 CYCL DEF 207 RIGID TAPPING NEW ~
  Q200=2 ~
  Q201=-4 ~
  Q239=-1 ~
  Q203=0 ~
  Q204=10
333 CYCL CALL
334 L Z+10 R0 F100
335 M5
336 ; 37 209 tapping with chip breaks
337 ; Feed knob inactive. S100, pitch 1. Expect reversal at depth.
338 M0 ; NEXT 37 209 tapping with chip breaks
339 TOOL CALL Z S100
340 M3
341 L X+0 Y+0 R0 F100
342 CYCL DEF 209 TAPPING W/ CHIP BRKG ~
  Q200=2 ~
  Q201=-4 ~
  Q239=1 ~
  Q203=0 ~
  Q204=10 ~
  Q257=2 ~
  Q256=0.5 ~
  Q336=0 ~
  Q403=1
343 CYCL CALL
344 L Z+10 R0 F100
345 M5
346 ; 38 Index A-10 B+15 and clamp
347 ; Retract first. M11, position both axes, M10, approach.
348 M0 ; NEXT 38 Index A-10 B+15 and clamp
349 L M140 MB MAX F300
350 PLANE AXIAL A-10 B+15 STAY
351 M11
352 L A-10 B+15 R0 F60 M94
353 M10
354 CYCL DEF 332 Tuning ~
  Q395=1
355 L X+0 Y+0 R0 F150
356 L Z+10 R0 F100
357 ; 39 Indexed 200 / accurate tuning
358 ; Drill to local Z-4 with external flood, then stop.
359 M0 ; NEXT 39 Indexed 200 / accurate tuning
360 M8
361 TOOL CALL Z S200
362 M3
363 L X+0 Y+0 R0 F100
364 CYCL DEF 200 DRILLING ~
  Q200=2 ~
  Q201=-4 ~
  Q206=60 ~
  Q202=4 ~
  Q210=0 ~
  Q203=0 ~
  Q204=10 ~
  Q211=0 ~
  Q395=0
365 CYCL CALL
366 L Z+10 R0 F100
367 M5
368 M9
369 ; 40 Change to T100 at same attitude
370 ; Retract, M48, load T100. Re-establish A-10 B+15.
371 M0 ; NEXT 40 Change to T100 at same attitude
372 M5
373 M9
374 FUNCTION RESET TCPM
375 L M140 MB MAX F300
376 PLANE RESET STAY
377 M48
378 TOOL CALL 100 Z S200
379 M126
380 L M140 MB MAX F300
381 PLANE AXIAL A-10 B+15 STAY
382 M11
383 L A-10 B+15 R0 F60 M94
384 M10
385 CYCL DEF 332 Tuning ~
  Q395=1
386 L X+0 Y+0 R0 F150
387 L Z+10 R0 F100
388 ; 41 Indexed 200 / T100 / both outlets
389 ; Same plane, M17 plus P3 through T100, one air hole.
390 M0 ; NEXT 41 Indexed 200 / T100 / both outlets
391 M17
392 M7
393 TOOL CALL Z S200
394 M3
395 L X+0 Y+0 R0 F100
396 CYCL DEF 200 DRILLING ~
  Q200=2 ~
  Q201=-4 ~
  Q206=60 ~
  Q202=4 ~
  Q210=0 ~
  Q203=0 ~
  Q204=10 ~
  Q211=0 ~
  Q395=0
397 CYCL CALL
398 L Z+10 R0 F100
399 M5
400 M9
401 FN 10: IF QL1 NE +1 GOTO LBL 71
402 ; 42 Overhead index A-95 B+15
403 ; Full swept clearance required. Index at retract only.
404 M0 ; NEXT 42 Overhead index A-95 B+15
405 L M140 MB MAX F300
406 PLANE AXIAL A-95 B+15 STAY
407 M11
408 L A-95 B+15 R0 F60 M94
409 M10
410 LBL 71
411 FN 10: IF QL4 NE +1 GOTO LBL 74
412 ; 43 Conventional attitude - T100 L path
413 ; Trace the 4 mm then 3 mm legs at Z+6. Spindle stays off.
414 M0 ; NEXT 43 Conventional attitude - T100 L path
415 L M140 MB MAX F300
416 PLANE RESET STAY
417 PLANE AXIAL A-30 B+0 STAY
418 M11
419 L A-30 B+0 R0 F60 M94
420 M10
421 CYCL DEF 332 Tuning ~
  Q395=0
422 L X+1 Y+2 R0 F150
423 L Z+10 R0 F100
424 L Z+6 R0 F80
425 L X+5 R0 F80
426 L Y+5 R0 F80
427 L Z+10 R0 F100
428 ; 44 Overhead attitude - T100 L path
429 ; Expect the same two legs on the part. X/Y signs reverse.
430 M0 ; NEXT 44 Overhead attitude - T100 L path
431 L M140 MB MAX F300
432 PLANE RESET STAY
433 PLANE AXIAL A-150 B+180 STAY
434 M11
435 L A-150 B+180 R0 F60 M94
436 M10
437 CYCL DEF 332 Tuning ~
  Q395=0
438 L X-1 Y-2 R0 F150
439 L Z+10 R0 F100
440 L Z+6 R0 F80
441 L X-5 R0 F80
442 L Y-5 R0 F80
443 L Z+10 R0 F100
444 LBL 74
445 ; 45 Return A0 B0 and clamp
446 ; Retract then neutralize. Check both axis readouts.
447 M0 ; NEXT 45 Return A0 B0 and clamp
448 L M140 MB MAX F300
449 PLANE RESET STAY
450 M11
451 L A+0 B+0 R0 F60 M94
452 M10
453 CYCL DEF 332 Tuning ~
  Q395=0
454 L X+0 Y+0 R0 F150
455 L Z+10 R0 F100
456 ; 46 Cyclic B across zero
457 ; At retract go B359 then B1 then B0 by short paths.
458 M0 ; NEXT 46 Cyclic B across zero
459 L M140 MB MAX F300
460 M126
461 M11
462 L B+359 R0 F30 M94
463 L B+1 R0 F30 M94
464 L B+0 R0 F30 M94
465 M10
466 L X+0 Y+0 R0 F150
467 L Z+10 R0 F100
468 ; 47 TCPM small simultaneous path
469 ; XYZ and AB move together then return, tip stays in air.
470 M0 ; NEXT 47 TCPM small simultaneous path
471 M11
472 FUNCTION TCPM F TCP AXIS POS PATHCTRL AXIS
473 L X+2 Y+1 Z+10 A-2 B+3 R0 F60
474 L X+0 Y+0 Z+10 A+0 B+0 R0 F60
475 FUNCTION RESET TCPM
476 M10
477 ; 48 Legacy M128 / M129 comparison
478 ; Same small tipped path and return to A0 B0.
479 M0 ; NEXT 48 Legacy M128 / M129 comparison
480 M11
481 M128
482 L X+2 Y+1 Z+10 A-2 B+3 R0 F60
483 L X+0 Y+0 Z+10 A+0 B+0 R0 F60
484 M129
485 M10
486 FN 10: IF QL2 NE +1 GOTO LBL 72
487 ; 49 Load calibrated probe T102
488 ; ATC only. No spindle start or probe search.
489 M0 ; NEXT 49 Load calibrated probe T102
490 M5
491 M9
492 FUNCTION RESET TCPM
493 L M140 MB MAX F300
494 PLANE RESET STAY
495 M48
496 TOOL CALL 102 Z S50
497 M126
498 L M140 MB MAX F300
499 PLANE RESET STAY
500 M11
501 L A+0 B+0 R0 F60 M94
502 M10
503 ; 50 Probe enable / disable
504 ; Watch probe ready then off. No contact or spindle start.
505 M0 ; NEXT 50 Probe enable / disable
506 M22
507 CYCL DEF 9.0 DWELL TIME
508 CYCL DEF 9.1 DWELL 5
509 M23
510 LBL 72
511 ; 51 End - restore Standard and park
512 ; End dry and clamped at neutral. Verify status before exit.
513 M0 ; NEXT 51 End - restore Standard and park
514 M5
515 M9
516 M50
517 M53
518 M40
519 CYCL DEF 332 Tuning ~
  Q395=0
520 FUNCTION RESET TCPM
521 L M140 MB MAX F300
522 PLANE RESET STAY
523 M11
524 L A+0 B+0 R0 F60 M94
525 M10
526 M127
527 M30
528 LBL 90
529 ; No valid commissioning preset configured. No tests executed.
530 M0 ; SET VALID PRESET IN QL0 AND RESTART
531 M30
532 END PGM G550_PP_Commisioning MM

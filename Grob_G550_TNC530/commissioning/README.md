# G550 PP Commisioning

[G550_PP_Commisioning.h](./G550_PP_Commisioning.h) is a metric iTNC 530 conversational program for the GROB G550 without a pallet changer. Each test begins at a **mandatory `M0 ; NEXT …`** showing its number and name. The preceding comment describes what to observe. Cycle Start releases that test. At the next numbered stop, record the result before continuing. The full route has 55 tests. The supplied settings run 45. The seven header options enable ten more.

**Before running, set up and verify WCS 1 (row 1 in the TNC preset table) as the commissioning coordinate system.** The program selects this existing row. This is a hand-authored machine-function test. Use a separate run posted from Fusion to qualify an actual production toolpath.

## Prepare the machine

1. On the control, identify the NC software version and the installed cycle options. The reference used here is **iTNC 530, 60642x-04**. Review the program in the matching HEIDENHAIN Programming Station or control Test Run first. Cycle 247 has no effect in Test Run. Check the selected preset separately on the machine. The simulator also cannot establish the behavior of the installed GROB PLC. [HEIDENHAIN manuals by software version](https://content.heidenhain.de/doku/tnc_guide/html/en/index/1242135142456/1242135142480/1398172857071/1398172857071.html) · [Cycle 247, p. 286](https://content.heidenhain.de/doku/tnc_guide/pdf_files/iTNC530/60642x-04/zyklen/670388-24.pdf#page=286)
2. In an empty work zone, measure the commissioning origin and verify the X, Y and Z values in **preset row 1** with A0 B0, neutral orientation and no basic rotation. If row 1 holds a production setup, preserve it before assigning the commissioning origin. In this program Z is the horizontal spindle axis. Set local Z0 in free space. The holes reach local Z−6, the approach is Z+10, and the largest programmed pocket is Ø16. Also clear the boring disengagement configured on the control, both tool assemblies, the tool changer, the **entire** positive spindle-axis retract, and the table sweep at every enabled attitude. Those three local dimensions describe the test geometry only. Verify holder and machine-body clearance independently.
3. Check the tool assignments below against the actual tool table and magazine. Use short, measured, balanced test assemblies. T100 and T101 must be suitable for the commanded directions and speeds. Check spindle operation at 100, 200 and 300 rpm, including reversal, on this spindle. The tool numbers were supplied for commissioning. Their actual geometry, pocket assignments and coolant capability remain shop inputs.
4. Start referenced and stationary at A0 B0 with clearance already established for the current spindle contents. Spindle, coolant, probe, conveyor, extraction and washdown should be off. Establish a neutral working plane, TCP off, no active mirror/scale/datum shift, and no residual coolant pressure override. Close the enclosure. The coolant stages intentionally discharge real fluid in air.
5. Leave `QL0 = +1` for WCS 1. Set QL1–QL7 for the verified options below. Start at block 0 in Single Block. After step 01 selects the preset, confirm on the TNC that row 1 is active and that the displayed work coordinates match the known starting position before releasing the retract in step 02. Read the complete next test on the program display. Only after the machine actions are understood should a whole test be run between its two stops.

| Tool | Required setup |
| --- | --- |
| T100 | Short magazine tool with an open through-coolant passage. Verify the tool and holder pressure rating, P3 pressure and spindle orientation suitability. Used for flood, internal coolant, the 5/8 bar tests and later indexed air drilling. |
| T101 | Short Ø8 mm center-cutting mill or suitable test tool with actual effective radius 4 mm and measured length recorded. Used for the drilling and milling motions in free space. Check tool-table pitch compatibility for the right- and left-hand tapping tests. A populated incompatible PITCH entry can raise an alarm. |
| T102 | Optional calibrated workpiece probe in a magazine pocket. Its only test is switch-on and switch-off at retract. |

| Header setting | Supplied | Operator action |
| --- | --- | --- |
| `QL0` | 1 | Cycle 247 selects WCS 1 from the preset table. It remains selected after the program. |
| `QL1` | 0 | Set to 1 only after proving the full sweep to A−95° and back with T100. Adds step 42. |
| `QL2` | 0 | Set to 1 if T102 is the verified workpiece probe. Adds steps 49–50. |
| `QL3` | 0 | Set to 1 if external and through-tool air are both installed and approved for T100. Adds steps 14–15. |
| `QL4` | 0 | Set to 1 after verifying clearance for T100, its holder and the table throughout both indexed approaches, the A−30° B0° to A−150° B+180° sweep, and the return to neutral. Adds steps 43–44 independently of step 42. |
| `QL5` | 0 | Leave at 0 to retain the current table load setting. For the verified combined workpiece and fixture mass, enter 1 (≤270 kg), 2 (>270 to 540 kg), or 3 (>540 to 800 kg). Step 02A writes that class. The program leaves it set. Check the active class for the next setup. |
| `QL6` | 0 | Set to 1 for a fitted and approved 100% extractor. Adds step 10A. |
| `QL7` | 0 | Set to 1 after proving the full machine-coordinate Y travel to +555 mm with the tool retracted and A/B clamped at zero. Adds step 51A. |

## Using the stops

The first tool load in step 03 goes directly from `M47` to `TOOL CALL 100`. Steps 20, 40 and the optional step 49 include an inspection stop. Enable Optional Stop on the control to observe the outgoing tool at the tunnel entrance at `M1` before `TOOL CALL`. With Optional Stop off, the control continues through `M1`.

The feed potentiometer can help observe ordinary feed moves. **It does not control an ATC/PLC sequence or guarantee control over an internal rapid. In rigid tapping cycles 207 and 209 the feed override is disabled.** Those tests use S100 and 1 mm pitch, equivalent to 100 mm/min synchronized feed at nominal speed. Verify the spindle and rapid override behavior for the installed control before releasing them. Certain cycles carry out a complete internal sequence after a single Cycle Start. The hand-written commissioning program retains explicit full-travel retracts to exercise the HEIDENHAIN function. Production output from the G550 post uses GROB `M47` for automatic retracts. The full-travel test blocks request `M140 MB MAX F300`; the destination is still the positive tool-axis travel limit. [iTNC 530 Cycle Programming, pp. 108 and 111](https://content.heidenhain.de/doku/tnc_guide/pdf_files/iTNC530/60642x-04/zyklen/670388-24.pdf#page=108) · [Klartext Programming, M140, p. 398](https://content.heidenhain.de/doku/tnc_guide/pdf_files/iTNC530/60642x-04/bhb/737759-23.pdf#page=398)

If the action differs from the announcement, stop using the machine’s normal stop procedure. Record the step, NC block, tool, displayed axes and PLC message. After an interruption, establish the actual machine state before restarting from block 0. A jump to a numbered stop can skip a tool change, clamp command, pressure reset or frame selection.

| Steps | What to observe |
| --- | --- |
| 01–06 | The preset display and retract direction, T100 load and T101 preselection, both spindle directions, and optional-stop input. Step 06 tests `M1`; every stage boundary uses `M0` even with Optional Stop switched off. After verifying the load mass, 02A can set the B-axis drive class. |
| 07–11 | Manual conveyor start/stop, continuous and timed Cycle 329, then extraction and washdown separately. Timed mode runs for 5 s, pauses for 5 s and starts again before `M50`. Optional step 10A requests full extraction. |
| 12–19 | Low/high external flood, fitted air jets, T100 P3, Cycle 330 at 5 bar, then external HP plus through-tool 8 bar with extraction and washdown. In step 19 check that `M7` uses P3 again. The programmed reset is `Q1540=0 Q1541=0` before `M9`. |
| 20–23 | T101 load, approach, +2 mm datum shift and cancellation, XY line, and a one-turn helix with 1 mm axial descent. |
| 24–31 | Cycle 200 drilling and bottom dwell, 203 chip breaking, 205 universal pecking, 201 reaming, 202 oriented boring, 204 reverse-side boring and 241 deep-hole drilling. Cycle 241 changes speed and switches external coolant at pilot depth. Step 24A checks Cycle 240 centering by depth. Step 27 exercises Cycle 205, which the post selects automatically for full-retract deep drilling. |
| 32–37 | 208 helical bore, 252 circular pocket with Roughing tuning, 262 thread milling with Smooth tuning, 207 right- and left-hand tapping, and 209 chip-breaking tapping. Watch the spindle reverse in the tapping steps and distinguish helical milling from synchronized axial travel. |
| 38–41 | Accurate tuning and indexed drilling at A−10° B+15°. The T101→T100 change presents the tool tip at the tunnel entrance with `M47`. Enable Optional Stop to inspect it at `M1` with the tilted plane retained. On Cycle Start, `TOOL CALL` loads T100. The program commands the **same plane again** with `STAY`, retracts the incoming tool to the tunnel entrance with `M47`, positions A/B, clamps, and approaches. Verify the second air hole repeats the first location with both coolant outlets active. |
| 42 | Optional overhead index to A−95° B+15°. The tool stays retracted while the table moves and clamps. |
| 43–44 | Optional comparison of the post’s Conventional and Overhead attitudes. Trace the same asymmetric L on the same inclined face with T100. See the coordinates below. |
| 45–48 | Return to neutral and check B0→359→1→0 on the short path. Then compare the small simultaneous XYZ/A/B path with `FUNCTION TCPM` and with `M128`. Watch the tool tip relative to the commissioning preset. Each path returns A/B to zero before canceling compensation. Step 47 sets Smooth tuning with Q396=0.010 mm and Q397=0.010°. Step 48 restores Standard with its presets. |
| 49–51 | Optional T102 load and probe ready/off indication with `M22/M23`. The last stage restores Standard tuning, turns auxiliaries off, retracts, returns A/B to zero, clamps, cancels shortest-path mode and executes `M30`. The last tool stays loaded. Optional step 51A parks at machine Y+555 mm before M127. |

Record pass/fail or skipped against each `NEXT` number. For the coolant checks, record the displayed pressure and active outlets. For the indexed tool change, record A/B before and after. For tuning, check the selected mode on the control; finish quality and dimensional accuracy require a cut and measurement.

### Comparing Conventional and Overhead (steps 43–44)

The two stops reproduce the indexed plane and coordinate changes that the G550 post emitted for duplicate Fusion operations with **Indexed attitude** explicitly set to **Conventional** and **Overhead**. The commissioning program uses a short L in free space, with the spindle stopped and reduced positioning feeds. Both passes use T100, WCS 1 and Standard tuning. Each commissioning pass begins with an additional full-travel retract and plane reset, selects the new plane with `PLANE AXIAL … STAY`, commands tunnel clearance with `M47`, releases the rotary clamp with `M11`, positions A/B, then clamps with `M10` before approaching.

| Point in travel order | Conventional XY at A−30° B0° | Overhead XY at A−150° B+180° |
| --- | --- | --- |
| Start | +1, +2 | −1, −2 |
| Corner after 4 mm | +5, +2 | −5, −2 |
| End after another 3 mm | +5, +5 | −5, −5 |

Both passes approach at local Z+10, trace the L at Z+6 and retract to Z+10. Compare the traces relative to the **workpiece** in simulation. Both should start at the same point on the inclined face, reach the same corner first and finish at the same endpoint. On the machine, record the displayed A/B after each index and confirm clamping before the XY approach. Step 45 retracts before returning to neutral.

To check the Fusion operation properties separately, post two consecutive operations. With **Extraction timing** set to **With any liquid coolant**, use flood in both and select **30% extraction (M41)** for the first and **No extraction** for the second. Check the NC for `M41` during the first and `M40` by the second. For Cycle 332, set one operation to linear 0.020 mm and rotary 0, then set both fields to 0 in the next. The first cycle should include only the Q396 override, and the next should contain only Q395. The machine-function tests below use explicit NC blocks.

## Coverage boundaries

- **Contact probing, preset writing and tool-wear updates** need a calibrated probe and a known artifact. Testing surface, bore, corner or pitch-circle cycles in empty space would produce missing-contact alarms. Use the [workpiece inspection guide](../README.md#workpiece-probing-and-inspection) for the separate contact prove-out. Cycle 247 in the commissioning program selects an existing preset.
- **GROB Cycle 331** is exercised only for the verified load class in QL5. Check the installed cycle dialog for Q1591 before enabling step 02A. Record the previous class if the next job requires it.
- **Angular alignment** needs real contact. Use a backed-up spare numbered preset, a calibrated workpiece probe and a square reference with accessible front and side faces. At A0 B0, introduce a small known B angle. Use **Measure angle only** on the front and side pairs and compare Q150 for sign and magnitude, then reverse the point order. Prove **Align B axis** on each face separately. For the side wall, confirm machine support for FN 25 on B before setting a correction limit. Verify the residual angle, reload the preset, change tools, command nominal B0 again and remeasure the reference. For an A−90° XY edge, verify that tilted Cycle 403 with automatic axis selection moves B and preserves A. Record the NC software number and results before enabling the corresponding post setting. [Angular alignment setup](../README.md#angular-alignment)
- **BLUM tool laser** needs a separate prove-out with a calibrated laser and a backed-up tool row. Post a known drill with **Centered length (583)** and **Break control**. Verify the numbered tool, measured length and wear reset, then check Cycle 586 against a known tool and confirm the next approach. Use a straight-edge cutter with verified table offsets for Cycles 584 and 585. Confirm the failure branch with the machine’s approved failed-tool test and verify alarm 1072 occurs before any cut. For Cycle 418, probe a known four-hole artifact into a spare preset row and compare the stored XY with the intersection of its diagonals.
- **Pallet Cycle 320** and pallet commands are outside this test because this G550 has no pallet changer. The program also excludes service functions, interlock bypasses and `M57`, which disables through-spindle pressure monitoring. Work-area flushing is exercised with `M52/M53`.
- **Pressure and travel limits** are installation checks. This program tests a setpoint change at 5 bar and another at 8 bar. It does not command 38 bar or either A-axis travel limit. The indexed tests check practical motion, clamping and restoration without a limit-seeking move.

### Programming references

HEIDENHAIN *iTNC 530 Cycle Programming*, 60642x-04, chapters 2–5 and 11, covers cycle calls, drilling, boring, tapping, pocket milling and datum functions. The *Klartext Programming* handbook covers program stops, M140, PLANE AXIAL with STAY, shortest rotary travel and TCPM. Use the edition matching the installed NC software for final control acceptance. [Cycle Programming](https://content.heidenhain.de/doku/tnc_guide/pdf_files/iTNC530/60642x-04/zyklen/670388-24.pdf) · [Klartext Programming](https://content.heidenhain.de/doku/tnc_guide/pdf_files/iTNC530/60642x-04/bhb/737759-23.pdf)

The GROB G550 G1 *Postprozessorinformation*, pp. 11–15 and 27–34, documents the tunnel macros, load class, extraction option and tuning examples. The other machine-specific references are the supplied GROB *M-Funktionen*, revision 14_001, and *GROB-Zyklen*, pp. 5–9, for conveyor, coolant pressure, load class and tuning. The rotary layout, tool-change sequence and coolant combinations follow this repository’s [G550 post](../Grob_G550_TNC530.cps).

## Test index

The **TNC block** is the numbered `M0` that announces each test on the control. **File line** locates the same stop in the NC source.

| Step | Test | What the operator should verify | TNC block | File line |
| --- | --- | --- | ---: | ---: |
| 01 | Select WCS 1 - verify DRO | Activate preset row 1 with Cycle 247. Before releasing the next stop, check the active row and compare the displayed XYZ with your known starting position. | 15 | [16](./G550_PP_Commisioning.h#L16) |
| 02 | Reset frame and retract Z | Observe the positive tool-axis retract after the spindle, coolant and TCPM are switched off and the working plane is reset. Check its direction and endpoint. | 19 | [21](./G550_PP_Commisioning.h#L21) |
| 02A | Cycle 331 table load | Check the combined mass and the selected Q1591 load class on the installed Cycle 331 dialog. Record the selected class and check it before the next job. | 37 | [39](./G550_PP_Commisioning.h#L39) |
| 03 | Load T100 and preselect T101 | Watch the M47 and tool-change sequence. Confirm T100 is in the spindle, T101 is preselected, and A/B are clamped at zero. | 42 | [45](./G550_PP_Commisioning.h#L45) |
| 04 | Spindle clockwise 200 rpm | Check the spindle direction display during four seconds of clockwise rotation at 200 rpm. Confirm the spindle stops before the next stage. | 57 | [61](./G550_PP_Commisioning.h#L61) |
| 05 | Spindle reverse 200 rpm | Repeat at 200 rpm counterclockwise. Compare the direction indication with step 04 and verify that M5 stops the spindle. | 64 | [68](./G550_PP_Commisioning.h#L68) |
| 06 | Optional stop input M1 | Check the panel’s Optional Stop setting. An enabled input produces an extra stop at M1. The next numbered M0 always stops the program. | 71 | [75](./G550_PP_Commisioning.h#L75) |
| 07 | Manual conveyor M51 / M50 | Watch the conveyor start on M51, run for three seconds and stop on M50. This checks manual control before the timed-cycle tests. | 75 | [79](./G550_PP_Commisioning.h#L79) |
| 08 | Conveyor continuous | Cycle 329 requests continuous conveyor operation with zero off-time. Check that the conveyor runs throughout the three-second observation period until M50. | 82 | [86](./G550_PP_Commisioning.h#L86) |
| 09 | Conveyor timed 5 on / 5 off | Observe a five-second run, a five-second pause and a restart during the 13-second observation window. Confirm M50 ends the sequence. | 89 | [95](./G550_PP_Commisioning.h#L95) |
| 10 | Enclosure extraction | Check for 30% extraction when M41 starts it. After five seconds M40 should switch it off again. | 96 | [104](./G550_PP_Commisioning.h#L104) |
| 10A | Full extraction M42 | With `QL6=1`, check the full-extraction indication on M42. Compare it with M41 in step 10 and confirm M40 stops it after five seconds. | 104 | [112](./G550_PP_Commisioning.h#L112) |
| 11 | Enclosure washdown | Watch the enclosure washdown outlets run for four seconds on M52. Confirm that flow stops when M53 is issued. | 112 | [120](./G550_PP_Commisioning.h#L120) |
| 12 | M8 low external flood | Observe low-pressure external flood for four seconds. Check which outlet supplies fluid and confirm M9 stops the flow. | 119 | [127](./G550_PP_Commisioning.h#L127) |
| 13 | M17 high external flood | Compare the external high-pressure outlet on M17 with the low-pressure flood in step 12. Check that M9 shuts it off after four seconds. | 126 | [134](./G550_PP_Commisioning.h#L134) |
| 14 | M34 external air | With `QL3=1`, check that air comes from the external nozzle for three seconds and stops on M9. | 134 | [142](./G550_PP_Commisioning.h#L142) |
| 15 | M33 through-tool air | With `QL3=1`, check that air exits T100’s open passage for three seconds and stops on M9. | 141 | [149](./G550_PP_Commisioning.h#L149) |
| 16 | Through-tool coolant at P3 | Clear the Cycle 330 override, then observe through-tool coolant on M7. Record the indicated pressure against T100’s P3 tool-table setting. | 149 | [157](./G550_PP_Commisioning.h#L157) |
| 17 | Cycle 330 - 5 bar | Cycle 330 requests 5 bar through T100. Check the indicated pressure and outlet, then observe the return to tool-table pressure control and coolant shutdown. | 157 | [167](./G550_PP_Commisioning.h#L167) |
| 18 | Both outlets / extraction / wash | Watch external high-pressure flood and 8 bar through-tool coolant run together with extraction and washdown. Confirm both outlets and both auxiliaries switch off. | 165 | [179](./G550_PP_Commisioning.h#L179) |
| 19 | Check return to P3 | Restart through-tool coolant using M7 alone. Compare the pressure with step 16 to confirm that the preceding 8 bar override has cleared. | 178 | [196](./G550_PP_Commisioning.h#L196) |
| 20 | Load T101 and approach air zero | At M1, inspect the outgoing T100 at the tunnel entrance. Resume and verify the T101 load and neutral rotary positioning. Confirm the tool positions over X0 Y0 at retract before approaching local Z+10. | 185 | [203](./G550_PP_Commisioning.h#L203) |
| 21 | Datum shift plus 2 mm X | With a +2 mm X datum shift, command local X0. Watch the outward move, then verify that canceling the shift and commanding X0 returns to the original position. | 205 | [224](./G550_PP_Commisioning.h#L224) |
| 22 | Short XY line and return | Follow the diagonal from the origin to X+4 Y+2 and back. Z should remain at +10 throughout both moves. | 218 | [237](./G550_PP_Commisioning.h#L237) |
| 23 | Helical entry in air | Watch one full turn about X0 Y0 at a 3 mm radius while Z descends by 1 mm. Verify the return to clearance and center. | 223 | [242](./G550_PP_Commisioning.h#L242) |
| 24 | 200 spot / drill | Watch Cycle 200 feed to local Z−4 in one stroke. Check that the tool retracts and the spindle stops after the cycle. | 231 | [250](./G550_PP_Commisioning.h#L250) |
| 24A | Cycle 240 centering by depth | With T101 in free space, observe Cycle 240 in depth mode. Check one stroke to local Z−2 at 60 mm/min and the return to Z+10. | 241 | [269](./G550_PP_Commisioning.h#L269) |
| 25 | 200 counterbore with dwell | Repeat the drilling stroke to Z−4 and observe the two-second dwell at the bottom before the tool retracts. Compare with step 24. | 251 | [287](./G550_PP_Commisioning.h#L287) |
| 26 | 203 chip breaking | Watch Cycle 203 advance in 1 mm plunges. Look for short chip-breaking lifts and a clearance retract after every two plunges as depth permits. | 261 | [306](./G550_PP_Commisioning.h#L306) |
| 27 | 205 universal peck | Follow the successive pecks to Z−5. Watch the tool withdraw and re-enter above the previous depth before the next feed stroke. | 271 | [330](./G550_PP_Commisioning.h#L330) |
| 28 | 201 reaming | Observe the reaming stroke at 60 mm/min, the one-second bottom dwell, and the controlled withdrawal at 75 mm/min. | 281 | [357](./G550_PP_Commisioning.h#L357) |
| 29 | 202 oriented boring | Watch the spindle orient at the bottom of the bore. Verify the configured lateral disengagement and the subsequent withdrawal. | 291 | [374](./G550_PP_Commisioning.h#L374) |
| 30 | 204 back boring in air | Follow the offset entry through a simulated 4 mm wall and the reverse-side boring stroke toward its back face. Watch the lateral clearance during passage. | 301 | [393](./G550_PP_Commisioning.h#L393) |
| 31 | 241 drill with flood at pilot | Observe pilot entry at 200 rpm, the change to 300 rpm with external flood for drilling to Z−6, and the coolant shutdown during withdrawal. | 311 | [415](./G550_PP_Commisioning.h#L415) |
| 32 | 208 helical bore D12 | With the Ø8 tool, watch its center orbit at a 2 mm radius for a Ø12 bore. It descends 1 mm per turn to Z−4. | 322 | [441](./G550_PP_Commisioning.h#L441) |
| 33 | 252 circular pocket D16 | Observe Roughing tuning and the radial passes at two depth levels for the Ø16 pocket. Check that Standard tuning returns after the cycle. | 332 | [460](./G550_PP_Commisioning.h#L460) |
| 34 | 262 internal thread mill | Observe Smooth tuning during the Ø16 right-hand internal thread-milling helix with 1 mm pitch. Confirm the tool retracts and Standard tuning returns. | 344 | [490](./G550_PP_Commisioning.h#L490) |
| 35 | 207 right-hand rigid tapping | At 100 rpm and +1 mm pitch, watch spindle and axial feed synchronize to Z−4. Check reversal and synchronized withdrawal. Feed override is inactive. | 356 | [515](./G550_PP_Commisioning.h#L515) |
| 36 | 207 left-hand rigid tapping | Compare with step 35. The left-hand cycle uses the opposite spindle direction and −1 mm pitch, reverses at depth and withdraws in sync. | 366 | [530](./G550_PP_Commisioning.h#L530) |
| 37 | 209 tapping with chip breaks | Watch the intermediate chip-breaking reversal after 2 mm, then the resumed synchronized stroke to Z−4 and final withdrawal. Feed override is inactive. | 376 | [545](./G550_PP_Commisioning.h#L545) |
| 38 | Index A-10 B+15 and clamp | Check that the spindle retracts before A/B index to −10°/+15°. Verify the rotary clamp engages and Accurate tuning is selected before the approach. | 386 | [564](./G550_PP_Commisioning.h#L564) |
| 39 | Indexed 200 / accurate tuning | With external flood on, watch Cycle 200 drill to local Z−4 on the inclined face. Note the hole location for comparison after the tool change. | 398 | [577](./G550_PP_Commisioning.h#L577) |
| 40 | Change to T100 at same attitude | At M1, check the T101 tip at the tunnel entrance and the active tilted plane. Resume and verify the T100 load, and the return to clamped A−10° B+15°. | 410 | [598](./G550_PP_Commisioning.h#L598) |
| 41 | Indexed 200 / T100 / both outlets | Compare T100’s hole with T101’s hole in step 39. Both should reach the same workpiece location and depth, with both coolant outlets active for T100. | 430 | [619](./G550_PP_Commisioning.h#L619) |
| 42 | Overhead index A-95 B+15 | With `QL1=1`, check that T100 remains retracted during the sweep to A−95° B+15°. Observe the displayed angles and clamp status at the end of the move. | 444 | [642](./G550_PP_Commisioning.h#L642) |
| 43 | Conventional attitude - T100 L path | With `QL4=1`, record A−30° B0°. At Z+6, T100 traces the 4 mm leg and then the 3 mm leg. Identify the start, corner and endpoint on the inclined face. | 455 | [653](./G550_PP_Commisioning.h#L653) |
| 44 | Overhead attitude - T100 L path | With `QL4=1`, record A−150° B+180°. X and Y change sign. Verify that T100 traces the same start, corner and endpoint in the same order relative to the workpiece. | 472 | [671](./G550_PP_Commisioning.h#L671) |
| 45 | Return A0 B0 and clamp | Observe the retract before the plane reset and return to A0 B0. Confirm clamping and Standard tuning before the approach to X0 Y0 Z+10. | 490 | [690](./G550_PP_Commisioning.h#L690) |
| 46 | Cyclic B across zero | Watch B move from 0° to 359°, across zero to 1°, and back to 0°. Each move should take the short path with the tool retracted. | 502 | [703](./G550_PP_Commisioning.h#L703) |
| 47 | TCPM small simultaneous path | Check Smooth tuning with Q396=0.010 mm and Q397=0.010°. With FUNCTION TCPM active, observe the combined XYZ/A/B path relative to WCS 1 and the return to A0 B0. | 515 | [716](./G550_PP_Commisioning.h#L716) |
| 48 | Legacy M128 / M129 comparison | Verify Cycle 332 restores Standard with its presets. Compare the M128 tip path to step 47 and check M129 before the rotary clamp engages. | 525 | [729](./G550_PP_Commisioning.h#L729) |
| 49 | Load calibrated probe T102 | With `QL2=1`, inspect T100 at M1. Resume and verify the T102 probe load and the return to clamped A0 B0 at retract. The spindle should remain stopped. | 536 | [741](./G550_PP_Commisioning.h#L741) |
| 50 | Probe enable / disable | With `QL2=1`, watch the probe-ready indication after M22, then confirm M23 switches it off after five seconds. The program makes no contact move. | 553 | [758](./G550_PP_Commisioning.h#L758) |
| 51 | End - restore Standard and park | Verify auxiliaries off, Standard tuning restored, spindle retracted and A/B clamped at zero. M127 cancels shortest-path mode before M30 ends the program. | 561 | [766](./G550_PP_Commisioning.h#L766) |
| 51A | Park at machine Y+555 | With `QL7=1`, verify A/B are clamped at neutral. Watch the single Y move to +555 mm on the machine-coordinate display at F150. The production post parks at +555 mm at FMAX by default. The Fusion machine definition sets Y home to +600 mm. | 578 | [784](./G550_PP_Commisioning.h#L784) |

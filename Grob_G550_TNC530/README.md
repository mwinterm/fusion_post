# GROB G550 · HEIDENHAIN iTNC 530

## Install in Fusion

1. Import [Grob_G550_TNC530.cps](./Grob_G550_TNC530.cps) into the Fusion **Post Library**. The supplied machine looks for `cloud://Grob_G550_TNC530.cps`. To use a local copy, import it under **My Posts → Local** and select that copy in the machine’s post processor settings.
2. Import [GROB G550.mch](./GROB%20G550.mch) into the **Machine Library**, then select it in the Manufacture setup. Link the imported post to the machine so its operation properties appear under **Post Process**.
3. Select **Grob_G550_TNC530** when posting the NC program. The main output is a conversational HEIDENHAIN `.h` file. [Autodesk Post Library instructions](https://help.autodesk.com/cloudhelp/ENU/Fusion-CAM/files/MFG-ADD-POST-PROCESSOR-TO-LIBRARY.htm)

## Machine setup

The coordinate reference is the [Fusion G550 machine definition](./GROB%20G550.mch). The built-in configuration uses its linear travel limits in machine coordinates: X −400 to +400 mm, Y −370 to +650 mm and Z +85 to +1105 mm. X and Z move the spindle head, and Y moves the table. The G550 has no pallet changer. The A trunnion carries the B rotary table. At neutral, spindle Z is horizontal, A rotates about X and B rotates about Y. Align the Fusion setup with the machine preset in that orientation. **A travel is −180° through +45°. B rotates continuously in either direction with no travel limit.** The built-in post writes B angles from 0° to 360° and wraps the displayed angle on successive turns.

If you select a Fusion machine definition, configure B for continuous rotation. The post accepts both wrapped and unbounded B angles and uses the definition's measured offsets, travel limits and simulation model.

Indexed machining uses `PLANE AXIAL`, which requires the PLANE software option and FCL 3 on the iTNC 530. The post commands both table angles explicitly and transforms the cutting coordinates for the operation's XY orientation. This handles the top face at A−90° with a nonzero B angle. Simultaneous machining defaults to `FUNCTION TCPM F TCP AXIS POS PATHCTRL AXIS` and `FUNCTION RESET TCPM`. Turn off **Use function TCPM** to output `M128` and `M129`. [HEIDENHAIN programming manual, PLANE AXIAL](https://content.heidenhain.de/doku/tnc_guide/pdf_files/iTNC530/60642x-04/bhb/737759-23.pdf#page=506)

The supplied machine definition and the built-in configuration use rapid rates of 65/50/80 m/min for X/Y/Z and 9,000/18,000°/min for A/B. The HSK-A63 spindle is rated at 40 kW continuous, 52 kW intermittent and 83 Nm peak. The post checks commanded spindle speeds against 12,000 rpm, including Cycle 241 entry and drilling speeds. A lower limit in the selected machine definition takes precedence. Numeric tool IDs from 0 to 30,000 are independent of magazine pocket count. T0 is reserved for an empty spindle.

### Choosing the indexed attitude

With the G550 machine and its linked post selected in the setup, edit the operation and open **Post Process → Indexing → Indexed attitude**. The choice applies to that operation. [Autodesk post processor guide, operation properties](https://cam.autodesk.com/posts/posts/guides/Post%20Processor%20Training%20Guide.pdf)

| Choice | A-axis solution |
| --- | --- |
| Automatic (default) | Uses the machine's rotary preferences and the current A/B position. |
| Conventional | Selects the solution from A−90° through A+45°, within the configured travel. |
| Overhead | Selects the solution from A−180° through A−90°, within the configured travel. |

For example, A−30° B+20° and A−150° B+200° give the same tool direction. The post recalculates XY for the selected attitude. At exactly A−90° the attitudes meet and either choice accepts the same tilt. If the requested side is unreachable, posting stops with the operation name. Use **Automatic** for simultaneous or polar machining. The posted A/B angles appear in the rotary positioning block before the approach.

## Machining accuracy

**Preferences → GROB tuning mode** sets the program default for Cycle 332. It defaults to **Standard**. Under **Post Process → Machining accuracy → GROB tuning mode**, each operation defaults to **Use post setting**. Choose **Standard** (Q395=0), **Accurate (Genau)** (1), **Smooth (Sauber)** (2), or **Roughing (Schruppen)** (3) to override the program for that operation.

Each operation writes Cycle 332 before its approach. Under **Machining accuracy**, **Linear tolerance (mm, 0 = preset)** sets Q396 and **Rotary tolerance (deg, 0 = preset)** sets Q397 for TCPM. Leave either at 0 to omit that parameter and use the selected mode’s preset. Existing Fusion operations that saved either field as `-1` also use the preset for that field. Explicit overrides can be up to 1.000 mm or 1.000° and are rounded to 0.001 mm or 0.001°. Both fields keep their stated units in inch programs. At program end the post restores **Standard** and its presets after a custom mode or tolerance. Cycle 332 controls GROB tuning.

**Table load class** applies once per program before the first rotary move. **Use machine setting** leaves the installed B-axis drive tuning in effect. For a known combined fixture and workpiece mass, choose **Up to 270 kg**, **Over 270 to 540 kg** or **Over 540 to 800 kg**. These write Cycle 331 with Q1591=1, 2 or 3. The post leaves the class set at program end. Confirm the active class when the setup changes.

### Built-in post settings

Use these metric settings as the starting point for the G550. Fusion applies the operation tolerance when calculating the toolpath, the post applies its tolerance when converting curves to straight moves, and the TNC applies the Cycle 332 tuning preset when executing the program.

| Fusion property | Setting | Effect on NC output |
| --- | --- | --- |
| Allow helical moves | On | Preserves eligible XY helices with a Z component, such as bore entries. |
| High feedrate mapping | Preserve rapid movement | Outputs rapid travel as `L … FMAX`. |
| High feedrate | 9,999 mm/min | Supplies the feed when a rapid is mapped to a feed move. The control sets the speed for `FMAX`. |
| Maximum circular radius | 1,000 mm | Larger-radius arcs are converted to straight moves. |
| Minimum chord length | 0.250 mm | Filters partial arcs whose endpoints are closer than this distance. Full circles are exempt. |
| Minimum circular radius | 0.010 mm | Smaller-radius arcs are converted to straight moves. |
| Tolerance | 0.002 mm | Sets the allowed deviation when the post approximates a curve with straight moves. |

## Program output

**Write version** and **Show notes** default to on. The header includes the numeric CPS `$Revision`, the posting computer’s local creation date and time, work offsets, coolant settings, and extraction and washdown modes. The revision field currently carries Autodesk base revision `44245` and changes when that field is updated. The timestamp uses `YYYY-MM-DD  HH:MM:SS`. Offset 0 is printed as `active preset`. Operation notes appear as comments at the start of each operation.

**Parametric feed** defaults to off. Turn it on to use Q parameters for eligible milling feeds. For example, editing the cutting feed assigned to `Q50` changes the moves that use `FQ50` until the program reassigns it. Drilling cycles keep their own feed parameters.

**Use subroutines** defaults to **No**, which writes operations inline. **Patterns** can reuse a toolpath across compatible pattern instances. **All Operations** gives each eligible operation its own subroutine. **Cycles** can reuse a list of five or more hole positions. Cycle matching checks the point count and the start and end positions. Use this option only for matching hole layouts because intermediate positions are not compared individually.

**Use files for subroutines** defaults to off. Embedded routines use `CALL LBL` in the main file. Turning it on writes separate files referenced by `CALL PGM`. Transfer those files alongside the main program.

## Machine functions

| Fusion operation | G550 output |
| --- | --- |
| Retract and reset the working plane | `TOOL CALL Z` establishes the spindle axis at startup. The post uses `L M140 MB MAX` for spindle-axis retracts and `PLANE RESET STAY` to cancel the working plane without indexing A/B. Same-tool indexing and program-end parking use these standard commands. |
| Index and cut | After the explicit tool-axis retract, `M47` retracts to the tunnel entrance and preserves the datum shift and tilted plane. `M11` releases the axes for positioning and `M10` clamps them for indexed cutting. The axes stay released along simultaneous toolpaths. |
| Tool change | For the first load or with **Optional stop** cleared, the post issues `M48` immediately before the numbered or named `TOOL CALL`. For later changes with **Optional stop** selected, spindle and cutting coolant stop, then `M47` presents the outgoing tool tip at the tunnel entrance with the working plane retained. `M1` pauses there if enabled on the control. `M48` then clears the tilted plane and datum shift before `TOOL CALL`. The post uses `M140 MB MAX` with the incoming tool for indexing clearance. After the call the post reissues `M126` and the work plane, and sets the operation’s Cycle 332 tuning mode before the approach. **Preload tool** defaults to on and emits `TOOL DEF` for the next tool unless it is marked for manual change. For a hand-loaded tool, create the tool-table entry without a magazine pocket so the GROB control runs its loading routine. |
| External flood coolant | Select **Flood** in the operation. In **Post Process → External flood pressure**, choose **Use post setting**, **Low** (`M8`) or **High** (`M17`). The program default is Low. The selected pressure also applies to indexed gun drilling and determines whether high-pressure extraction or washdown starts. |
| Through-tool coolant | Select **Through tool** in the operation. Under **Post Process → Coolant pressure**, **Through-tool pressure** defaults to **Tool table definition (P3)**. Select **Use post setting** to inherit the program setting. For an operation-specific pressure, select **Value** and enter **4 to 38** whole bar in **Operation through-tool pressure (bar)** directly below the dropdown. |
| External and through-tool coolant together | Select **Flood and Through Tool** in Fusion. The post starts high-pressure external coolant (`M17`) and through-spindle coolant (`M7` at P3, or Cycle 330 with the selected pressure). `M9` switches off both outlets. The **External flood pressure** setting applies to Flood alone. |
| Enclosure extraction and work-area washdown | Extraction uses `M40` for off, `M41` for 30% and `M42` for 100%. The post sets the default level and timing. Each operation can override the level. Washdown has its own operation and program settings (`M52` on, `M53` off). |
| Air | External air uses `M34` and through-tool air uses `M33` when the air option is fitted. Both use `M9` for off. |
| Probing | `M22` and `M23` bracket probe operations. **Output spindle speed for probing** defaults to on and adds `S50` to the probe tool call. The post skips the spindle-start command for a probe. Turning the setting off omits `S50` and keeps the same `M22/M23` sequence. |
| Program end | Coolant and spindle off, spindle retracted, A/B at zero and clamped. **Park Y at program end** is on by default. It adds `L Y+555 R0 FMAX M91` in metric output before `M127` and `M30`. Verify clearance along the entire rapid move for the installed setup, or clear the checkbox to skip the Y move. |

Startup explicitly cancels shortest-path mode (`M127`) and TCP, zeros the XYZ datum shift with Cycle 7 and issues `PLANE RESET STAY`. The first tool load precedes any commanded A/B index. GROB specifies that `M48` retracts to the tunnel entrance and clears the tilted-plane data and datum shift.

After every tool load, the post recalculates the working plane from the incoming operation, even when both tools use identical A/B angles. For indexed work, it outputs `PLANE AXIAL` (`PLANE RESET STAY` at neutral), commands A/B and clamps the table before the first XYZ approach. The incoming operation also determines the rotation of the programmed XY coordinates.

To reload the same tool, insert **Manual NC → Force Tool Change** before the next operation. The post then restores the spindle and working plane and uses that operation's programmed approach. A native CAM tool-load record embedded inside a cutting operation stops posting because it has no programmed re-entry after the retract.

Requesting **Manual NC → Tool Break Control**, **Manual NC → Measure Tool**, or **Break control** on a tool stops posting with a BLUM-specific message. The installed BLUM cycles still need to be documented. Ordinary tool changes post normally.

Mist and pallet-change requests stop posting. On this machine `M25` means travel to the basic position. GROB cycle 320 assigns or exchanges a pallet and is excluded.

## Centering and deep drilling

For spot or center drilling the post uses Cycle 240. Depth mode (Q343=0) follows the programmed tip depth. An explicit Fusion diameter target uses diameter mode (Q343=1, Q344 negative) only when the conical tip geometry reproduces that diameter at the CAM depth. Verify that the tool table’s T-ANGLE matches the actual point angle before using diameter mode. Ordinary drilling and counterboring use Cycle 200.

Fusion’s **Deep drilling – full retract** operation uses Cycle 205. It uses the CAM peck depth, reduction, minimum peck and retract feed. Chip breaking uses Cycle 203. Gun drilling uses the separate Cycle 241 logic described below.

## Workpiece probing and inspection

**Probe WCS** sets a preset on the iTNC. **Probe Geometry** measures a feature and applies the selected tolerance checks. Both support faces, channels, walls, holes, bosses, and XY corners. A two-contact corner measures one position on each face. With four contacts the control can also determine the angle. To update cutter wear, probe a feature with one unambiguous size or direction. For XY feature cycles, align the operation axes with the indexed table frame. A WCS update uses the setup's WCS orientation.

For a **partial bore or boss**, select three equally spaced contacts, 5° to 120° apart in either direction. Select the hole-with-island variant when the probe must retract between contacts. For a **pitch circle**, three plain holes support both a center datum (Cycle 416) and a measurement (Cycle 430). Probe Geometry can also fit a circle to three or more equally spaced bosses or holes.

When **Print Results** is selected for a fitted pitch circle or a four-contact corner, the post generates `G550_PCD.A` or `G550_CORNER.A` beside the NC file. Copy the generated format file to `TNC:\AUTODESK\`. The control writes the resulting text report in the NC program directory. Probing stays in the main NC program so its result and error labels remain available.

**Inspect Surface** uses touch-probe Cycle 4 and the calibrated workpiece probe. It supports fixed and indexed inspection, including inspection followed by machining in the same NC program. For initial setup:

1. Post an Inspect Surface operation with **Commission surface inspection** enabled (the default). Fusion generates the NC file and `MSR_MASK.a` in the output directory.
2. Copy `MSR_MASK.a` to `TNC:\AUTODESK\MSR_MASK.a`. The commissioning program pauses before the first measurement. Verify the calibrated probe against a known feature, including opposite X/Y faces and an indexed orientation you use. Once verified, turn commissioning off for routine jobs. The program uses the installed mask and continues to write inspection results without the first-point pause.
3. Run the NC program and import its `*_RESULTS.MSR` file into Fusion. The iTNC writes this file in the program directory. The post checks the Cycle 4 contact status before recording a measured point. [Autodesk inspection guide](https://cam.autodesk.com/posts/posts/guides/Heidenhain_Inspection_Post_Guide.pdf)

**Part Alignment** uses the offline Fusion workflow. Post the alignment measurement operations, run them, import the results, then let Fusion calculate the correction and post the aligned machining operations. A request for live alignment before subsequent machining stops posting so that cutting cannot proceed with an unapplied correction. [Fusion Part Alignment workflow](https://help.autodesk.com/cloudhelp/ENU/Fusion-CAM/files/MFG-POST-PROCESS-FOR-ALIGNMENT.htm)

## Chip conveyor

In the operation's **Post Process** tab, set **Chip conveyor**. **On** runs continuously. **Off** stops the conveyor with `M50`. **Timed** repeats the **Chip conveyor on time (s)** and **Chip conveyor off time (s)**. Each field accepts 5–1000 whole seconds. The defaults are 25 seconds on and 75 seconds off. **Manual** is the default for existing jobs and leaves control to the operator or Manual NC.

GROB Cycle 329 starts the conveyor when defined. Timed mode uses `Q1508` for run time and `Q1509` for pause time. On uses `Q1509=0` to select continuous running even after a timed interval. Consecutive mandatory operations with identical settings share the running timer. A managed run stops at program end, before an operation under manual conveyor control, and at an optional-section boundary. See *GROB-Zyklen*, p. 5.

## Extraction and work-area washdown

Under **Enclosure extraction**, set **Extraction level** to **No extraction** (default), **30% extraction (M41)** or **100% extraction (M42)**. **No extraction** switches the extractor off with `M40`. **Extraction timing** determines when either active level runs and defaults to **With any liquid coolant**.

In the operation’s **Post Process → Enclosure extraction → Extraction level**, **Use post settings** inherits the program level. Any explicit level takes priority for that operation. For example, set the program to **No extraction**, choose **100% extraction (M42)** for a through-tool drilling operation and leave the following operation at **Use post settings**. With the default timing, extraction starts when the drill’s coolant starts and switches off when coolant stops or the next operation begins.

The post’s **Work-area washdown** setting supplies the default for every operation. In an operation, open **Post Process → Washdown → Work-area washdown**. **Use post setting** inherits that default. Any other choice applies only to that operation.

Select **No washdown** to keep flushing off, even during through-tool drilling. **No automatic control** hands control to the operator. **With high-pressure coolant** and **With any liquid coolant** follow the conditions below. **While the operation is running** also flushes during dry cutting or probing and pauses for programmed stops. The next operation uses its own selection.

A saved washdown setting of On selects **With any liquid coolant**.

| Mode | When the post switches the system on |
| --- | --- |
| No automatic control (washdown only) | The operator controls washdown. |
| With high-pressure coolant | High-pressure external flood, through-spindle coolant at any configured pressure (P3 or 4–38 bar), or both outlets together. |
| With any liquid coolant | Low-pressure flood and all high-pressure coolant modes. Air blast and dry cutting do not trigger this mode. |
| While the program is running | The system runs during wet and dry operations, including probing. The post switches it off for programmed stops and at program end. |

Extraction controls the enclosure extractor. In Fusion, keep selecting the operation's cutting coolant normally. A program-run setting applies to programmed execution. The control or PLC handles an operator feed hold or abort.

## Through-tool pressure

In the NC program’s **Coolant pressure** group, **Through-tool pressure source** defaults to **Use tool-table definition (P3)**. Select **Use post setting** to use **Through-tool pressure (bar)** directly below it. The value defaults to **38 bar**.

The operation has priority. **Tool table definition (P3)** always uses the active tool’s P3, and **Value** always uses the operation’s own pressure. Only an operation set to **Use post setting** inherits the program’s selection.

When the operation uses a numeric pressure, GROB Cycle 330 sets `Q1540` to the selected pressure in bar and starts through-tool coolant with `Q1541=1`. Before switching coolant off, the post restores P3 with `Q1540=0 Q1541=0`, then issues `M9`. This reset matters because the GROB retains a pressure override across `M9`.

Gun drilling with coolant requires a fixed drilling orientation for each hole (3-axis or indexed 3+2). Fusion omits the pilot-depth event when it expands simultaneous toolpaths, so the post reports an error for that combination. With a numeric through-tool pressure, the post expands the indexed cycle into individual moves, starts Cycle 330 at pilot depth and switches coolant off before withdrawal. With tool-table P3, standard through-tool Cycle 241 uses `Q429=7` and `Q430=9`.

GROB lists a 5–40 bar high-pressure supply in the machine specification. The Cycle 330 programming range for this installation remains 4–38 bar in whole-bar increments. Commissioning uses 5 and 8 bar, within both ranges. GROB identifies `M57` as through-spindle coolant without pressure monitoring. Automatic coolant uses monitored `M7` or Cycle 330. Washdown is controlled separately with `M52/M53`.

## First prove-out

[G550 PP Commisioning](./commissioning/README.md) exercises the G550 in numbered stages, with a mandatory stop before each test. Set up WCS 1 (preset table row 1) in clear air before running. The guide describes the required clearances, tool assignments and optional stages.

Autodesk post-engine checks cover the emitted NC. Confirm the installed PLC’s tunnel retract, tool-change path, load-class dialog and any enabled machine-coordinate park during physical commissioning.

Follow GROB's commissioning procedure for the installed machine. Establish the `M48` motion path with the work area clear before introducing a tall fixture or long tool. Confirm clearance for the production setup, the rotary limits and the installed PLANE/TCP options, then single-block an indexed air cut at **A−90° with B away from zero**. Verify the displayed angles, cutting location and return to neutral before trying a simultaneous path. For chip-heavy jobs, account for GROB's separate tunnel chip-clearing stroke before tool change (§3.1.3 of the tool management manual).

Machine references used here are GROB *Bedienfelder* §§2.8.2, 2.10.1, 2.11 and 2.13, *M-Funktionen – G350/G550* revision 14_001, *GROB-Zyklen* cycles 320, 329, 330, 331 and 332, *Werkzeugverwaltung* §§3.1.3 and 3.4.4–3.4.5 and the Fusion G550 machine definition above.

GROB *Postprozessorinformation*, G550 G1, pp. 5–15 and 27–34, supplies the spindle and axis ratings, tunnel-macro behavior, load classes, tolerance fields and NC examples.

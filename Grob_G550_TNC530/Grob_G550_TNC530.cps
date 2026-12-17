/**
  Copyright (C) 2012-2026 by Autodesk, Inc.
  All rights reserved.

  GROB G550 A/B table, HEIDENHAIN iTNC 530, without pallet changer.
  Based on Autodesk Heidenhain revision 44245.

  $Revision: 44245 3fae6d437cf988aac6f2f499c255e3aa1243b865 $
  $Date: 2026-10-02 10:41:46 $

  FORKID {36E63822-3A79-42b9-96EA-6B661FE8D0C8}
*/

description = "Grob_G550_TNC530";
var grobPostVersion = "2026.12.17.5"; // Bump for each release of this custom post.
vendor = "GROB";
vendorUrl = "https://www.grobgroup.com";
legal = "Copyright (C) 2012-2026 by Autodesk, Inc.";
certificationLevel = 2;
minimumRevision = 45917;

longDescription = "GROB G550 horizontal machining center with A/B tilting table and iTNC 530. Uses PLANE AXIAL for indexing, TCP for simultaneous milling and M47 for tunnel-entrance retracts. No pallet changer.";

extension = "h";
if (getCodePage() == 932) { // shift-jis is not supported
  setCodePage("ascii");
} else {
  setCodePage("ansi"); // setCodePage("utf-8");
}

capabilities = CAPABILITY_MILLING | CAPABILITY_MACHINE_SIMULATION | CAPABILITY_INSPECTION;
tolerance = spatial(0.002, MM);
if (typeof setSupportedFeatures == "function" && revision >= 50385) {
  // r50385 adds the callback for accepting or declining an individual link.
  setSupportedFeatures({FEATURE_MACHINE_ROTARY_ANGLES:50328, FEATURE_CONNECTIONS_SAFE_MODE:50385, FEATURE_CONNECTIONS_FULL_MODE:50385});
} else if (typeof supportedFeatures != "undefined" && revision >= 50328) {
  supportedFeatures |= FEATURE_MACHINE_ROTARY_ANGLES;
}

minimumChordLength = spatial(0.25, MM);
minimumCircularRadius = spatial(0.01, MM);
maximumCircularRadius = spatial(1000, MM);
minimumCircularSweep = toRad(0.01);
maximumCircularSweep = toRad(5400); // 15 revolutions
allowHelicalMoves = true;
allowedCircularPlanes = undefined; // allow any circular motion
probeMultipleFeatures = true;
highFeedrate = (unit == MM) ? 9999 : 999;

// user-defined properties
// Keep the old washdown true/false settings valid as enum IDs.
var coolantAuxiliaryModes = [
  {title:"No automatic control", id:"false"},
  {title:"With high-pressure coolant", id:"highPressure"},
  {title:"With any liquid coolant", id:"true"}
];
var automaticAuxiliaryModes = coolantAuxiliaryModes.concat([{title:"While the program is running", id:"running"}]);
var extractionLevels = [
  {title:"No extraction", id:"off"},
  {title:"30% extraction (M41)", id:"30"},
  {title:"100% extraction (M42)", id:"100"}
];
var grobTuningModes = [
  {title:"Standard", id:"0"},
  {title:"Accurate (Genau)", id:"1"},
  {title:"Smooth (Sauber)", id:"2"},
  {title:"Roughing (Schruppen)", id:"3"}
];
var grobTuningHelp = "Linear presets from tightest to loosest are Standard (0 mm), Accurate (0.005 mm), Smooth (0.020 mm) and Roughing (0.100 mm).";
groupDefinitions = {
  indexing: {title:"Indexing", collapsed:false, order:1},
  conveyor: {title:"Chip conveyor", collapsed:false, order:2},
  coolantSelection: {title:"Coolant pressure", collapsed:false, order:3},
  tuning: {title:"Machining accuracy", collapsed:false, order:4},
  washdown: {title:"Washdown", collapsed:false, order:5},
  extraction: {title:"Enclosure extraction", collapsed:false, order:6},
  blum: {title:"BLUM tool laser", collapsed:true, order:7}
};
properties = {
  indexedAttitude: {
    title      : "Indexed attitude",
    description: "Automatic lets the post choose a reachable table position. For fixed-axis machining, Conventional selects A at or above -90 degrees and Overhead selects A at or below -90 degrees. Use Automatic for simultaneous or polar machining.",
    group      : "indexing",
    order      : 1,
    type       : "enum",
    values     : [
      {title:"Automatic", id:"automatic"},
      {title:"Conventional", id:"conventional"},
      {title:"Overhead", id:"overhead"}
    ],
    value: "automatic",
    scope: "operation"
  },
  angularAlignment: {
    title: "Angular alignment", group: "probing", order: 1, type: "enum", scope: "operation", value: "fusion",
    description: "Use Fusion operation preserves the programmed probing strategy. Measure angle only returns the signed error in Q150. Apply basic rotation updates the XY alignment. Align B axis physically aligns the table and updates the setup preset. For a face or side wall at A0, select two points in Inspect Surface.",
    values: [{title:"Use Fusion operation", id:"fusion"}, {title:"Measure angle only", id:"measure"},
      {title:"Apply basic rotation", id:"basic"}, {title:"Align B axis", id:"b"}]
  },
  indexedProbe403: {
    title: "Indexed Cycle 403 with automatic axis selection", group: "probing", type: "boolean", scope: "post", value: false,
    description: "Enable after confirming the installed iTNC supports Cycle 403 in a tilted plane with Q312=0 and aligns B on the selected G550 kinematics. Used only for an explicit Align B axis operation at A-90."
  },
  sideBAlignmentLimit: {
    title: "Commissioned side-wall B correction limit (deg)", group: "probing", type: "number", scope: "post",
    range: [0, 89.999], value: 0,
    description: "Zero disables physical correction after two side-wall contacts. After verifying B direction, FN 25 and preset persistence on the installed control, enter the maximum correction cleared for this fixture. The post repeats the measurement before setting B zero and checks the preset after reloading it."
  },
  blumMeasurement: {
    title: "Measure tool before operation", group: "blum", order: 1, type: "enum",
    description: "Measure the loaded tool before this operation. Cycle 583 measures on center. Cycle 584 uses the cutting-edge offsets in TOOL.T. Measurement writes the selected dimensions and clears their wear corrections.",
    values: [{title:"Off", id:"off"}, {title:"Centered length (583)", id:"center"},
      {title:"Off-center length and radius (584)", id:"both"}, {title:"Off-center length (584)", id:"length"},
      {title:"Radius (584)", id:"radius"}, {title:"Length, radius and edge check (584)", id:"edges"}], value: "off", scope: "operation"
  },
  blumBreakDirection: {
    title: "Break control method", group: "blum", order: 2, type: "enum",
    description: "Used when Break control or Manual NC Tool Break Control requests a check. Automatic uses 586 for centered drills and 585 for flat or face mills with straight edges. Cycle 585 checks each edge at TOOL.T LOFFS using CUT and RBREAK. Pull and Push select the direction for 586.",
    values: [{title:"Automatic by tool geometry", id:"auto"}, {title:"Pull out of beam", id:"pull"},
      {title:"Push into beam", id:"push"}, {title:"Straight cutting edges at LOFFS (585)", id:"edges"}], value: "auto", scope: "operation"
  },
  blumRadialOffset: {
    title: "Break control radial offset (mm)", group: "blum", order: 3, type: "number", value: 0,
    description: "Q357 distance from the tool axis to the checking point. Must be less than the tool radius.", scope: "operation"
  },
  blumLengthCorrection: {
    title: "Break control length correction (mm)", group: "blum", order: 4, type: "number", value: 0,
    description: "Q359 measured core length minus tip length. Enter a negative value for a recessed core.", scope: "operation"
  },
  chipConveyor: {
    title      : "Chip conveyor",
    description: "Timed runs the conveyor for the on time below, pauses for the off time, then repeats. The default cycle is 25 seconds on and 75 seconds off. On runs continuously, Off stops the conveyor, and Manual leaves it under operator or Manual NC control. Only Timed uses the two fields below.",
    group      : "conveyor",
    order      : 2,
    type       : "enum",
    values     : [
      {title:"Manual (no automatic control)", id:"manual"},
      {title:"On (continuous)", id:"on"},
      {title:"Off", id:"off"},
      {title:"Timed", id:"timed"}
    ],
    value: "manual",
    scope: "operation"
  },
  chipConveyorOnTime: {
    title      : "Chip conveyor on time (s)",
    description: "Run time per interval, in whole seconds (5 to 1000).",
    group      : "conveyor",
    order      : 3,
    type       : "integer",
    range      : [5, 1000],
    value      : 25,
    scope      : "operation"
  },
  chipConveyorOffTime: {
    title      : "Chip conveyor off time (s)",
    description: "Pause between runs, in whole seconds (5 to 1000).",
    group      : "conveyor",
    order      : 4,
    type       : "integer",
    range      : [5, 1000],
    value      : 75,
    scope      : "operation"
  },
  operationFloodPressure: {
    title      : "External flood pressure",
    description: "For Flood, Use post setting inherits the NC program's external pressure. Low selects M8 and High selects M17. Flood and Through Tool always uses high external pressure.",
    group      : "coolantSelection",
    order      : 5,
    type       : "enum",
    values     : [
      {title:"Use post setting", id:"default"},
      {title:"Low", id:"low"},
      {title:"High", id:"high"}
    ],
    value: "default",
    scope: "operation"
  },
  operationThroughToolPressure: {
    title      : "Through-tool pressure",
    description: "Choose the pressure source when this operation uses through-tool coolant. Tool table definition (P3) reads the active tool's pressure on the G550. Use post setting inherits the NC program's choice of P3 or a fixed pressure. Only Value uses the bar field below, overriding the program for this operation.",
    group      : "coolantSelection",
    order      : 6,
    type       : "enum",
    values     : [
      {title:"Tool table definition (P3)", id:"toolTable"},
      {title:"Use post setting", id:"default"},
      {title:"Value", id:"value"}
    ],
    value: "toolTable",
    scope: "operation"
  },
  operationThroughToolBar: {
    title      : "Operation through-tool pressure (bar)",
    description: "For Value, enter a whole number from 4 to 38 bar.",
    group      : "coolantSelection",
    order      : 7,
    type       : "integer",
    range      : [4, 38],
    value      : 4,
    scope      : "operation"
  },
  operationTuningMode: {
    title      : "GROB tuning mode",
    description: "Use post setting inherits the NC program's Cycle 332 mode. Choose a named mode to use it for this operation. With both fields at 0, the machine uses the default linear and rotary tolerances for the selected or inherited mode. A positive value overrides only that tolerance. " + grobTuningHelp,
    group      : "tuning",
    order      : 8,
    type       : "enum",
    values     : [{title:"Use post setting", id:"default"}].concat(grobTuningModes),
    value      : "default",
    scope      : "operation"
  },
  linearTuningTolerance: {
    title: "Linear tolerance (mm, 0 = preset)", description: "Zero keeps the mode preset. To override Q396, enter up to 1.000 mm at 0.001 mm resolution.",
    group: "tuning", order: 9, type: "number", range: [0, 1], value: 0, scope: "operation"
  },
  rotaryTuningTolerance: {
    title: "Rotary tolerance (deg, 0 = preset)", description: "Zero keeps the mode preset. To override the A/B angle tolerance during TCPM (Q397), enter up to 1.000 degree at 0.001 degree resolution.",
    group: "tuning", order: 10, type: "number", range: [0, 1], value: 0, scope: "operation"
  },
  tableLoadClass: {
    title: "Table load class", description: "Cycle 331 for the combined workpiece and fixture mass. Applies to the entire NC program.",
    group: "preferences", type: "enum", values: [
      {title: "Use machine setting", id: "0"}, {title: "Up to 270 kg", id: "1"},
      {title: "Over 270 to 540 kg", id: "2"}, {title: "Over 540 to 800 kg", id: "3"}
    ], value: "0", scope: "post"
  },
  parkYAtEnd: {
    title: "Park Y at program end", description: "After spindle retract and A/B clamping at zero, move Y at rapid to machine coordinate +555 mm (M91). Clear to skip the Y move.",
    group: "preferences", type: "boolean", value: true, scope: "post"
  },
  fullExtraction: {
    // Keep the old checkbox readable for NC programs saved before Extraction level.
    title: "Use 100% extraction (M42)",
    description: "Saved extraction level from the previous post.",
    group: "preferences", type: "boolean", value: false, scope: "post", visible: false
  },
  writeVersion: {
    title      : "Write version",
    description: "Show the GROB post release and the CPS header revision at the start of the NC program.",
    group      : "formats",
    type       : "boolean",
    value      : true,
    scope      : "post"
  },
  useFunctionTCPM: {
    title      : "Use function TCPM",
    description: "Specifies whether to use Function TCPM instead of M128/M129.",
    group      : "multiAxis",
    type       : "boolean",
    value      : true,
    scope      : "post"
  },
  preloadTool: {
    title      : "Preload tool",
    description: "Preloads the next tool at a tool change (if any).",
    group      : "preferences",
    type       : "boolean",
    value      : true,
    scope      : "post"
  },
  optionalStop: {
    title      : "Optional stop",
    description: "M47 presents the tool at the tunnel entrance before every tool change. After the first load, enable this setting to insert M1 between M47 and TOOL CALL. With Optional Stop enabled on the TNC, M1 waits for Cycle Start.",
    group      : "preferences",
    type       : "boolean",
    value      : true,
    scope      : "post"
  },
  externalFloodPressure: {
    title      : "External flood pressure",
    description: "Select the external coolant pressure for operations using Flood.",
    group      : "preferences",
    type       : "enum",
    values     : [
      {title:"Low (M8)", id:"low"},
      {title:"High (M17)", id:"high"}
    ],
    value: "low",
    scope: "post"
  },
  useThroughToolPressure: {
    title      : "Through-tool pressure source",
    description: "Use tool-table definition (P3) reads each active tool's pressure on the G550. Use post setting takes the fixed pressure from the field below. This choice applies to operations that also select Use post setting.",
    group      : "coolantSelection",
    order      : 1,
    type       : "enum",
    // These IDs preserve the values saved for the former checkbox.
    values     : [
      {title:"Use tool-table definition (P3)", id:"false"},
      {title:"Use post setting", id:"true"}
    ],
    value      : "false",
    scope      : "post"
  },
  throughToolPressure: {
    title      : "Through-tool pressure (bar)",
    description: "Fixed program pressure, in whole bar (4 to 38).",
    group      : "coolantSelection",
    order      : 2,
    type       : "integer",
    range      : [4, 38],
    value      : 38,
    scope      : "post"
  },
  extractionMode: {
    title: "Extraction level",
    description: "Set the enclosure extraction level for operations that use the post setting. No extraction switches the extractor off (M40). The 30% and 100% levels follow Extraction timing below. Each operation can choose its own level.",
    group: "extraction", order: 1, type: "enum", values: extractionLevels, value: "off", scope: "post"
  },
  extractionTiming: {
    title: "Extraction timing",
    description: "High-pressure coolant includes high external flood and all through-tool coolant. Any liquid coolant also includes low flood. While the program is running includes dry cutting and probing. Programmed stops pause extraction.",
    group: "extraction", order: 2, type: "enum", values: automaticAuxiliaryModes.slice(1), value: "true", scope: "post"
  },
  operationExtraction: {
    title: "Extraction level",
    description: "Use post settings inherits the program level. No extraction switches the extractor off for this operation. Select 30% or 100% to override the program level, even when the program selects No extraction. The program's Extraction timing applies to both levels.",
    group: "extraction", order: 12, type: "enum",
    values: [{title:"Use post settings", id:"default"}].concat(extractionLevels), value: "default", scope: "operation"
  },
  useWorkAreaFlushing: {
    title      : "Work-area washdown",
    description: "Default washdown mode for every operation set to Use post setting. M52 starts flushing and M53 stops it. High pressure includes through-tool coolant and high-pressure external flood.",
    group      : "preferences",
    type       : "enum",
    values     : automaticAuxiliaryModes,
    value      : "false",
    scope      : "post"
  },
  operationWashdown: {
    title      : "Work-area washdown",
    description: "Use post setting inherits the NC program's washdown mode. No washdown keeps flushing off. No automatic control leaves it to the operator. High pressure follows through-tool coolant or high external flood. Any liquid coolant also includes low flood. While the operation is running also flushes during dry cutting and probing.",
    group      : "washdown",
    order      : 11,
    type       : "enum",
    values     : [
      {title:"Use post setting", id:"default"},
      {title:"No washdown", id:"off"}
    ].concat(coolantAuxiliaryModes, [
      {title:"While the operation is running", id:"running"}
    ]),
    value      : "default",
    scope      : "operation"
  },
  structureComments: {
    title      : "Structure comments",
    description: "Shows structure comments.",
    group      : "formats",
    type       : "boolean",
    value      : true,
    scope      : "post"
  },
  showNotes: {
    title      : "Show notes",
    description: "Writes operation notes as comments in the outputted code.",
    group      : "formats",
    type       : "boolean",
    value      : true,
    scope      : "post"
  },
  tuningMode: {
    title      : "GROB tuning mode",
    description: "Select the default Cycle 332 mode for this program. " + grobTuningHelp,
    group      : "preferences",
    type       : "enum",
    values     : grobTuningModes,
    value      : "0",
    scope      : "post"
  },
  toolAsName: {
    title      : "Tool as name",
    description: "If enabled, the tool will be called with the tool description rather than the tool number.",
    group      : "preferences",
    type       : "boolean",
    value      : false,
    scope      : "post"
  },
  outputSpindleSpeedForProbing: {
    title      : "Output spindle speed for probing",
    description: "Specifies whether the spindle speed value is needed at the machine tool for probing operations",
    group      : "probing",
    type       : "boolean",
    value      : true,
    scope      : "post"
  },
  showSequenceNumbers: {
    title      : "Use sequence numbers",
    description: "'Yes' outputs sequence numbers on each block, 'No' disables the output of sequence numbers.",
    group      : "formats",
    type       : "enum",
    values     : [
      {title:"Yes", id:"true"},
      {title:"No", id:"false"}
    ],
    value  : "true",
    order  : 1,
    scope  : "post",
    visible: false
  },
  sequenceNumberStart: {
    title      : "Start sequence number",
    description: "The number at which to start the sequence numbers.",
    group      : "formats",
    type       : "integer",
    value      : 0,
    order      : 2,
    scope      : "post",
    visible    : false
  },
  sequenceNumberIncrement: {
    title      : "Sequence number increment",
    description: "The amount by which the sequence number is incremented by in each block.",
    group      : "formats",
    type       : "integer",
    value      : 1,
    order      : 3,
    scope      : "post",
    visible    : false
  }
};

// wcs definiton
wcsDefinitions = {
  useZeroOffset: true
};

var xyzFormat = createFormat({decimals:(unit == MM ? 3 : 4), forceSign:true});
var toolDimensionFormat = createFormat({decimals:(unit == MM ? 3 : 4)});
var abcFormat = createFormat({decimals:3, forceSign:true, scale:DEG});
var feedFormat = createFormat({decimals:(unit == MM ? 0 : 2), scale:(unit == MM ? 1 : 10)});
var txyzFormat = createFormat({decimals:(unit == MM ? 7 : 8), forceSign:true});
var rpmFormat = createFormat({decimals:0});
var toolFormat = createFormat({decimals:0});
var secFormat = createFormat({decimals:3});
var paFormat = createFormat({decimals:3, forceSign:true, scale:DEG});
var angleFormat = createFormat({decimals:0, scale:DEG});
var pitchFormat = createFormat({decimals:(unit == MM ? 3 : 4), forceSign:true});
var ratioFormat = createFormat({decimals:3});
var mFormat = createFormat({prefix:"M", decimals:0});
var taperFormat = createFormat({decimals:0, scale:DEG});

var xOutput = createOutputVariable({onchange:function() {state.retractedX = false;}, prefix:"X"}, xyzFormat);
var yOutput = createOutputVariable({onchange:function() {state.retractedY = false;}, prefix:"Y"}, xyzFormat);
var zOutput = createOutputVariable({onchange:function() {state.retractedZ = false;}, prefix:"Z"}, xyzFormat);
var toolVectorOutputI = createOutputVariable({prefix:"TX", control:CONTROL_FORCE}, txyzFormat);
var toolVectorOutputJ = createOutputVariable({prefix:"TY", control:CONTROL_FORCE}, txyzFormat);
var toolVectorOutputK = createOutputVariable({prefix:"TZ", control:CONTROL_FORCE}, txyzFormat);
var aOutput = createOutputVariable({prefix:"A"}, abcFormat);
var bOutput = createOutputVariable({prefix:"B"}, abcFormat);
var cOutput = createOutputVariable({prefix:"C"}, abcFormat);
var sOutput = createOutputVariable({prefix:"S", control:CONTROL_FORCE}, rpmFormat);
var feedOutput = createOutputVariable({prefix:"F"}, feedFormat);
var externalFloodCoolant = {id:COOLANT_FLOOD, off:9};
var throughToolCoolant = {id:COOLANT_THROUGH_TOOL, on:7, off:9};
var floodThroughToolCoolant = {id:COOLANT_FLOOD_THROUGH_TOOL};
var settings = {
  coolant: {
    // GROB M-functions 14_001, pp. 1-2. M25 moves the machine to its basic position.
    coolants: [
      externalFloodCoolant,
      throughToolCoolant,
      floodThroughToolCoolant,
      {id:COOLANT_AIR, on:34, off:9},
      {id:COOLANT_AIR_THROUGH_TOOL, on:33, off:9},
      {id:COOLANT_OFF, off:9}
    ],
    singleLineCoolant: false, // specifies to output multiple coolant codes in one line rather than in separate lines
  },
  parametricFeeds: {
    firstFeedParameter    : 50, // specifies the initial parameter number to be used for parametric feedrate output
    feedAssignmentVariable: "FN 0: Q", // specifies the syntax to define a parameter
    feedOutputVariable    : "FQ" // specifies the syntax to output the feedrate as parameter
  },
  machineAngles: { // refer to https://cam.autodesk.com/posts/reference/classMachineConfiguration.html#a14bcc7550639c482492b4ad05b1580c8
    controllingAxis: ABC,
    type           : PREFER_PREFERENCE,
    options        : ENABLE_ALL
  },
  workPlaneMethod: {
    useTiltedWorkplane    : true, // specifies that tilted workplanes should be used (ie. G68.2, G254, PLANE SPATIAL, CYCLE800), can be overwritten by property
    eulerConvention       : undefined, // PLANE AXIAL uses physical A/B angles
    cancelTiltFirst       : false, // cancel tilted workplane prior to WCS (G54-G59) blocks
    forceMultiAxisIndexing: false, // force multi-axis indexing for 3D programs
    prepositionWithTWP    : true, // Use tilted workplane commands for multi axis toolpath prepositioning
    optimizeType          : OPTIMIZE_AXIS // can be set to OPTIMIZE_NONE, OPTIMIZE_BOTH, OPTIMIZE_TABLES, OPTIMIZE_HEADS, OPTIMIZE_AXIS. 'undefined' uses legacy rotations
  },
  subprograms: {
    initialSubprogramNumber: 100, // specifies the initial number to be used for subprograms. 'undefined' uses the main program number
    minimumCyclePoints     : 5, // minimum number of points in cycle operation to consider for subprogram
    files                  : {extension:extension, prefix:undefined}, // specifies the subprogram file extension and the prefix to use for the generated file
    format                 : xyzFormat, // the format to use for the subprogam number format
    startBlock             : {files:"BEGIN PGM " + "%currentSubprogram" + ((unit == MM) ? " MM" : " INCH"), embedded:"LBL " + "%currentSubprogram"}, // specifies the start syntax of a subprogram followed by the subprogram number
    endBlock               : {files:"END PGM " + "%currentSubprogram" + ((unit == MM) ? " MM" : " INCH"), embedded:"LBL 0"}, // specifies the command to for the end of a subprogram
    callBlock              : {files:"CALL PGM " + "%currentSubprogram" + ".H", embedded:"CALL LBL " + "%currentSubprogram"} // specifies the command for calling a subprogram followed by the subprogram number
  },
  comments: {
    permittedCommentChars: undefined, // letters are not case sensitive, use option 'outputFormat' below. Set to 'undefined' to allow any character
    prefix               : "; ", // leave a space between the comment marker and the text
    suffix               : "", // specifies the suffix for the comment
    outputFormat         : "ignoreCase", // can be set to "upperCase", "lowerCase" and "ignoreCase". Set to "ignoreCase" to write comments without upper/lower case formatting
    maximumLineLength    : 80, // the maximum number of characters allowed in a line, set to 0 to disable comment output
    showSequenceNumbers  : true // specifies if comments should be output with sequence numbers
  },
  probing: {
    allowIndexingWCSProbing: false // specifies that probe WCS with tool orientation is supported
  },
  sequenceNumberPrefix        : "", // specifies the prefix to output for the sequence number
  maximumSequenceNumber       : undefined, // the maximum sequence number (Nxxx), use 'undefined' for unlimited
  supportsToolVectorOutput    : false, // output machine A/B angles for simultaneous paths
  outputToolLengthCompensation: false,
  polarCycleExpandMode        : 0, // 0=EXPAND_NONE: Does not expand any cycles. 1=EXPAND_TCP: Expands drilling cycles, when TCP is on. 2=EXPAND_NON_TCP: Expands drilling cycles, when TCP is off. 3=EXPAND_ALL: Expands all drilling cycles
  // fixed settings below, do not modify
  supportsInverseTimeFeed     : false // this postprocessor does not support inverse time feedrates
};

// fixed settings
var useCycl247 = true; // use CYCL 247 for work offset
var useCycl7 = false; // use CYCL 7 for work offset
var grobSpindleLimit = 12000;

// collected state
var radiusCompensationTable = new Table(
  ["R0", "RL", "RR"],
  {initial:RADIUS_COMPENSATION_OFF},
  "Invalid radius compensation"
);

/** Adds a structure comment. */
function writeStructureComment(text) {
  if (getProperty("structureComments")) {
    if (isTextSupported(text)) {
      writeBlock("* -", formatComment(text).replace(settings.comments.prefix, ""));
    }
  } else {
    writeComment(text);
  }
}

// A numbered comment-only block gives the TNC a spacer without adding an instruction.
function writeCommentGap() {
  writeBlock(";");
}

function writeSeparator() {
  writeComment("-------------------------------------");
}

/** Writes the specified text through the data interface. */
function printData(text) {
  if (isTextSupported(text)) {
    writeBlock("FN 15: PRINT", text);
  }
}

function writeWorkpiece() {
  var workpiece = getWorkpiece();
  var delta = Vector.diff(workpiece.upper, workpiece.lower);
  if (delta.isNonZero()) {
    writeBlock("BLK FORM 0.1 Z X" + xyzFormat.format(workpiece.lower.x), "Y" + xyzFormat.format(workpiece.lower.y), "Z" + xyzFormat.format(workpiece.lower.z));
    writeBlock("BLK FORM 0.2 X" + xyzFormat.format(workpiece.upper.x), "Y" + xyzFormat.format(workpiece.upper.y), "Z" + xyzFormat.format(workpiece.upper.z));
  }
}

function writeCreationHeader() {
  function twoDigits(value) {
    return (value < 10 ? "0" : "") + value;
  }
  writeSeparator();
  var created = new Date();
  var date = [created.getFullYear(), twoDigits(created.getMonth() + 1), twoDigits(created.getDate())].join("-");
  var time = [twoDigits(created.getHours()), twoDigits(created.getMinutes()), twoDigits(created.getSeconds())].join(":");
  writeComment("Program created: " + date + "  " + time);
  writeSeparator();
  writeComment("Post processor:      " + description);
  if (getProperty("writeVersion")) {
    writeComment("Version:             " + grobPostVersion);
    if (typeof getHeaderVersion == "function" && getHeaderVersion()) {
      writeComment("CPS revision:        " + getHeaderVersion());
    }
  }
}

function writeSetupSummary() {
  var offsets = [];
  for (var i = 0; i < getNumberOfSections(); ++i) {
    var offset = getSection(i).workOffset;
    if (offsets.indexOf(offset) == -1) {
      offsets.push(offset);
    }
  }
  writeSeparator();
  writeComment("Setup");
  var label = "  Work offsets:      ";
  var line = label;
  for (var j = 0; j < offsets.length; ++j) {
    var value = offsets[j] == 0 ? "active preset" : String(offsets[j]);
    if (line.length + value.length + 2 > settings.comments.maximumLineLength - settings.comments.prefix.length) {
      writeComment(line);
      line = label;
    }
    line += (line == label ? "" : ", ") + value;
  }
  if (offsets.length) {
    writeComment(line);
  }
}

function onOpen() {
  initializeCoolantPressures();
  initializeWashdownModes();
  initializeExtraction();
  // define and enable machine configuration
  receivedMachineConfiguration = machineConfiguration.isReceived();
  if (typeof defineMachine == "function") {
    defineMachine(); // hardcoded machine configuration
  }
  activateMachine(); // enable the machine optimizations and settings

  currentWorkOffset = 0; // default to work offset 0
  writeBlock("BEGIN PGM" + (programName ? (SP + programName) : "") + ((unit == MM) ? " MM" : " INCH"));
  writeComment(programComment);
  writeWorkpiece();

  writeCreationHeader();
  writeHeaderToolList();
  writeHeaderMachineDetails();
  writeSetupSummary();
  writeSeparator();
  writeCommentGap();

  inspectionStartProgram();
  writeBlock(mFormat.format(127)); // establish the rotary mode before the first tool call
  onCommand(COMMAND_STOP_SPINDLE);
  writeBlock(mFormat.format(9)); // establish dry state even when the first tool is a probe
  setMachiningAuxiliaries(COOLANT_OFF, true);
  writeBlock("TOOL CALL Z", formatComment("SET SPINDLE AXIS"));
  if (tcp.isSupportedByMachine) {
    setTCP(false, true);
  }
  setDatumShift(new Vector(0, 0, 0));
  cancelWorkPlane(true);
  validateCommonParameters();
  var loadClass = getProperty("tableLoadClass");
  if (loadClass != "0") {
    validate(/^[1-3]$/.test(loadClass), localize("Invalid G550 table load class."));
    writeBlock("CYCL DEF 331 Gewichtsbeladung" + EOL_ + formatQword("Q1591", loadClass, "TABLE LOAD CLASS"));
  }
  var firstSection = getNumberOfSections() > 0 ? getSection(0) : undefined;
  if (firstSection && !firstSection.isOptional()) {
    writeSectionTuning(firstSection);
  } else {
    writeTuningMode(getProperty("tuningMode")); // establish a start state even if the first operation is skipped
  }
}

function writeSectionTuning(section) {
  var mode = section.getProperty("operationTuningMode", "default");
  writeTuningMode(mode == "default" ? getProperty("tuningMode") : mode,
    section.getProperty("linearTuningTolerance", 0), section.getProperty("rotaryTuningTolerance", 0));
}

var activeTuningBlock;
function writeTuningMode(mode, linearTolerance, rotaryTolerance) {
  validate(/^[0-3]$/.test(mode), subst(localize("Invalid GROB Cycle 332 tuning mode '%1'."), mode));
  var words = ["CYCL DEF 332 Tuning", formatQword("Q395", mode, "TUNING MODE")];
  var tolerances = [linearTolerance, rotaryTolerance];
  for (var i = 0; i < tolerances.length; ++i) {
    var value = tolerances[i];
    if (typeof value == "string" && value.trim() != "") {
      value = Number(value);
    }
    // Existing Fusion operations can store -1 for an unset tolerance.
    if (value === undefined || value === 0 || value === -1) {
      continue;
    }
    var parameter = i == 0 ? "Q396" : "Q397";
    validate(typeof value == "number" && isFinite(value) && value > 0 && value <= 1 && ratioFormat.getResultingValue(value) > 0,
      subst(localize("Invalid Cycle 332 %1 tolerance '%2'. Use 0 for the mode preset, or a positive override up to 1.000 at 0.001 resolution."), parameter, tolerances[i]));
    words.push(formatQword(parameter, ratioFormat.format(value), i == 0 ? "TOLERANCE MM" : "ROTARY TOLERANCE DEG"));
  }
  var block = words.join(EOL_);
  if (block != activeTuningBlock) {
    writeBlock(block);
    // An optional change can leave either the old or the new tuning active.
    activeTuningBlock = optionalSection ? undefined : block;
  }
}

// Fusion counts connection sections in section IDs and previous/next queries.
function adjacentOperation(step) {
  var section = getSection(currentSection.getId() + step);
  return section.isConnectionSection && section.isConnectionSection() ? getSection(section.getId() + step) : section;
}

function sameTablePosition(first, second) {
  // A has hard stops. Only B can wrap through 360 degrees.
  return !abcFormat.areDifferent(first.x, second.x) &&
    !abcFormat.areDifferent(Math.atan2(Math.sin(first.y - second.y), Math.cos(first.y - second.y)), 0);
}

function onConnectionValidate(before, after) {
  var from = getSection(before);
  var to = getSection(after);
  var link = currentSection;
  var startTool = from.getTool();
  var endTool = to.getTool();
  if (startTool.number != endTool.number || (getProperty("toolAsName") && startTool.description != endTool.description) ||
      to.getForceToolChange() || from.workOffset != to.workOffset || link.workOffset != from.workOffset ||
      Vector.diff(from.getGlobalWorkOrigin(), to.getGlobalWorkOrigin()).length > 1e-6 ||
      from.getPolarMode() != POLAR_MODE_OFF || to.getPolarMode() != POLAR_MODE_OFF ||
      from.isOptional() || to.isOptional() || startTool.type == TOOL_PROBE || restoreAuxiliariesAfterBlum ||
      to.getProperty("blumMeasurement", "off") != "off" || getProperty("useSubroutines") != "none" ||
      from.getProperty("indexedAttitude", "automatic") != "automatic" || to.getProperty("indexedAttitude", "automatic") != "automatic") {
    return CONNECTION_IMPOSSIBLE; // the regular GROB section entry handles this boundary
  }
  var table = getCurrentABC();
  if (link.isMultiAxis()) {
    if (!link.isOptimizedForMachine() || !sameTablePosition(table, link.getInitialToolAxisABC())) {
      return CONNECTION_IMPOSSIBLE;
    }
    table = link.getFinalToolAxisABC();
  } else if (from.isMultiAxis() || to.isMultiAxis() || !isSameDirection(machineConfiguration.getDirection(table), link.workPlane.forward)) {
    return CONNECTION_IMPOSSIBLE;
  }
  var aligned = to.isMultiAxis() ? sameTablePosition(table, to.getInitialToolAxisABC()) :
    isSameDirection(machineConfiguration.getDirection(table), to.workPlane.forward);
  return aligned ? CONNECTION_NO_REWIND : CONNECTION_IMPOSSIBLE;
}

var connectedSectionId = -1;
var connectionEndABC;

function onConnectionStart() {
  writeComment("Fusion connection");
  if (currentSection.isMultiAxis()) {
    cancelTransformation();
    cancelWorkPlane();
    forceWorkPlane();
    onCommand(COMMAND_UNLOCK_MULTI_AXIS);
    tcp.isSupportedByOperation = isTCPSupportedByOperation(currentSection);
    setTCP(tcp.isSupportedByOperation);
  } else {
    setRotation(machineConfiguration.getRemainingOrientation(getCurrentABC(), currentSection.workPlane));
  }
  forceAny();
}

function onConnectionEnd() {
  connectedSectionId = currentSection.getId() + 1;
  connectionEndABC = currentSection.isMultiAxis() ? currentSection.getFinalToolAxisABC() : getCurrentABC();
  setCurrentABC(connectionEndABC);
  forceAny();
}

// CAM has already positioned all axes at the incoming operation's clearance point.
function finishConnectedPositioning(section) {
  var abc = connectionEndABC;
  tcp.isSupportedByOperation = isTCPSupportedByOperation(section);
  setTCP(tcp.isSupportedByOperation);
  if (section.isMultiAxis()) {
    cancelTransformation();
  } else {
    setRotation(machineConfiguration.getRemainingOrientation(abc, section.workPlane));
    if (!currentWorkPlaneABC || !sameTablePosition(abc, currentWorkPlaneABC)) {
      writeIndexedPlane(abc, false);
      onCommand(COMMAND_LOCK_MULTI_AXIS);
    }
  }
  forceAny();
  return abc;
}

function onSection() {
  if (currentSection.getProperty("indexedAttitude", "automatic") != "automatic" && (currentSection.isMultiAxis() || isPolarModeActive())) {
    error(subst(localize("Indexed attitude requires a fixed tool axis in operation '%1'. Select Automatic for simultaneous or polar machining."),
      currentSection.getParameter("operation-comment", currentSection.getId() + 1)));
    return;
  }
  blumInSection = true;
  var forceSectionRestart = optionalSection && !currentSection.isOptional();
  optionalSection = currentSection.isOptional();
  var toolKey = getProperty("toolAsName") ? "description" : "number";
  var previous = isFirstSection() ? undefined : adjacentOperation(-1);
  var insertToolCall = isToolChangeNeeded(toolKey) || forceSectionRestart || (previous && previous.getTool()[toolKey] != tool[toolKey]);
  var newWorkOffset = isNewWorkOffset() || forceSectionRestart || (previous && previous.workOffset != currentSection.workOffset);
  var connected = currentSection.getId() == connectedSectionId && !insertToolCall;
  var newWorkPlane = !connected && (isFirstSection() || isNewWorkPlane() || forceSectionRestart ||
    Vector.diff(defineWorkPlane(previous, false), defineWorkPlane(currentSection, false)).length > 1e-4);

  activeWashdownMode = washdownModes[currentSection.getId()];
  var nextExtractionCode = sectionExtractionCodes[currentSection.getId()];
  var extractionChanged = activeExtractionCode != nextExtractionCode;
  activeExtractionCode = nextExtractionCode;
  if ((hasWashdownOverrides || extractionChanged) && !forceSectionRestart) {
    var pressure = sectionPressures[currentSection.getId()];
    var changingFlood = currentCoolantMode == COOLANT_FLOOD && externalFloodCoolant.on != pressure.flood;
    var entryCoolant = insertToolCall || changingFlood || isGunDrillingSection(currentSection) ? COOLANT_OFF : currentCoolantMode;
    if (extractionChanged) {
      setExtraction(entryCoolant, true);
    }
    if (hasWashdownOverrides) {
      setWashdown(entryCoolant, true);
    }
  }

  if (!connected && (insertToolCall || newWorkOffset || newWorkPlane || state.tcpIsActive)) {
    if (forceSectionRestart) {
      state.retractedZ = false;
    }
    setTCP(false, forceSectionRestart && tcp.isSupportedByMachine);
    if (insertToolCall) {
      if (forceSectionRestart && currentCoolantMode == COOLANT_OFF) {
        writeBlock(mFormat.format(9)); // the optional coolant-off block may have been skipped
      } else {
        setCoolant(COOLANT_OFF);
      }
      if (forceSectionRestart) {
        setMachiningAuxiliaries(COOLANT_OFF, true, true); // resynchronize after skipped optional sections
      }
    } else {
      writeRetract(Z);
      if (!isFirstSection() && newWorkPlane) {
        cancelWorkPlane(false);
      }
    }
  }

  writeCommentGap();
  writeStructureComment(getParameter("operation-comment", ""));
  if (getProperty("showNotes")) {
    writeSectionNotes();
  }

  var measurement = currentSection.getProperty("blumMeasurement", "off");
  var measureBefore = leadingBlumMeasurement || measurement != "off";
  leadingBlumMeasurement = false;
  // tool change
  if (insertToolCall) {
    if (!isFirstSection()) {
      onCommand(COMMAND_STOP_SPINDLE);
    }
    writeToolCall(tool);
  }
  if (measureBefore) {
    writeBlumCycle(currentSection, true, spindleSpeed);
  }
  if (insertToolCall || measureBefore) {
    if (tool.type != TOOL_PROBE) {
      onCommand(tool.clockwise ? COMMAND_SPINDLE_CLOCKWISE : COMMAND_SPINDLE_COUNTERCLOCKWISE);
    }
  } else {
    startSpindle(tool, insertToolCall);
  }

  if (restoreAuxiliariesAfterBlum) {
    setMachiningAuxiliaries(COOLANT_OFF, true);
    restoreAuxiliariesAfterBlum = false;
  }

  // write parametric feedrate table
  if (typeof initializeParametricFeeds == "function") {
    initializeParametricFeeds(insertToolCall);
  }

  if (!connected && currentSection.workOffset != 0) {
    currentWorkOffset = undefined;
  }
  writeWCS();
  forceXYZ();

  var abc = connected ? finishConnectedPositioning(currentSection) : defineWorkPlane(currentSection, true, insertToolCall);
  if (tool.type == TOOL_PROBE) {
    onCommand(COMMAND_PROBE_ON);
  }
  var angularMode = currentSection.getProperty("angularAlignment", "fusion");
  var angularSurface = isInspectionOperation() && angularMode != "fusion";
  if (isInspectionOperation() && !angularSurface) {
    inspectionStartSection(); // verify probe data before the first XYZ approach
  }

  writeSectionTuning(currentSection);

  // prepositioning
  applyCoolantPressure(sectionPressures[currentSection.getId()]);
  setOperationConveyor(forceSectionRestart);
  var initialPosition = getFramePosition(currentSection.getInitialPosition());
  var isRequired = insertToolCall || state.retractedZ || (!state.tcpIsActive && tcp.isSupportedByOperation) ||
    (previous && previous.isMultiAxis());
  if (!connected && !angularSurface) {
    writeInitialPositioning(initialPosition, isRequired);
  }

  // Cycle 241 switches coolant at the deepened starting point and off at hole depth.
  setCoolant(isGunDrillingSection(currentSection) ? COOLANT_OFF : tool.coolant);

  if (angularSurface) {
    writeAngularSurfacePair(angularMode, abc, initialPosition);
    skipRemainingSection(); // The native probing cycles own the complete two-point toolpath.
    return;
  }
  if (subprogramsAreSupported() && !isInspectionOperation() && !isProbeOperation()) {
    // Keep probe results and their tolerance-error labels in the same NC program.
    subprogramDefine(initialPosition, abc); // define subprogram
  }
}

function setTCP(_tcp, force) {
  if (!force) {
    if (!tcp.isSupportedByMachine || state.tcpIsActive == _tcp) {
      return;
    }
  }
  var tcpCode = _tcp ? getProperty("useFunctionTCPM") ? "FUNCTION TCPM F TCP AXIS POS PATHCTRL AXIS" : mFormat.format(128) :
    getProperty("useFunctionTCPM") ? "FUNCTION RESET TCPM" : mFormat.format(129);
  state.tcpIsActive = _tcp;

  writeBlock(tcpCode);
  machineSimulation({}); // update machine simulation TCP state
}

function onDwell(seconds) {
  validate(seconds >= 0);
  writeBlock("CYCL DEF 9.0", localize("DWELL TIME"));
  writeBlock("CYCL DEF 9.1 DWELL", secFormat.format(seconds));
}

function checkedSpindleSpeed(rpm) {
  var machineLimit = machineConfiguration.getMaximumSpindleSpeed();
  var limit = machineLimit > 0 ? Math.min(machineLimit, grobSpindleLimit) : grobSpindleLimit;
  validate(isFinite(rpm) && rpm >= 0 && rpm <= limit,
    subst(localize("Commanded spindle speed %1 RPM exceeds the G550 operating range (0 to %2 RPM)."), rpm, limit));
  return rpm;
}

function formatToolSpindleSpeed(tool, rpm) {
  if (tool.type == TOOL_PROBE) {
    return getProperty("outputSpindleSpeedForProbing") ? sOutput.format(checkedSpindleSpeed(50)) : "";
  }
  return sOutput.format(checkedSpindleSpeed(rpm));
}

function onSpindleSpeed(spindleSpeed) {
  writeBlock("TOOL CALL", getSpindleAxisLetter(machineConfiguration.getSpindleAxis()),
    formatToolSpindleSpeed(tool, spindleSpeed)
  );
}

function onCyclePoint(x, y, z) {
  state.retractedZ = false; // Native cycles can move the tool without formatting a Z word.
  if (isInspectionOperation()) {
    inspectSurfacePoint(cycle, x, y, z);
  } else if (isProbeOperation()) {
    writeProbeCycle(cycle, x, y, z);
  } else {
    writeDrillCycle(cycle, x, y, z);
  }
}

function onCycleEnd() {
  if (subprogramsAreSupported() && subprogramState.cycleSubprogramIsActive) {
    subprogramEnd();
  }
  if (getProperty("useLiveConnection") && isProbeOperation() && typeof liveConnectionWriteData == "function") {
    liveConnectionWriteData("macroEnd");
  }
  zOutput.reset();
  forceFeed();
}

var mapCommand = {
  COMMAND_SPINDLE_CLOCKWISE       : 3,
  COMMAND_SPINDLE_COUNTERCLOCKWISE: 4,
  COMMAND_STOP_SPINDLE            : 5
};

var probeEnabled;
function onCommand(command) {
  switch (command) {
  case COMMAND_END:
    setMachiningAuxiliaries(COOLANT_OFF, false);
    writeBlock(mFormat.format(30));
    return;
  case COMMAND_STOP:
  case COMMAND_OPTIONAL_STOP:
    setMachiningAuxiliaries(COOLANT_OFF, false);
    writeBlock(mFormat.format(command == COMMAND_STOP ? 0 : 1));
    setMachiningAuxiliaries(currentCoolantMode, true);
    forceSpindleSpeed = true;
    forceCoolant = true;
    return;
  case COMMAND_COOLANT_OFF:
    setCoolant(COOLANT_OFF);
    return;
  case COMMAND_COOLANT_ON:
    setCoolant(tool.coolant);
    return;
  case COMMAND_LOAD_TOOL:
    // Only a section start supplies the spindle, work plane and approach after a tool change.
    error(localize("An in-operation tool reload has no programmed re-entry move. Use Force Tool Change before the next operation."));
    return;
  case COMMAND_START_SPINDLE:
    var spindleSpeedIsRequired = forceSpindleSpeed || operationNeedsSafeStart || rpmFormat.areDifferent(spindleSpeed, sOutput.getCurrent());
    if (spindleSpeedIsRequired) {
      onSpindleSpeed(spindleSpeed);
      forceSpindleSpeed = false;
    }
    if (tool.type != TOOL_PROBE) {
      onCommand(tool.clockwise ? COMMAND_SPINDLE_CLOCKWISE : COMMAND_SPINDLE_COUNTERCLOCKWISE);
    }
    return;
  case COMMAND_LOCK_MULTI_AXIS:
    writeBlock(mFormat.format(10)); // clamp the rotary axes for indexed cutting
    return;
  case COMMAND_UNLOCK_MULTI_AXIS:
    writeBlock(mFormat.format(11)); // release both rotary axes before positioning
    return;
  case COMMAND_CHANGE_PALLET:
    error(localize("This GROB G550 has no pallet changer."));
    return;
  case COMMAND_START_CHIP_TRANSPORT:
    writeBlock(mFormat.format(51));
    conveyorBlock = undefined; // Manual NC can override an operation setting
    return;
  case COMMAND_STOP_CHIP_TRANSPORT:
    writeBlock(mFormat.format(50));
    conveyorBlock = "M50";
    return;
  case COMMAND_BREAK_CONTROL:
  case COMMAND_TOOL_MEASURE:
    validate(!blumInSection, localize("Place a BLUM Manual NC command between operations so the next approach can be re-established."));
    if (!lastBlumSection && command == COMMAND_TOOL_MEASURE) {
      leadingBlumMeasurement = true;
    } else {
      validate(lastBlumSection, localize("Tool Break Control needs a preceding operation with a loaded tool."));
      writeBlumCycle(lastBlumSection, command == COMMAND_TOOL_MEASURE, lastBlumSpeed);
    }
    return;
  case COMMAND_PROBE_ON:
  case COMMAND_PROBE_OFF:
    var enableProbe = command == COMMAND_PROBE_ON;
    if (probeEnabled !== enableProbe) {
      writeBlock(mFormat.format(enableProbe ? 22 : 23));
      probeEnabled = enableProbe;
    }
    return;
  case COMMAND_LIVE_ALIGNMENT:
    onLiveAlignment();
    return;
  }

  var stringId = getCommandStringId(command);
  var mcode = mapCommand[stringId];
  if (mcode != undefined) {
    writeBlock(mFormat.format(mcode));
  } else {
    onUnsupportedCommand(command);
  }
}

var lastBlumSection;
var lastBlumSpeed;
var leadingBlumMeasurement = false;
var blumInSection = false;
var blumErrorLabel = false;
var restoreAuxiliariesAfterBlum = false;

function writeBlumCycle(section, measure, rpm) {
  var cutter = section.getTool();
  validate(!getProperty("toolAsName") && cutter.number > 0 && cutter.type != TOOL_PROBE,
    localize("BLUM needs a numbered cutting tool loaded by TOOL CALL. Disable Tool as name and select a cutting tool."));
  validate(cutter.clockwise && checkedSpindleSpeed(rpm) > 360,
    localize("This BLUM rotating-tool sequence requires a clockwise tool and more than 360 RPM. Lower S values can select spindle orientation."));
  var drill = cutter.type == TOOL_DRILL || cutter.type == TOOL_DRILL_CENTER || cutter.type == TOOL_DRILL_SPOT;
  var endOrFaceMill = cutter.type == TOOL_MILLING_END_FLAT || cutter.type == TOOL_MILLING_FACE;
  var direction = section.getProperty("blumBreakDirection", "auto");
  var words;
  if (measure) {
    var mode = section.getProperty("blumMeasurement", "off");
    validate(["off", "center", "both", "length", "radius", "edges"].indexOf(mode) >= 0,
      localize("Unknown BLUM measurement selection. Select a measuring cycle in the operation."));
    if (mode == "off") {
      validate(drill || endOrFaceMill,
        localize("Choose an explicit BLUM measuring geometry in Measure tool before operation for this tool shape."));
      mode = drill ? "center" : "both";
    }
    words = [mode == "center" ? "TCH PROBE 583 WZ-LAENGE" : "TCH PROBE 584 WZ-LAENGE, WZ-RADIUS", probeQ(350, 0, "MEASURE TOOL")];
    if (mode != "center") {
      words.push(probeQ(351, mode == "length" ? 1 : mode == "radius" ? 2 : 0, "MEASUREMENT SCOPE"),
        probeQ(352, mode == "edges" ? 1 : 0, "EDGE CONTROL"), probeQ(355, -1, "LOWER EDGE / ONE SIDE"));
    }
    words.push(probeQ(361, 3, "REPEAT MEASUREMENTS"), probeQ(362, toPreciseUnit(0.01, MM), "REPEAT TOLERANCE"),
      probeQ(359, 0, "LENGTH CORRECTION"));
    if (mode != "center") {
      words.push(probeQ(360, 0, "RADIUS CORRECTION"));
    }
  } else if (direction == "edges" || (direction == "auto" && endOrFaceMill && cutter.cornerRadius == 0 && cutter.numberOfFlutes > 1)) {
    words = ["TCH PROBE 585 SCHNEID.KONTROLLE SF", probeQ(353, 0, "CHECK AT TOOL TABLE LOFFS"),
      probeQ(354, toPreciseUnit(100, MM), "CHECK FEED"), probeQ(365, 0, "ONE REVOLUTION"),
      probeQ(368, 0, "CUT FROM TOOL TABLE")];
  } else {
    validate(["auto", "pull", "push"].indexOf(direction) >= 0, localize("Unknown BLUM break control method."));
    validate(direction != "auto" || drill, localize("Select a verified BLUM Break control method for this tool geometry."));
    var radial = section.getProperty("blumRadialOffset", 0);
    var correction = section.getProperty("blumLengthCorrection", 0);
    validate(isFinite(radial) && radial >= 0 && radial <= 999.999 &&
      xyzFormat.getResultingValue(toPreciseUnit(radial, MM)) < cutter.diameter / 2,
      localize("BLUM Q357 must be nonnegative and smaller than the cutting radius."));
    validate(isFinite(correction) && correction >= -99.999 && correction <= 99.999,
      localize("BLUM Q359 must be within +/-99.999 mm."));
    words = ["TCH PROBE 586 WZ-BRUCHKONTROLLE", probeQ(356, direction == "push" ? -1 : 1, "CHECK DIRECTION"),
      probeQ(357, toPreciseUnit(radial, MM), "RADIAL OFFSET"), probeQ(359, toPreciseUnit(correction, MM), "CORE LENGTH CORRECTION")];
  }
  if (!measure) {
    words.push(probeQ(375, 0, "SEQUENTIAL APPROACH"), probeQ(376, toPreciseUnit(50, MM), "SAFETY DISTANCE"));
  }
  setCoolant(COOLANT_OFF);
  setMachiningAuxiliaries(COOLANT_OFF, false);
  onCommand(COMMAND_STOP_SPINDLE);
  setTCP(false);
  writeRetract(Z);
  setWorkPlane(new Vector(0, 0, 0), true);
  writeBlock("TOOL CALL", cutter.number, "Z", sOutput.format(rpm)); // BLUM reads this TOOL.T row and spindle speed
  writeBlock(words.join(EOL_));
  writeBlock('FN 10: IF Q199 NE +0 GOTO LBL "BLUM_TOOL_ERROR"');
  blumErrorLabel = true;
  if (measure) {
    writeBlock("TOOL CALL", cutter.number, "Z", sOutput.format(rpm)); // activate the measured TOOL.T data
  }
  state.retractedZ = false; // BLUM finishes at its own retract plane
  writeRetract(Z);
  forceWorkPlane();
  forceAny();
  forceSpindleSpeed = true;
  forceCoolant = true;
  restoreAuxiliariesAfterBlum = true;
}

function onSectionEnd() {
  if (subprogramsAreSupported()) {
    subprogramEnd();
  }
  var next = isLastSection() ? undefined : adjacentOperation(1);
  // Stop a managed run before it can carry into manual control or across block skip.
  if (conveyorModes[currentSection.getId()] != "manual" && conveyorBlock != "M50" && (isLastSection() ||
      next.isOptional() != optionalSection || conveyorModes[next.getId()] == "manual")) {
    onCommand(COMMAND_STOP_CHIP_TRANSPORT);
  }
  // Keep pressure setup and cleanup on the same side of optional block skip.
  if (activeThroughToolBar && (currentCoolantMode == COOLANT_THROUGH_TOOL || currentCoolantMode == COOLANT_FLOOD_THROUGH_TOOL) &&
      (isLastSection() || optionalSection != next.isOptional())) {
    setCoolant(COOLANT_OFF);
  }
  if (!isLastSection() && next.getTool().coolant != tool.coolant) {
    setCoolant(COOLANT_OFF);
  }
  // End a managed run before manual control or on the same side of a block-skip boundary.
  if (hasWashdownOverrides && (isLastSection() ? optionalSection :
      next.isOptional() != optionalSection || washdownModes[next.getId()] == "false")) {
    setWashdown(COOLANT_OFF, false);
  }
  if (pendingAngular403) {
    // All CAM exit moves in this section precede the physical preset change.
    writeRetract(Z);
    runAngular403(pendingAngular403);
    pendingAngular403 = undefined;
  }
  writeProbeLog();
  if (isInspectionOperation() && currentSection.getProperty("angularAlignment", "fusion") == "fusion") {
    inspection.lastFinishedSection = getCurrentSectionId();
  }
  if (tool.type == TOOL_PROBE) {
    onCommand(COMMAND_PROBE_OFF);
  }
  lastBlumSection = currentSection;
  lastBlumSpeed = spindleSpeed;
  if (tool.breakControl && (isLastSection() || optionalSection != next.isOptional() ||
      !next.getTool().breakControl || isToolChangeNeeded(next, getProperty("toolAsName") ? "description" : "number"))) {
    writeBlumCycle(currentSection, false, spindleSpeed);
  }
  blumInSection = false;
  forceAny();
}

function onClose() {
  validate(!leadingBlumMeasurement, localize("Measure Tool needs an operation with a numbered cutting tool."));
  var lastOptional = optionalSection;
  optionalSection = false;
  setTCP(false, lastOptional && tcp.isSupportedByMachine);
  writeTuningMode("0"); // restore Standard if it is not already established on every path
  if (lastOptional) {
    activeExtractionCode = 40; // establish off on both block-skip paths
    if (hasWashdownOverrides) {
      activeWashdownMode = "false"; // the optional washdown run was closed inside its own section
    }
    writeBlock(mFormat.format(9)); // optional sections may have been skipped
    setMachiningAuxiliaries(COOLANT_OFF, true, true);
  } else {
    setCoolant(COOLANT_OFF);
  }
  onCommand(COMMAND_STOP_SPINDLE);
  if (lastOptional) {
    state.retractedZ = false;
    forceWorkPlane();
  }
  writeRetract(Z);
  setWorkPlane(new Vector(0, 0, 0), true); // return to neutral and clamp the table
  if (getProperty("parkYAtEnd")) {
    var parkY = toPreciseUnit(555, MM);
    var travel = machineConfiguration.getAxisY().getRange();
    validate(travel.isNonRange() || (parkY >= travel.minimum && parkY <= travel.maximum), localize("Y +555 mm park is outside the selected machine travel."));
    writeBlock("L", "Y" + xyzFormat.format(parkY), "R0 FMAX M91");
    machineSimulation({y:parkY, coordinates:MACHINE});
  }
  writeBlock(mFormat.format(127)); // cancel shortest path traverse
  if (inspection.results) {
    inspectionRecord("END");
  }
  onCommand(COMMAND_END);

  if (subprogramsAreSupported()) {
    writeSubprograms();
  }
  if (inspection.results) {
    writeInspectionAbort("INSPECT_PROBE_DATA", "Check the calibrated workpiece probe radius and measuring feed.");
    writeInspectionAbort("INSPECT_NO_CONTACT", "Inspection probe did not touch the part.", 1014);
  }
  if (checkAngularPreset) {
    var faults = [["B_ALIGNMENT_PRESET", "B ZERO NOT RETAINED AFTER SETUP PRESET RELOAD"]];
    if (checkSideAlignment) {
      faults.push(["B_ALIGNMENT_LIMIT", "ANGLE EXCEEDS THE COMMISSIONED B CORRECTION LIMIT"],
        ["B_ALIGNMENT_RESIDUAL", "RESIDUAL B ANGLE EXCEEDS 0.01 DEG - CHECK SETUP AND AXIS DIRECTION"]);
    }
    for (var fault = 0; fault < faults.length; ++fault) {
      writeBlock("LBL", inspectionString(faults[fault][0]));
      writeComment(faults[fault][1]);
      writeAuxiliariesOff();
      writeBlock("FN 14: ERROR = 1072");
      writeBlock("M30");
    }
  }
  if (blumErrorLabel) {
    writeBlock('LBL "BLUM_TOOL_ERROR"');
    writeComment("BLUM Q199: 1 WEAR / 2 BROKEN TOOL");
    writeAuxiliariesOff();
    writeBlock(mFormat.format(5));
    writeBlock("FN 14: ERROR = 1072");
    writeBlock(mFormat.format(30));
  }
  if (outputErrorLabel) {
    writeBlock("LBL \"ERROR_OUT_OF_TOLERANCE\"");
    writeComment(localize("MEASURED POSITION IS OUT OF TOLERANCE."));
    writeAuxiliariesOff();
    writeBlock("FN 14: ERROR = 1072");
    writeBlock(mFormat.format(0));
    writeBlock("LBL 0");
  }
  writeBlock("END PGM", (programName ? programName : ""), ((unit == MM) ? "MM" : "INCH"));
}

// >>>>> INCLUDED FROM include_files/commonFunctions.cpi
// internal variables, do not change
var receivedMachineConfiguration;
var tcp = {isSupportedByControl:getSetting("supportsTCP", true), isSupportedByMachine:false, isSupportedByOperation:false};
var state = {
  retractedX              : false, // specifies that the machine has been retracted in X
  retractedY              : false, // specifies that the machine has been retracted in Y
  retractedZ              : false, // the current tool is known to be at the tunnel entrance
  tcpIsActive             : false, // specifies that TCP is currently active
  twpIsActive             : false, // specifies that TWP is currently active
  lengthCompensationActive: !getSetting("outputToolLengthCompensation", true), // specifies that tool length compensation is active
  mainState               : true // specifies the current context of the state (true = main, false = optional)
};
var validateLengthCompensation = getSetting("outputToolLengthCompensation", true); // disable validation when outputToolLengthCompensation is disabled
var multiAxisFeedrate;
var sequenceNumber;
var optionalSection = false;
var currentWorkOffset;
var forceSpindleSpeed = false;
var operationNeedsSafeStart = false; // used to convert blocks to optional for safeStartAllOperations

function activateMachine() {
  // disable unsupported rotary axes output
  if (!machineConfiguration.isMachineCoordinate(0) && (typeof aOutput != "undefined")) {
    aOutput.disable();
  }
  if (!machineConfiguration.isMachineCoordinate(1) && (typeof bOutput != "undefined")) {
    bOutput.disable();
  }
  if (!machineConfiguration.isMachineCoordinate(2) && (typeof cOutput != "undefined")) {
    cOutput.disable();
  }

  // setup usage of useTiltedWorkplane
  settings.workPlaneMethod.useTiltedWorkplane = getProperty("useTiltedWorkplane") != undefined ? getProperty("useTiltedWorkplane") :
    getSetting("workPlaneMethod.useTiltedWorkplane", false);

  if (!machineConfiguration.isMultiAxisConfiguration()) {
    return; // don't need to modify any settings for 3-axis machines
  }

  // identify if any of the rotary axes has TCP enabled
  var axes = [machineConfiguration.getAxisU(), machineConfiguration.getAxisV(), machineConfiguration.getAxisW()];
  tcp.isSupportedByMachine = axes.some(function(axis) {return axis.isEnabled() && axis.isTCPEnabled();}); // true if TCP is enabled on any rotary axis
  if (tcp.isSupportedByMachine) {
    bufferRotaryMoves = false; // disable bufferRotaryMoves if TCP is enabled on any rotary axis
  }

  // save multi-axis feedrate settings from machine configuration
  var mode = machineConfiguration.getMultiAxisFeedrateMode();
  var type = mode == FEED_INVERSE_TIME ? machineConfiguration.getMultiAxisFeedrateInverseTimeUnits() :
    (mode == FEED_DPM ? machineConfiguration.getMultiAxisFeedrateDPMType() : DPM_STANDARD);
  multiAxisFeedrate = {
    mode     : mode,
    maximum  : machineConfiguration.getMultiAxisFeedrateMaximum(),
    type     : type,
    tolerance: mode == FEED_DPM ? machineConfiguration.getMultiAxisFeedrateOutputTolerance() : 0,
    bpwRatio : mode == FEED_DPM ? machineConfiguration.getMultiAxisFeedrateBpwRatio() : 1
  };

  // setup of retract/reconfigure  TAG: Only needed until post kernel supports these machine config settings
  if (receivedMachineConfiguration && machineConfiguration.performRewinds()) {
    safeRetractDistance = machineConfiguration.getSafeRetractDistance();
    safePlungeFeed = machineConfiguration.getSafePlungeFeedrate();
    safeRetractFeed = machineConfiguration.getSafeRetractFeedrate();
  }
  if (typeof safeRetractDistance == "number" && getProperty("safeRetractDistance") != undefined && getProperty("safeRetractDistance") != 0) {
    safeRetractDistance = getProperty("safeRetractDistance");
  }

  if (revision >= 50294) {
    activateAutoPolarMode({tolerance:tolerance / 2, optimizeType:OPTIMIZE_AXIS, expandCycles:getSetting("polarCycleExpandMode", EXPAND_ALL)});
  }

  if (machineConfiguration.isHeadConfiguration() && getSetting("workPlaneMethod.compensateToolLength", false)) {
    for (var i = 0; i < getNumberOfSections(); ++i) {
      var section = getSection(i);
      if (section.isMultiAxis()) {
        machineConfiguration.setToolLength(getBodyLength(section.getTool())); // define the tool length for head adjustments
        section.optimizeMachineAnglesByMachine(machineConfiguration, OPTIMIZE_AXIS);
      }
    }
  } else {
    optimizeMachineAngles2(OPTIMIZE_AXIS);
  }
}

function getBodyLength(tool) {
  for (var i = 0; i < getNumberOfSections(); ++i) {
    var section = getSection(i);
    if (tool.number == section.getTool().number) {
      if (section.hasParameter("operation:tool_assemblyGaugeLength")) { // For Fusion
        return section.getParameter("operation:tool_assemblyGaugeLength", tool.bodyLength + tool.holderLength);
      } else { // Legacy products
        return section.getParameter("operation:tool_overallLength", tool.bodyLength + tool.holderLength);
      }
    }
  }
  return tool.bodyLength + tool.holderLength;
}

function getFeed(f) {
  if (getProperty("useG95")) {
    return feedOutput.format(f / spindleSpeed); // use feed value
  }
  if (typeof activeMovements != "undefined" && activeMovements) {
    var feedContext = activeMovements[movement];
    if (feedContext != undefined) {
      if (!feedFormat.areDifferent(feedContext.feed, f)) {
        if (feedContext.id == currentFeedId) {
          return ""; // nothing has changed
        }
        forceFeed();
        currentFeedId = feedContext.id;
        return settings.parametricFeeds.feedOutputVariable + (settings.parametricFeeds.firstFeedParameter + feedContext.id);
      }
    }
    currentFeedId = undefined; // force parametric feed next time
  }
  return feedOutput.format(f); // use feed value
}

function validateCommonParameters() {
  validateToolData();
  for (var i = 0; i < getNumberOfSections(); ++i) {
    var section = getSection(i);
    // Resolve unset operation properties before a running section can supply its own fallback.
    conveyorModes[section.getId()] = section.getProperty("chipConveyor", "manual");
    if (getSection(0).workOffset == 0 && section.workOffset > 0) {
      if (!(typeof wcsDefinitions != "undefined" && wcsDefinitions.useZeroOffset)) {
        error(localize("Using multiple work offsets is not possible if the initial work offset is 0."));
      }
    }
    if (section.isMultiAxis()) {
      // Fusion expands simultaneous drilling into moves without a pilot-depth callback.
      if (section.getTool().coolant != COOLANT_OFF) {
        validate(!isGunDrillingSection(section, true), localize(gunDrillCoolantOrientationError));
      }
      validate(section.isOptimizedForMachine(), localize("Simultaneous toolpaths require G550 A/B machine angles."));
      validate(machineConfiguration.getAxisU().isTCPEnabled() && machineConfiguration.getAxisV().isTCPEnabled() &&
        machineConfiguration.getMultiAxisFeedrateMode() == FEED_FPM,
        localize("For simultaneous G550 machining, enable TCP on both rotary axes and use feed per minute."));
    }
  }
}

function validateToolData() {
  var _default = 99999;
  var _maximumToolLengthOffset = settings.maximumToolLengthOffset == undefined ? _default : settings.maximumToolLengthOffset;
  var _maximumToolDiameterOffset = settings.maximumToolDiameterOffset == undefined ? _default : settings.maximumToolDiameterOffset;

  var header = ["Detected maximum values are out of range.", "Maximum values:"];
  var warnings = {
    lengthOffset  : {msg:"Tool length offset value exceeds the maximum value for tool: " + EOL, max:" Tool length offset: " + _maximumToolLengthOffset, values:[]},
    diameterOffset: {msg:"Tool diameter offset value exceeds the maximum value for tool: " + EOL, max:" Tool diameter offset: " + _maximumToolDiameterOffset, values:[]}
  };

  var toolIds = [];
  for (var i = 0; i < getNumberOfSections(); ++i) {
    var section = getSection(i);
    var toolNumber = section.getTool().number;
    if (!getProperty("toolAsName")) {
      validate(toolNumber >= 0 && toolNumber <= 30000 && Math.floor(toolNumber) == toolNumber,
        subst(localize("Tool number %1 is outside the iTNC 530 range 0-30000."), toolNumber));
    }
    if (toolIds.indexOf(section.getTool().getToolId()) === -1) {
      var lengthOffset = section.getTool().lengthOffset;
      var diameterOffset = section.getTool().diameterOffset;
      var comment = section.getParameter("operation-comment", "");

      if (lengthOffset > _maximumToolLengthOffset) {
        warnings.lengthOffset.values.push(SP + "Tool " + toolNumber + " (" + comment + "," + " Length offset: " + lengthOffset + ")" + EOL);
      }
      if (diameterOffset > _maximumToolDiameterOffset) {
        warnings.diameterOffset.values.push(SP + "Tool " + toolNumber + " (" + comment + "," + " Diameter offset: " + diameterOffset + ")" + EOL);
      }
      toolIds.push(section.getTool().getToolId());
    }
  }

  warnings.lengthOffset.values.sort(function(a, b) {return a.localeCompare(b);});
  warnings.diameterOffset.values.sort(function(a, b) {return a.localeCompare(b);});

  var warningMessages = [];
  for (var key in warnings) {
    if (warnings[key].values != "") {
      header.push(warnings[key].max); // add affected max values to the header
      warningMessages.push(warnings[key].msg + warnings[key].values.join(""));
    }
  }
  if (warningMessages.length != 0) {
    warningMessages.unshift(header.join(EOL) + EOL);
    warning(warningMessages.join(EOL));
  }
}

function forceFeed() {
  currentFeedId = undefined;
  feedOutput.reset();
}

/** Force output of X, Y, and Z. */
function forceXYZ() {
  xOutput.reset();
  yOutput.reset();
  zOutput.reset();
}

/** Force output of A, B, and C. */
function forceABC() {
  aOutput.reset();
  bOutput.reset();
  cOutput.reset();
}

/** Force output of X, Y, Z, A, B, C, and F on next output. */
function forceAny() {
  forceXYZ();
  forceABC();
  forceFeed();
}

/**
  Writes the specified block.
*/
function writeBlock() {
  var text = formatWords(arguments);
  if (!text) {
    return;
  }
  var prefix = getSetting("sequenceNumberPrefix", "N");
  var suffix = getSetting("writeBlockSuffix", "");
  if ((optionalSection || skipBlocks) && !getSetting("supportsOptionalBlocks", true)) {
    error(localize("Optional blocks are not supported by this post."));
  }
  if (getProperty("showSequenceNumbers") == "true") {
    if (sequenceNumber == undefined || sequenceNumber >= settings.maximumSequenceNumber) {
      sequenceNumber = getProperty("sequenceNumberStart");
    }
    if (optionalSection || skipBlocks) {
      writeWords2("/", prefix + sequenceNumber, text + suffix);
    } else {
      writeWords2(prefix + sequenceNumber, text + suffix);
    }
    sequenceNumber += getProperty("sequenceNumberIncrement");
  } else {
    if (optionalSection || skipBlocks) {
      writeWords2("/", text + suffix);
    } else {
      writeWords(text + suffix);
    }
  }
}

validate(settings.comments, "Setting 'comments' is required but not defined.");
function formatComment(text) {
  var prefix = settings.comments.prefix;
  var suffix = settings.comments.suffix;
  var _permittedCommentChars = settings.comments.permittedCommentChars == undefined ? "" : settings.comments.permittedCommentChars;
  switch (settings.comments.outputFormat) {
  case "upperCase":
    text = text.toUpperCase();
    _permittedCommentChars = _permittedCommentChars.toUpperCase();
    break;
  case "lowerCase":
    text = text.toLowerCase();
    _permittedCommentChars = _permittedCommentChars.toLowerCase();
    break;
  case "ignoreCase":
    _permittedCommentChars = _permittedCommentChars.toUpperCase() + _permittedCommentChars.toLowerCase();
    break;
  default:
    error(localize("Unsupported option specified for setting 'comments.outputFormat'."));
  }
  if (_permittedCommentChars != "") {
    text = filterText(String(text), _permittedCommentChars);
  }
  text = String(text).substring(0, settings.comments.maximumLineLength - prefix.length - suffix.length);
  return text != "" ? prefix + text + suffix : "";
}

/**
  Output a comment.
*/
function writeComment(text) {
  var width = settings.comments.maximumLineLength - settings.comments.prefix.length - settings.comments.suffix.length;
  if (!text || width <= 0) {
    return;
  }
  var comments = String(text).split(/\r?\n/);
  for (var i = 0; i < comments.length; ++i) {
    var line = comments[i];
    while (line.length) {
      var end = line.length;
      if (end > width) {
        var space = line.lastIndexOf(" ", width);
        end = space > 0 ? space : width;
      }
      var comment = formatComment(line.substring(0, end));
      if (comment) {
        if (getSetting("comments.showSequenceNumbers", false)) {
          writeBlock(comment);
        } else {
          writeln(comment);
        }
      }
      line = line.substring(end).replace(/^ +/, "");
    }
  }
}

function onComment(text) {
  writeComment(text);
}

/**
  Writes the specified block - used for tool changes only.
*/
function writeToolBlock() {
  var show = getProperty("showSequenceNumbers");
  setProperty("showSequenceNumbers", (show == "true" || show == "toolChange") ? "true" : "false");
  writeBlock(arguments);
  setProperty("showSequenceNumbers", show);
  machineSimulation({/*x:toPreciseUnit(200, MM), y:toPreciseUnit(200, MM), coordinates:MACHINE,*/ mode:TOOLCHANGE}); // move machineSimulation to a tool change position
}

var skipBlocks = false;
var initialState = JSON.parse(JSON.stringify(state)); // save initial state
var optionalState = JSON.parse(JSON.stringify(state));
var saveCurrentSectionId = undefined;
function writeStartBlocks(isRequired, code) {
  var saveSkipBlocks = skipBlocks;
  var saveMainState = state; // save main state

  if (!isRequired) {
    if (!getProperty("safeStartAllOperations", false)) {
      return; // when safeStartAllOperations is disabled, dont output code and return
    }
    if (saveCurrentSectionId != getCurrentSectionId()) {
      saveCurrentSectionId = getCurrentSectionId();
      forceModals(); // force all modal variables when entering a new section
      optionalState = Object.create(initialState); // reset optionalState to initialState when entering a new section
    }
    skipBlocks = true; // if values are not required, but safeStartAllOperations is enabled - write following blocks as optional
    state = optionalState; // set state to optionalState if skipBlocks is true
    state.mainState = false;
  }
  code(); // writes out the code which is passed to this function as an argument

  state = saveMainState; // restore main state
  skipBlocks = saveSkipBlocks; // restore skipBlocks value
}

var pendingRadiusCompensation = -1;
function onRadiusCompensation() {
  pendingRadiusCompensation = radiusCompensation;
  if (pendingRadiusCompensation >= 0 && !getSetting("supportsRadiusCompensation", true)) {
    error(localize("Radius compensation mode is not supported."));
    return;
  }
}

function onPassThrough(text) {
  var commands = String(text).split(",");
  for (var i = 0; i < commands.length; ++i) {
    // Check literal NC words. Ignore quoted names and end-of-line comments.
    var code = commands[i].replace(/"[^"\r\n]*"|;[^\r\n]*/g, " ");
    var palletM = /(?:^|[^a-z_])M\s*0*(?:29|5[89]|6[0-3]|6[78]|30[0-6]|31[0-6]|37[23])(?![\d.])/i;
    if (palletM.test(code) || /\bCYCL\s+DEF\s+0*320\b/i.test(code)) {
      error(localize("This GROB G550 has no pallet changer. Remove the pallet command from Manual NC."));
      return;
    }
    if (/\b(?:CYCL\s+DEF\s+0*332\b|CALL\s+(?:PGM|LBL)\b)/i.test(code)) {
      activeTuningBlock = undefined; // Manual NC can set tuning directly or inside the called program.
    }
    if (code.trim()) {
      state.retractedZ = /^\s*M\s*0*47\s*$/i.test(code); // Other manual blocks can move the tool.
      zOutput.reset();
    }
    writeBlock(commands[i]);
  }
}

function forceModals() {
  if (arguments.length == 0) { // reset all modal variables listed below
    var modals = [
      "gMotionModal",
      "gPlaneModal",
      "gAbsIncModal",
      "gFeedModeModal",
      "feedOutput"
    ];
    if (operationNeedsSafeStart && (typeof currentSection != "undefined" && currentSection.isMultiAxis())) {
      modals.push("fourthAxisClamp", "fifthAxisClamp", "sixthAxisClamp");
    }
    for (var i = 0; i < modals.length; ++i) {
      if (typeof this[modals[i]] != "undefined") {
        this[modals[i]].reset();
      }
    }
  } else {
    for (var i in arguments) {
      arguments[i].reset(); // only reset the modal variable passed to this function
    }
  }
}

/** Helper function to be able to use a default value for settings which do not exist. */
function getSetting(setting, defaultValue) {
  var result = defaultValue;
  var keys = setting.split(".");
  var obj = settings;
  for (var i in keys) {
    if (obj[keys[i]] != undefined) { // setting does exist
      result = obj[keys[i]];
      if (typeof [keys[i]] === "object") {
        obj = obj[keys[i]];
        continue;
      }
    } else { // setting does not exist, use default value
      if (defaultValue != undefined) {
        result = defaultValue;
      } else {
        error("Setting '" + keys[i] + "' has no default value and/or does not exist.");
        return undefined;
      }
    }
  }
  return result;
}

function getForwardDirection(_section) {
  var forward = undefined;
  var _optimizeType = settings.workPlaneMethod && settings.workPlaneMethod.optimizeType;
  if (_section.isMultiAxis()) {
    forward = _section.workPlane.forward;
  } else if (!getSetting("workPlaneMethod.useTiltedWorkplane", false) && machineConfiguration.isMultiAxisConfiguration()) {
    if (_optimizeType == undefined) {
      var saveRotation = getRotation();
      getWorkPlaneMachineABC(_section, true);
      forward = getRotation().forward;
      setRotation(saveRotation); // reset rotation
    } else {
      var abc = getWorkPlaneMachineABC(_section, false);
      var forceAdjustment = settings.workPlaneMethod.optimizeType == OPTIMIZE_TABLES || settings.workPlaneMethod.optimizeType == OPTIMIZE_BOTH;
      forward = machineConfiguration.getOptimizedDirection(_section.workPlane.forward, abc, false, forceAdjustment);
    }
  } else {
    forward = getRotation().forward;
  }
  return forward;
}

/** Returns true when subprogram logic does exist into the post. */
function subprogramsAreSupported() {
  return typeof subprogramState != "undefined";
}

// Start of machine simulation connection move support
var debugSimulation = false; // enable to output debug information for connection move support in the NC program
var TCPON = "TCP ON";
var TCPOFF = "TCP OFF";
var TWPON = "TWP ON";
var TWPOFF = "TWP OFF";
var TOOLCHANGE = "TOOL CHANGE";
var WORK = "WORK CS";
var MACHINE = "MACHINE CS";
var MIN = "MIN";
var MAX = "MAX";
var SHORTEST = "SHORTEST";
var PROGRAMMED = "PROGRAMMED";
var WARNING_NON_RANGE = [0, 1, 2];
var isTwpOn;
var isTcpOn;
/**
 * Helper function for connection moves in machine simulation.
 * @param {Object} parameters An object containing the desired options for machine simulation.
 * @note Available properties are:
 * @param {Number} x X axis position, alternatively use MIN or MAX to move to the axis limit
 * @param {Number} y Y axis position, alternatively use MIN or MAX to move to the axis limit
 * @param {Number} z Z axis position, alternatively use MIN or MAX to move to the axis limit
 * @param {Number} a A axis position (in radians)
 * @param {Number} b B axis position (in radians)
 * @param {Number} c C axis position (in radians)
 * @param {Number} feed desired feedrate, automatically set to high/current feedrate if not specified
 * @param {String} mode mode TCPON | TCPOFF | TWPON | TWPOFF | TOOLCHANGE
 * @param {String} coordinates WORK | MACHINE - if undefined, work coordinates will be used by default
 * @param {Number} eulerAngles the calculated Euler angles for the workplane
 * @param {String} rotaryMode SHORTEST | PROGRAMMED - if undefined, the default rotary mode will be used
 * @example
  machineSimulation({a:abc.x, b:abc.y, c:abc.z, coordinates:MACHINE});
  machineSimulation({x:toPreciseUnit(200, MM), y:toPreciseUnit(200, MM), coordinates:MACHINE, mode:TOOLCHANGE});
  machineSimulation({a:abc.x, b:abc.y, c:abc.z, coordinates:MACHINE, rotaryMode:SHORTEST});
*/
function machineSimulation(parameters) {
  if (revision < 50198 || skipBlocks || (getSimulationStreamPath() == "" && !debugSimulation)) {
    return; // return when post kernel revision is lower than 50198 or when skipBlocks is enabled
  }
  getAxisLimit = function(axis, limit) {
    validate(limit == MIN || limit == MAX, subst(localize("Invalid argument \"%1\" passed to the machineSimulation function."), limit));
    var range = axis.getRange();
    if (range.isNonRange()) {
      var axisLetters = ["X", "Y", "Z"];
      var warningMessage = subst(localize("An attempt was made to move the \"%1\" axis to its MIN/MAX limits during machine simulation, but its range is set to \"unlimited\"." + EOL +
        "A limited range must be set for the \"%1\" axis in the machine definition, or these motions will not be shown in machine simulation."), axisLetters[axis.getCoordinate()]);
      warningOnce(warningMessage, WARNING_NON_RANGE[axis.getCoordinate()]);
      return undefined;
    }
    return limit == MIN ? range.minimum : range.maximum;
  };
  var x = (isNaN(parameters.x) && parameters.x) ? getAxisLimit(machineConfiguration.getAxisX(), parameters.x) : parameters.x;
  var y = (isNaN(parameters.y) && parameters.y) ? getAxisLimit(machineConfiguration.getAxisY(), parameters.y) : parameters.y;
  var z = (isNaN(parameters.z) && parameters.z) ? getAxisLimit(machineConfiguration.getAxisZ(), parameters.z) : parameters.z;
  var rotaryAxesErrorMessage = localize("Invalid argument for rotary axes passed to the machineSimulation function. Only numerical values are supported.");
  var a = (isNaN(parameters.a) && parameters.a) ? error(rotaryAxesErrorMessage) : parameters.a;
  var b = (isNaN(parameters.b) && parameters.b) ? error(rotaryAxesErrorMessage) : parameters.b;
  var c = (isNaN(parameters.c) && parameters.c) ? error(rotaryAxesErrorMessage) : parameters.c;
  var coordinates = parameters.coordinates;
  var eulerAngles = parameters.eulerAngles;
  var rotaryMode = parameters.rotaryMode;
  var feed = parameters.feed;
  if (feed === undefined && typeof gMotionModal !== "undefined") {
    feed = gMotionModal.getCurrent() !== 0;
  }
  var mode = parameters.mode;
  var performToolChange = mode == TOOLCHANGE;
  if (mode !== undefined && ![TCPON, TCPOFF, TWPON, TWPOFF, TOOLCHANGE].includes(mode)) {
    error(subst("Mode '%1' is not supported.", mode));
  }
  if (rotaryMode !== undefined && ![SHORTEST, PROGRAMMED].includes(rotaryMode)) {
    error(subst(localize("Rotary mode '%1' is not supported."), rotaryMode));
  }

  // mode takes precedence over TCP/TWP states
  var enableTCP = isTcpOn;
  var enableTWP = isTwpOn;
  if (mode === TCPON || mode === TCPOFF) {
    enableTCP = mode === TCPON;
  } else if (mode === TWPON || mode === TWPOFF) {
    enableTWP = mode === TWPON;
  } else {
    enableTCP = typeof state !== "undefined" && state.tcpIsActive;
    enableTWP = typeof state !== "undefined" && state.twpIsActive;
  }
  var disableTCP = !enableTCP;
  var disableTWP = !enableTWP;
  if (disableTWP) {
    simulation.setTWPModeOff();
    isTwpOn = false;
  }
  if (disableTCP) {
    simulation.setTCPModeOff();
    isTcpOn = false;
  }
  if (enableTCP) {
    simulation.setTCPModeOn();
    isTcpOn = true;
  }
  if (enableTWP) {
    if (settings.workPlaneMethod.eulerConvention == undefined) {
      simulation.setTWPModeAlignToCurrentPose();
    } else if (eulerAngles) {
      simulation.setTWPModeByEulerAngles(settings.workPlaneMethod.eulerConvention, eulerAngles.x, eulerAngles.y, eulerAngles.z);
    }
    isTwpOn = true;
  }

  if (debugSimulation) {
    writeln("  DEBUG" + JSON.stringify(parameters));
    writeln("  DEBUG" + JSON.stringify({isTwpOn:isTwpOn, isTcpOn:isTcpOn, feed:feed}));
  }

  if (x !== undefined || y !== undefined || z !== undefined || a !== undefined || b !== undefined || c !== undefined) {
    if (x !== undefined) {simulation.setTargetX(x);}
    if (y !== undefined) {simulation.setTargetY(y);}
    if (z !== undefined) {simulation.setTargetZ(z);}
    if (a !== undefined) {simulation.setTargetA(a);}
    if (b !== undefined) {simulation.setTargetB(b);}
    if (c !== undefined) {simulation.setTargetC(c);}

    if (feed != undefined && feed) {
      simulation.setMotionToLinear();
      simulation.setFeedrate(typeof feed == "number" ? feed : feedOutput.getCurrent() == 0 ? highFeedrate : feedOutput.getCurrent());
    } else {
      simulation.setMotionToRapid();
    }

    var supportsRotaryMode = rotaryMode !== undefined && revision >= 50338;
    var saveRotaryDirection = supportsRotaryMode ? simulation.getRotaryDirection() : undefined;
    if (supportsRotaryMode) {
      if (rotaryMode === SHORTEST) {
        simulation.setRotaryToGoShortestDirection();
      } else if (rotaryMode === PROGRAMMED) {
        simulation.setRotaryToGoProgrammedDirection();
      }
    }

    if (coordinates != undefined && coordinates == MACHINE) {
      simulation.moveToTargetInMachineCoords();
    } else {
      simulation.moveToTargetInWorkCoords();
    }

    if (supportsRotaryMode) {
      if (saveRotaryDirection === ROTARY_DIRECTION_AS_PROGRAMMED) {
        simulation.setRotaryToGoProgrammedDirection();
      } else {
        simulation.setRotaryToGoShortestDirection();
      }
    }
  }
  if (performToolChange) {
    simulation.performToolChangeCycle();
    simulation.moveToTargetInMachineCoords();
  }
}
// <<<<< INCLUDED FROM include_files/commonFunctions.cpi
// >>>>> INCLUDED FROM include_files/defineMachine.cpi
function defineMachine() {
  // At A0 the spindle is horizontal (+Z) and B rotates about Y. A carries B.
  if (receivedMachineConfiguration) {
    var a = machineConfiguration.getAxisU();
    var b = machineConfiguration.getAxisV();
    validate(a.isEnabled() && a.isTable() && a.getCoordinate() == 0 && isSameDirection(a.getAxis(), new Vector(1, 0, 0)) &&
      b.isEnabled() && b.isTable() && b.getCoordinate() == 1 && isSameDirection(b.getAxis(), new Vector(0, 1, 0)) &&
      !machineConfiguration.getAxisW().isEnabled() && isSameDirection(machineConfiguration.getSpindleAxis(), new Vector(0, 0, 1)),
      localize("Select a GROB G550 machine definition with a Z spindle and an A-about-X table carrying B-about-Y, or deselect the machine to use the built-in G550."));
    var aRange = a.getRange();
    validate(!a.isCyclic() && !aRange.isNonRange() && aRange.minimum >= toRad(-180.001) && aRange.maximum <= toRad(45.001),
      localize("The Fusion machine A-axis limits must be within the G550 programmed travel of -180 to +45 degrees."));
    validate(b.isCyclic(), localize("Set the G550 B axis to continuous rotation in the Fusion machine definition."));
    return; // retain the setup's calibrated offsets, limits and simulation model
  }

  var aAxis = createAxis({coordinate:0, table:true, axis:[1, 0, 0], range:[-180, 45], preference:-1, tcp:true, rapidFeed:toRad(9000), maximumFeed:toRad(9000)});
  // B rotates continuously. This range formats NC angles through each full turn.
  var bAxis = createAxis({coordinate:1, table:true, axis:[0, 1, 0], range:[0, 360], cyclic:true, tcp:true, rapidFeed:toRad(18000), maximumFeed:toRad(18000)});
  machineConfiguration = new MachineConfiguration(aAxis, bAxis);
  // GROB G550.mch machine coordinates: X and Z on the head, Y on the table.
  machineConfiguration.setAxisX(createAxis({actuator:"linear", coordinate:0, table:false, axis:[1, 0, 0], range:[toPreciseUnit(-400, MM), toPreciseUnit(400, MM)],
    rapidFeed:toPreciseUnit(65000, MM), maximumFeed:toPreciseUnit(65000, MM)}));
  machineConfiguration.setAxisY(createAxis({actuator:"linear", coordinate:1, table:true, axis:[0, 1, 0], range:[toPreciseUnit(-370, MM), toPreciseUnit(650, MM)],
    rapidFeed:toPreciseUnit(50000, MM), maximumFeed:toPreciseUnit(50000, MM)}));
  machineConfiguration.setAxisZ(createAxis({actuator:"linear", coordinate:2, table:false, axis:[0, 0, 1], range:[toPreciseUnit(85, MM), toPreciseUnit(1105, MM)],
    rapidFeed:toPreciseUnit(80000, MM), maximumFeed:toPreciseUnit(80000, MM)}));
  machineConfiguration.setMaximumSpindleSpeed(grobSpindleLimit);
  machineConfiguration.setVendor("GROB");
  machineConfiguration.setModel("G550");
  machineConfiguration.setMultiAxisFeedrate(FEED_FPM, 9999.99, INVERSE_MINUTES, 0.5, 1);
  setMachineConfiguration(machineConfiguration);
}
// <<<<< INCLUDED FROM include_files/defineMachine.cpi
// >>>>> INCLUDED FROM include_files/defineWorkPlane.cpi
validate(settings.workPlaneMethod, "Setting 'workPlaneMethod' is required but not defined.");
function defineWorkPlane(_section, _setWorkPlane, afterToolChange) {
  var abc;
  if (isPolarModeActive()) {
    abc = getCurrentDirection();
  } else if (_section.isMultiAxis()) {
    forceWorkPlane();
    cancelTransformation();
    abc = _section.getInitialToolAxisABC();
  } else {
    // PLANE AXIAL takes table angles. Rotate XY by the remaining in-plane twist.
    abc = getWorkPlaneMachineABC(_section, true);
  }
  if (_setWorkPlane) {
    if (_section.isMultiAxis() || isPolarModeActive()) {
      cancelWorkPlane();
      writeRetract(Z);
      positionABC(abc, true);
    } else {
      setWorkPlane(abc, false, afterToolChange);
    }
  }
  tcp.isSupportedByOperation = isTCPSupportedByOperation(_section);
  return abc;
}

function isTCPSupportedByOperation(_section) {
  return _section.isMultiAxis() && _section.getOptimizedTCPMode() == OPTIMIZE_NONE;
}
// <<<<< INCLUDED FROM include_files/defineWorkPlane.cpi
// >>>>> INCLUDED FROM include_files/getWorkPlaneMachineABC.cpi
validate(settings.machineAngles, "Setting 'machineAngles' is required but not defined.");
function getWorkPlaneMachineABC(_section, rotate) {
  var currentABC = isFirstSection() ? new Vector(0, 0, 0) : getCurrentABC();
  var attitude = _section.getProperty("indexedAttitude", "automatic");
  var controllingAxis = settings.machineAngles.controllingAxis;
  var preference = settings.machineAngles.type;
  if (attitude != "automatic") {
    validate(attitude == "conventional" || attitude == "overhead", subst(localize("Unknown indexed attitude '%1'."), attitude));
    // The solutions lie on opposite sides of A-90. Both can have negative A.
    var range = machineConfiguration.getAxisU().getRange();
    currentABC = new Vector(attitude == "overhead" ? range.minimum : range.maximum, currentABC.y, currentABC.z);
    controllingAxis = A;
    preference = PREFER_CLOSEST;
  }
  var forward = _section.workPlane.forward;
  if (!machineConfiguration.isDirectionSupported(forward)) {
    // For the G550 A-about-X table carrying B-about-Y, forward.y = -sin(A).
    var tilt = Math.asin(Math.max(-1, Math.min(1, -forward.y)));
    var otherTilt = Math.atan2(Math.sin(tilt), -Math.cos(tilt));
    var limits = machineConfiguration.getAxisU().getRange();
    error(subst(localize("Operation '%1': the requested tool direction requires A%2%3. Configured G550 A travel is %4 to %5 degrees."),
      _section.getParameter("operation-comment", _section.getId() + 1), abcFormat.format(tilt),
      abcFormat.areDifferent(tilt, otherTilt) ? " or A" + abcFormat.format(otherTilt) : "",
      abcFormat.format(limits.minimum), abcFormat.format(limits.maximum)));
    return new Vector(0, 0, 0);
  }
  var abc = _section.getABCByPreference(machineConfiguration, _section.workPlane, currentABC, controllingAxis, preference, settings.machineAngles.options);
  var directionMatches = isSameDirection(machineConfiguration.getDirection(abc), _section.workPlane.forward);
  if (attitude != "automatic") {
    var boundary = toRad(-90);
    var matches = !abcFormat.areDifferent(abc.x, boundary) || (attitude == "overhead" ? abc.x < boundary : abc.x > boundary);
    validate(matches && machineConfiguration.isABCSupported(abc) && directionMatches,
      subst(localize("Operation '%1' cannot reach the requested %2 indexed attitude within the configured G550 travel."),
        _section.getParameter("operation-comment", _section.getId() + 1), attitude));
  } else if (!directionMatches) {
    error(localize("Orientation not supported."));
  }
  if (rotate) {
    setRotation(machineConfiguration.getRemainingOrientation(abc, _section.workPlane));
  }
  return abc;
}
// <<<<< INCLUDED FROM include_files/getWorkPlaneMachineABC.cpi
// >>>>> INCLUDED FROM include_files/writeToolCall.cpi
function writeToolCall(tool) {
  var inspectionStop = !isFirstSection() && getProperty("optionalStop");
  if (inspectionStop) {
    setMachiningAuxiliaries(COOLANT_OFF, false);
  }
  writeRetract(Z); // present the outgoing tool before the inspection stop or tool call
  if (inspectionStop) {
    writeBlock(mFormat.format(1));
    forceCoolant = true;
  }
  forceSpindleSpeed = false;
  writeToolBlock(
    "TOOL CALL", getProperty("toolAsName") ? "\"" + (tool.description.toUpperCase()) + "\"" : tool.number,
    getSpindleAxisLetter(machineConfiguration.getSpindleAxis()),
    formatToolSpindleSpeed(tool, spindleSpeed)
  );
  writeBlock(mFormat.format(126)); // select shortest path for the cyclic B axis
  writeComment(tool.comment);
  var preloadTool = getProperty("toolAsName") ? getNextTool(tool.description != getFirstTool().description, "description") : getNextTool(tool.number != getFirstTool().number);
  if (getProperty("preloadTool") && preloadTool && !preloadTool.manualToolChange) {
    writeBlock("TOOL DEF", getProperty("toolAsName") ? "\"" + (preloadTool.description.toUpperCase()) + "\"" : preloadTool.number);
  }
  if (inspectionStop) {
    setMachiningAuxiliaries(COOLANT_OFF, true);
  }
  state.retractedZ = false; // the outgoing tool's clearance does not establish the incoming tool's position
  if (currentSection.isMultiAxis() || isPolarModeActive()) {
    writeRetract(Z);
    cancelWorkPlane(true); // start rotary positioning in an explicitly unrotated frame, including after block skip
  }
  forceWorkPlane(); // reissue the incoming indexed plane even when both tools use the same angles
  forceModals();
}
// <<<<< INCLUDED FROM include_files/writeToolCall.cpi
// >>>>> INCLUDED FROM include_files/startSpindle.cpi
function startSpindle(tool, insertToolCall) {
  if (tool.type != TOOL_PROBE) {
    var spindleSpeedIsRequired = insertToolCall || forceSpindleSpeed || isFirstSection() ||
      rpmFormat.areDifferent(spindleSpeed, sOutput.getCurrent()) ||
      (tool.clockwise != adjacentOperation(-1).getTool().clockwise);

    writeStartBlocks(spindleSpeedIsRequired, function () {
      if (spindleSpeedIsRequired || operationNeedsSafeStart) {
        onCommand(COMMAND_START_SPINDLE);
      }
    });
  }
}
// <<<<< INCLUDED FROM include_files/startSpindle.cpi
// >>>>> INCLUDED FROM include_files/parametricFeeds.cpi
properties.useParametricFeed = {
  title      : "Parametric feed",
  description: "Specifies that the feedrates should be output using parameters.",
  group      : "preferences",
  type       : "boolean",
  value      : false,
  scope      : "post"
};
var activeMovements;
var currentFeedId;
validate(settings.parametricFeeds, "Setting 'parametricFeeds' is required but not defined.");
function initializeParametricFeeds(insertToolCall) {
  if (getProperty("useParametricFeed") && getParameter("operation-strategy") != "drill" && !currentSection.hasAnyCycle()) {
    if (!insertToolCall && activeMovements && (getCurrentSectionId() > 0) &&
      ((adjacentOperation(-1).getPatternId() == currentSection.getPatternId()) && (currentSection.getPatternId() != 0))) {
      return; // use the current feeds
    }
  } else {
    activeMovements = undefined;
    return;
  }

  activeMovements = new Array();
  var movements = currentSection.getMovements();

  var id = 0;
  var activeFeeds = new Array();
  if (hasParameter("operation:tool_feedCutting")) {
    if (movements & ((1 << MOVEMENT_CUTTING) | (1 << MOVEMENT_LINK_TRANSITION) | (1 << MOVEMENT_EXTENDED))) {
      var feedContext = new FeedContext(id, localize("Cutting"), getParameter("operation:tool_feedCutting"));
      activeFeeds.push(feedContext);
      activeMovements[MOVEMENT_CUTTING] = feedContext;
      if (!hasParameter("operation:tool_feedTransition")) {
        activeMovements[MOVEMENT_LINK_TRANSITION] = feedContext;
      }
      activeMovements[MOVEMENT_EXTENDED] = feedContext;
    }
    ++id;
    if (movements & (1 << MOVEMENT_PREDRILL)) {
      feedContext = new FeedContext(id, localize("Predrilling"), getParameter("operation:tool_feedCutting"));
      activeMovements[MOVEMENT_PREDRILL] = feedContext;
      activeFeeds.push(feedContext);
    }
    ++id;
  }
  if (hasParameter("operation:finishFeedrate")) {
    if (movements & (1 << MOVEMENT_FINISH_CUTTING)) {
      var feedContext = new FeedContext(id, localize("Finish"), getParameter("operation:finishFeedrate"));
      activeFeeds.push(feedContext);
      activeMovements[MOVEMENT_FINISH_CUTTING] = feedContext;
    }
    ++id;
  } else if (hasParameter("operation:tool_feedCutting")) {
    if (movements & (1 << MOVEMENT_FINISH_CUTTING)) {
      var feedContext = new FeedContext(id, localize("Finish"), getParameter("operation:tool_feedCutting"));
      activeFeeds.push(feedContext);
      activeMovements[MOVEMENT_FINISH_CUTTING] = feedContext;
    }
    ++id;
  }
  if (hasParameter("operation:tool_feedEntry")) {
    if (movements & (1 << MOVEMENT_LEAD_IN)) {
      var feedContext = new FeedContext(id, localize("Entry"), getParameter("operation:tool_feedEntry"));
      activeFeeds.push(feedContext);
      activeMovements[MOVEMENT_LEAD_IN] = feedContext;
    }
    ++id;
  }
  if (hasParameter("operation:tool_feedExit")) {
    if (movements & (1 << MOVEMENT_LEAD_OUT)) {
      var feedContext = new FeedContext(id, localize("Exit"), getParameter("operation:tool_feedExit"));
      activeFeeds.push(feedContext);
      activeMovements[MOVEMENT_LEAD_OUT] = feedContext;
    }
    ++id;
  }
  if (hasParameter("operation:noEngagementFeedrate")) {
    if (movements & (1 << MOVEMENT_LINK_DIRECT)) {
      var feedContext = new FeedContext(id, localize("Direct"), getParameter("operation:noEngagementFeedrate"));
      activeFeeds.push(feedContext);
      activeMovements[MOVEMENT_LINK_DIRECT] = feedContext;
    }
    ++id;
  } else if (hasParameter("operation:tool_feedCutting") &&
             hasParameter("operation:tool_feedEntry") &&
             hasParameter("operation:tool_feedExit")) {
    if (movements & (1 << MOVEMENT_LINK_DIRECT)) {
      var feedContext = new FeedContext(id, localize("Direct"), Math.max(getParameter("operation:tool_feedCutting"), getParameter("operation:tool_feedEntry"), getParameter("operation:tool_feedExit")));
      activeFeeds.push(feedContext);
      activeMovements[MOVEMENT_LINK_DIRECT] = feedContext;
    }
    ++id;
  }
  if (hasParameter("operation:reducedFeedrate")) {
    if (movements & (1 << MOVEMENT_REDUCED)) {
      var feedContext = new FeedContext(id, localize("Reduced"), getParameter("operation:reducedFeedrate"));
      activeFeeds.push(feedContext);
      activeMovements[MOVEMENT_REDUCED] = feedContext;
    }
    ++id;
  }
  if (hasParameter("operation:tool_feedRamp")) {
    if (movements & ((1 << MOVEMENT_RAMP) | (1 << MOVEMENT_RAMP_HELIX) | (1 << MOVEMENT_RAMP_PROFILE) | (1 << MOVEMENT_RAMP_ZIG_ZAG))) {
      var feedContext = new FeedContext(id, localize("Ramping"), getParameter("operation:tool_feedRamp"));
      activeFeeds.push(feedContext);
      activeMovements[MOVEMENT_RAMP] = feedContext;
      activeMovements[MOVEMENT_RAMP_HELIX] = feedContext;
      activeMovements[MOVEMENT_RAMP_PROFILE] = feedContext;
      activeMovements[MOVEMENT_RAMP_ZIG_ZAG] = feedContext;
    }
    ++id;
  }
  if (hasParameter("operation:tool_feedPlunge")) {
    if (movements & (1 << MOVEMENT_PLUNGE)) {
      var feedContext = new FeedContext(id, localize("Plunge"), getParameter("operation:tool_feedPlunge"));
      activeFeeds.push(feedContext);
      activeMovements[MOVEMENT_PLUNGE] = feedContext;
    }
    ++id;
  }
  if (true) { // high feed
    if ((movements & (1 << MOVEMENT_HIGH_FEED)) || (highFeedMapping != HIGH_FEED_NO_MAPPING)) {
      var feed;
      if (hasParameter("operation:highFeedrateMode") && getParameter("operation:highFeedrateMode") != "disabled") {
        feed = getParameter("operation:highFeedrate");
      } else {
        feed = this.highFeedrate;
      }
      var feedContext = new FeedContext(id, localize("High Feed"), feed);
      activeFeeds.push(feedContext);
      activeMovements[MOVEMENT_HIGH_FEED] = feedContext;
      activeMovements[MOVEMENT_RAPID] = feedContext;
    }
    ++id;
  }
  if (hasParameter("operation:tool_feedTransition")) {
    if (movements & (1 << MOVEMENT_LINK_TRANSITION)) {
      var feedContext = new FeedContext(id, localize("Transition"), getParameter("operation:tool_feedTransition"));
      activeFeeds.push(feedContext);
      activeMovements[MOVEMENT_LINK_TRANSITION] = feedContext;
    }
    ++id;
  }

  for (var i = 0; i < activeFeeds.length; ++i) {
    var feedContext = activeFeeds[i];
    var feedDescription = typeof formatComment == "function" ? formatComment(feedContext.description) : feedContext.description;
    writeBlock(settings.parametricFeeds.feedAssignmentVariable + (settings.parametricFeeds.firstFeedParameter + feedContext.id) + "=" + feedFormat.format(feedContext.feed) + SP + feedDescription);
  }
}

function FeedContext(id, description, feed) {
  this.id = id;
  this.description = description;
  this.feed = feed;
}
// <<<<< INCLUDED FROM include_files/parametricFeeds.cpi
// >>>>> INCLUDED FROM include_files/coolant.cpi
var currentCoolantMode = COOLANT_OFF;
var coolantOff = undefined;
var isOptionalCoolant = false;
var forceCoolant = false;

var conveyorModes = [];
var conveyorBlock; // last conveyor command emitted, including its interval settings
var programRunsConveyor = false;
function setOperationConveyor(force) {
  var mode = conveyorModes[currentSection.getId()];
  if (mode == "manual") {
    conveyorBlock = undefined;
    return;
  }
  var block = "M50";
  if (mode != "off") {
    validate(mode == "on" || mode == "timed", subst(localize("Unknown chip conveyor mode '%1'."), mode));
    var onTime = properties.chipConveyorOnTime.value;
    var offTime = 0; // Cycle 329 with Q1509=0 selects continuous operation
    if (mode == "timed") {
      onTime = Number(currentSection.getProperty("chipConveyorOnTime", properties.chipConveyorOnTime.value));
      offTime = Number(currentSection.getProperty("chipConveyorOffTime", properties.chipConveyorOffTime.value));
      validate(onTime >= 5 && onTime <= 1000 && Math.floor(onTime) == onTime &&
        offTime >= 5 && offTime <= 1000 && Math.floor(offTime) == offTime,
        subst(localize("Chip conveyor on and off times must each be 5 to 1000 whole seconds in operation '%1'."),
          currentSection.getParameter("operation-comment", currentSection.getId() + 1)));
    }
    block = ["CYCL DEF 329 Spaenefoerderer", formatQword("Q1508", onTime, "RUN TIME (S)"),
      formatQword("Q1509", offTime, "PAUSE TIME (S)")].join(EOL_);
    programRunsConveyor = true;
  }
  if (force || block != conveyorBlock) {
    writeBlock(block);
    conveyorBlock = block;
  }
}

// GROB cycle 330 is effective at definition. Q1540=0 restores tool-table P3.
function formatThroughToolPressure(bar, switchOn) {
  return ["CYCL DEF 330 M7 Druckaenderung", formatQword("Q1540", bar, "COOLANT PRESSURE (BAR)"),
    formatQword("Q1541", switchOn, "SWITCH ON M7")].join(EOL_);
}

var sectionPressures = [];
var activeThroughToolBar; // zero selects tool-table P3

function isValidCoolantPressure(bar) {
  return bar >= 4 && bar <= 38 && bar == Math.floor(bar);
}

function initializeCoolantPressures() {
  var floodDefault = getProperty("externalFloodPressure") == "high" ? 17 : 8;
  var postSource = String(getProperty("useThroughToolPressure"));
  validate(postSource == "false" || postSource == "true", subst(localize("Unknown post through-tool pressure source '%1'."), postSource));
  var barDefault = postSource == "true" ? getProperty("throughToolPressure") : 0;
  validate(postSource == "false" || isValidCoolantPressure(barDefault), localize("Through-tool pressure must be a whole number from 4 to 38 bar."));
  applyCoolantPressure({flood:floodDefault, bar:barDefault});
  // Read each section before an active operation can supply its own fallback values.
  for (var i = 0; i < getNumberOfSections(); ++i) {
    var section = getSection(i);
    var flood = section.getProperty("operationFloodPressure", "default");
    var source = section.getProperty("operationThroughToolPressure", properties.operationThroughToolPressure.value);
    validate(flood == "default" || flood == "low" || flood == "high", subst(localize("Unknown external flood pressure '%1'."), flood));
    validate(source == "default" || source == "toolTable" || source == "value", subst(localize("Unknown through-tool pressure source '%1'."), source));
    var bar = source == "toolTable" ? 0 : barDefault;
    if (source == "value") {
      bar = Number(section.getProperty("operationThroughToolBar", properties.operationThroughToolBar.value));
      validate(isValidCoolantPressure(bar), subst(localize("Through-tool pressure must be a whole number from 4 to 38 bar in operation '%1'."),
        section.getParameter("operation-comment", section.getId() + 1)));
    }
    sectionPressures[section.getId()] = {flood:flood == "default" ? floodDefault : (flood == "high" ? 17 : 8), bar:bar};
  }
}

function applyCoolantPressure(pressure) {
  if (externalFloodCoolant.on == pressure.flood && activeThroughToolBar == pressure.bar) {
    return;
  }
  // Shut down with the outgoing codes before replacing them. M9 alone leaves a Cycle 330 override latched.
  if ((currentCoolantMode == COOLANT_FLOOD && externalFloodCoolant.on != pressure.flood) ||
      ((currentCoolantMode == COOLANT_THROUGH_TOOL || currentCoolantMode == COOLANT_FLOOD_THROUGH_TOOL) && activeThroughToolBar != pressure.bar)) {
    setCoolant(COOLANT_OFF);
  }
  externalFloodCoolant.on = pressure.flood;
  activeThroughToolBar = pressure.bar;
  throughToolCoolant.on = pressure.bar ? formatThroughToolPressure(pressure.bar, 1) : 7;
  throughToolCoolant.off = pressure.bar ? [formatThroughToolPressure(0, 0), 9] : 9;
  floodThroughToolCoolant.on = [17, throughToolCoolant.on];
  floodThroughToolCoolant.off = throughToolCoolant.off;
}

var washdownModes = [];
var activeWashdownMode;
var hasWashdownOverrides = false;

var programExtractionCode;
var activeExtractionCode;
var extractionTiming;
var sectionExtractionCodes = [];

function extractionCode(level) {
  switch (level) {
  case "off": return 40;
  case "30":  return 41;
  case "100": return 42;
  }
  error(subst(localize("Unknown enclosure extraction level '%1'."), level));
}

function initializeExtraction() {
  var level = String(getProperty("extractionMode"));
  extractionTiming = String(getProperty("extractionTiming"));
  // Older NC programs stored timing here and selected the level with a checkbox.
  if (automaticAuxiliaryModes.some(function(mode) { return mode.id == level; })) {
    if (level != "false") {
      extractionTiming = level;
    }
    level = level == "false" ? "off" : (String(getProperty("fullExtraction")) == "true" ? "100" : "30");
  }
  validate(properties.extractionTiming.values.some(function(mode) { return mode.id == extractionTiming; }),
    subst(localize("Unknown extraction timing '%1'."), extractionTiming));
  programExtractionCode = extractionCode(level);
  for (var i = 0; i < getNumberOfSections(); ++i) {
    var section = getSection(i);
    var choice = section.getProperty("operationExtraction", "default");
    sectionExtractionCodes[section.getId()] = choice == "default" ? programExtractionCode : extractionCode(choice);
  }
  // An optional first operation must start its extractor inside its own NC blocks.
  activeExtractionCode = getNumberOfSections() && !getSection(0).isOptional() ? sectionExtractionCodes[getSection(0).getId()] : 40;
}

function initializeWashdownModes() {
  var programMode = String(getProperty("useWorkAreaFlushing"));
  for (var i = 0; i < getNumberOfSections(); ++i) {
    var section = getSection(i);
    var mode = String(section.getProperty("operationWashdown", "default"));
    validate(properties.operationWashdown.values.some(function(option) { return option.id == mode; }),
      subst(localize("Unknown work-area washdown mode '%1'."), mode));
    washdownModes[section.getId()] = mode == "default" ? programMode : mode;
    hasWashdownOverrides = hasWashdownOverrides || washdownModes[section.getId()] != programMode;
  }
  // A skipped first operation must not start its washdown in the mandatory program header.
  activeWashdownMode = programMode;
  if (getNumberOfSections()) {
    var first = getSection(0);
    activeWashdownMode = hasWashdownOverrides && first.isOptional() ? "false" : washdownModes[first.getId()];
  }
}

function auxiliaryFollowsCoolant(mode, coolant) {
  if (mode != "true" && mode != "highPressure") {
    return false;
  }
  return coolant == COOLANT_THROUGH_TOOL || coolant == COOLANT_FLOOD_THROUGH_TOOL ||
    (coolant == COOLANT_FLOOD && (mode == "true" || externalFloodCoolant.on == 17));
}

function coolantNeedsAuxiliaries(coolant) {
  if (tool.type == TOOL_PROBE || !getProperty("useCoolant", true)) {
    return false;
  }
  return (activeExtractionCode != 40 && auxiliaryFollowsCoolant(extractionTiming, coolant)) || auxiliaryFollowsCoolant(activeWashdownMode, coolant);
}

function setMachiningAuxiliary(property, mode, onCode, offCode, coolant, running, force) {
  if (mode == "false") {
    state[property] = undefined; // the operator can change the output in manual mode
    return;
  }
  var code = running && (mode == "running" || auxiliaryFollowsCoolant(mode, coolant)) ? onCode : offCode;
  if (force || state[property] !== code) {
    writeBlock(mFormat.format(code));
    state[property] = code;
  }
}

function setWashdown(coolant, running, force) {
  setMachiningAuxiliary("useWorkAreaFlushing", activeWashdownMode, 52, 53, coolant, running, force);
}

function setExtraction(coolant, running, force) {
  setMachiningAuxiliary("extractionMode", extractionTiming, activeExtractionCode, 40, coolant, running, force);
}

function setMachiningAuxiliaries(coolant, running, force) {
  setExtraction(coolant, running, force);
  setWashdown(coolant, running, force);
}

// Error handlers may be entered from any section, regardless of the final posted state.
function writeAuxiliariesOff() {
  setMachiningAuxiliaries(COOLANT_OFF, false, true);
  if (activeWashdownMode == "false" && washdownModes.some(function(mode) { return mode != "false"; })) {
    writeBlock(mFormat.format(53)); // the jump may originate in an earlier managed operation
  }
  if (programRunsConveyor) {
    writeBlock(mFormat.format(50));
  }
}

function setCoolant(coolant) {
  var coolantCodes = getCoolantCodes(coolant);
  if (Array.isArray(coolantCodes)) {
    writeStartBlocks(!isOptionalCoolant, function () {
      if (settings.coolant.singleLineCoolant) {
        writeBlock(coolantCodes.join(getWordSeparator()));
      } else {
        for (var c in coolantCodes) {
          writeBlock(coolantCodes[c]);
        }
      }
      setMachiningAuxiliaries(currentCoolantMode, true);
    });
    return undefined;
  }
  return coolantCodes;
}

function getCoolantCodes(coolant, format) {
  if (!getProperty("useCoolant", true)) {
    return undefined; // coolant output is disabled by property if it exists
  }
  isOptionalCoolant = false;
  if (typeof operationNeedsSafeStart == "undefined") {
    operationNeedsSafeStart = false;
  }
  var multipleCoolantBlocks = new Array(); // create a formatted array to be passed into the outputted line
  var coolants = settings.coolant.coolants;
  if (!coolants) {
    error(localize("Coolants have not been defined."));
  }
  if (tool.type && tool.type == TOOL_PROBE) { // avoid coolant output for probing
    coolant = COOLANT_OFF;
  }
  if (coolant == currentCoolantMode) {
    if (operationNeedsSafeStart && coolant != COOLANT_OFF) {
      isOptionalCoolant = true;
    } else if (!forceCoolant || coolant == COOLANT_OFF) {
      return undefined; // coolant is already active
    }
  }
  if ((coolant != COOLANT_OFF) && (currentCoolantMode != COOLANT_OFF) && (coolantOff != undefined) && !forceCoolant && !isOptionalCoolant) {
    if (Array.isArray(coolantOff)) {
      for (var i in coolantOff) {
        multipleCoolantBlocks.push(coolantOff[i]);
      }
    } else {
      multipleCoolantBlocks.push(coolantOff);
    }
  }
  forceCoolant = false;

  var m;
  var coolantCodes = {};
  for (var c in coolants) { // find required coolant codes into the coolants array
    if (coolants[c].id == coolant) {
      coolantCodes.on = coolants[c].on;
      if (coolants[c].off != undefined) {
        coolantCodes.off = coolants[c].off;
        break;
      } else {
        for (var i in coolants) {
          if (coolants[i].id == COOLANT_OFF) {
            coolantCodes.off = coolants[i].off;
            break;
          }
        }
      }
    }
  }
  if (coolant == COOLANT_OFF) {
    m = !coolantOff ? coolantCodes.off : coolantOff; // use the default coolant off command when an 'off' value is not specified
  } else {
    coolantOff = coolantCodes.off;
    m = coolantCodes.on;
  }

  if (!m) {
    error(subst(localize("Unsupported G550 coolant mode: %1. Select flood, through-tool, flood and through-tool, air, air through-tool or off."), getCoolantName(coolant)));
  } else {
    if (Array.isArray(m)) {
      for (var i in m) {
        multipleCoolantBlocks.push(m[i]);
      }
    } else {
      multipleCoolantBlocks.push(m);
    }
    currentCoolantMode = coolant;
    for (var i in multipleCoolantBlocks) {
      if (typeof multipleCoolantBlocks[i] == "number") {
        multipleCoolantBlocks[i] = mFormat.format(multipleCoolantBlocks[i]);
      }
    }
    if (format == undefined || format) {
      return multipleCoolantBlocks; // return the single formatted coolant value
    } else {
      return m; // return unformatted coolant value
    }
  }
  return undefined;
}
// <<<<< INCLUDED FROM include_files/coolant.cpi
// >>>>> INCLUDED FROM include_files/writeProgramHeader.cpi
properties.writeMachine = {
  title      : "Write machine",
  description: "Add machine details, coolant, extraction and washdown settings to the NC header.",
  group      : "formats",
  type       : "boolean",
  value      : false,
  scope      : "post"
};
properties.writeTools = {
  title      : "Write tool list",
  description: "Output a tool list in the header of the program.",
  group      : "formats",
  type       : "boolean",
  value      : true,
  scope      : "post"
};
function writeHeaderMachineDetails() {
  if (!getProperty("writeMachine")) {
    return;
  }
  var vendor = machineConfiguration.getVendor();
  var model = machineConfiguration.getModel();
  var mDescription = machineConfiguration.getDescription();
  writeSeparator();
  writeComment(localize("Machine"));
  if (vendor) {
    writeComment("  " + localize("vendor") + ": " + vendor);
  }
  if (model) {
    writeComment("  " + localize("model") + ": " + model);
  }
  if (mDescription) {
    writeComment("  " + localize("description") + ": " + mDescription);
  }
  writeComment("  External flood:    " + (externalFloodCoolant.on == 17 ? "high (M17)" : "low (M8)"));
  writeComment("  Through-tool:      " + (activeThroughToolBar ? activeThroughToolBar + " bar override" : "tool-table P3"));
  if (sectionPressures.some(function(p) { return p.flood != externalFloodCoolant.on || p.bar != activeThroughToolBar; })) {
    writeComment("Individual operations override the pressure defaults above.");
  }
  var modes = {"false":"manual", highPressure:"high pressure", "true":"any liquid coolant", running:"program running"};
  writeComment("  Extraction:        " + {40:"off", 41:"30% (M41)", 42:"100% (M42)"}[programExtractionCode] + " / Timing: " + modes[extractionTiming]);
  if (sectionExtractionCodes.some(function(code) { return code != programExtractionCode; })) {
    writeComment("Individual operations override the extraction level above.");
  }
  writeComment("  Washdown:          " + modes[getProperty("useWorkAreaFlushing")]);
  if (hasWashdownOverrides) {
    writeComment("Individual operations override the washdown setting above.");
  }
}

function writeHeaderToolList() {
  if (!getProperty("writeTools")) {
    return;
  }
  var zRanges = {};
  if (is3D()) {
    var numberOfSections = getNumberOfSections();
    for (var i = 0; i < numberOfSections; ++i) {
      var section = getSection(i);
      var zRange = section.getGlobalZRange();
      var tool = section.getTool();
      if (zRanges[tool.number]) {
        zRanges[tool.number].expandToRange(zRange);
      } else {
        zRanges[tool.number] = zRange;
      }
    }
  }
  var tools = getToolTable();
  if (tools.getNumberOfTools() > 0) {
    writeSeparator();
    writeComment(localize("Tools"));
    for (var i = 0; i < tools.getNumberOfTools(); ++i) {
      var tool = tools.getTool(i);
      var comment = (getProperty("toolAsName") ? "\"" + tool.description.toUpperCase() + "\"" : "#" + toolFormat.format(tool.number)) +
        " D=" + toolDimensionFormat.format(tool.diameter);
      if (tool.cornerRadius > 0) {
        comment += " " + localize("CR") + "=" + toolDimensionFormat.format(tool.cornerRadius);
      }
      if ((tool.taperAngle > 0) && (tool.taperAngle < Math.PI)) {
        comment += " " + localize("TAPER") + "=" + taperFormat.format(tool.taperAngle) + localize("deg");
      }
      if (zRanges[tool.number]) {
        comment += " - " + localize("ZMIN") + "=" + xyzFormat.format(zRanges[tool.number].getMinimum());
        comment += " - " + localize("ZMAX") + "=" + xyzFormat.format(zRanges[tool.number].getMaximum());
      }
      comment += " - " + getToolTypeName(tool.type);
      writeComment("  " + comment);
      if (tool.comment) {
        writeComment("    " + tool.comment);
      }
      if (tool.vendor) {
        writeComment("    " + tool.vendor);
      }
      if (tool.productId) {
        writeComment("    " + tool.productId);
      }
    }
  }
}
// <<<<< INCLUDED FROM include_files/writeProgramHeader.cpi
var incPrefix = ["IX", "IY", "IZ", "IA", "IB", "IC"];
var absPrefix = ["X", "Y", "Z", "A", "B", "C"];
// >>>>> INCLUDED FROM include_files/subprograms.cpi
properties.useSubroutines = {
  title      : "Use subroutines",
  description: "Select your desired subroutine option. 'All Operations' creates subroutines per each operation, 'Cycles' creates subroutines for cycle operations on same holes, and 'Patterns' creates subroutines for patterned operations.",
  group      : "preferences",
  type       : "enum",
  values     : [
    {title:"No", id:"none"},
    {title:"All Operations", id:"allOperations"},
    {title:"All Operations & Patterns", id:"allPatterns"},
    {title:"Cycles", id:"cycles"},
    {title:"Operations, Patterns, Cycles", id:"all"},
    {title:"Patterns", id:"patterns"}
  ],
  value: "none",
  order: 11,
  scope: "post"
};
properties.useFilesForSubprograms = {
  title      : "Use files for subroutines",
  description: "If enabled, subroutines will be saved as individual files.",
  group      : "preferences",
  type       : "boolean",
  value      : false,
  order      : 12,
  scope      : "post"
};

var NONE = 0x0000;
var PATTERNS = 0x0001;
var CYCLES = 0x0010;
var ALLOPERATIONS = 0x0100;
var subroutineBitmasks = {
  none         : NONE,
  patterns     : PATTERNS,
  cycles       : CYCLES,
  allOperations: ALLOPERATIONS,
  allPatterns  : PATTERNS + ALLOPERATIONS,
  all          : PATTERNS + CYCLES + ALLOPERATIONS
};

var SUB_UNKNOWN = 0;
var SUB_PATTERN = 1;
var SUB_CYCLE = 2;

// collected state below, do not edit
validate(settings.subprograms, "Setting 'subprograms' is required but not defined.");
var subprogramState = {
  subprograms            : [],          // Redirection buffer
  newSubprogram          : false,       // Indicate if the current subprogram is new to definedSubprograms
  currentSubprogram      : 0,           // The current subprogram number
  lastSubprogram         : undefined,   // The last subprogram number
  definedSubprograms     : new Array(), // A collection of pattern and cycle subprograms
  saveShowSequenceNumbers: "",          // Used to store pre-condition of "showSequenceNumbers"
  cycleSubprogramIsActive: false,       // Indicate if it's handling a cycle subprogram
  patternIsActive        : false,       // Indicate if it's handling a pattern subprogram
  incrementalSubprogram  : false,       // Indicate if the current subprogram needs to go incremental mode
  incrementalMode        : false,       // Indicate if incremental mode is on
  mainProgramNumber      : undefined    // The main program number
};

function subprogramResolveSetting(_setting, _val, _comment) {
  if (typeof _setting == "string") {
    return formatWords(_setting.toString().replace("%currentSubprogram", subprogramState.currentSubprogram), (_comment ? formatComment(_comment) : ""));
  } else {
    return formatWords(_setting + (_val ? settings.subprograms.format.format(_val) : ""), (_comment ? formatComment(_comment) : ""));
  }
}

/**
 * Start to redirect buffer to subprogram.
 * @param {Vector} initialPosition Initial position
 * @param {Vector} abc Machine axis angles
 * @param {boolean} incremental If the subprogram needs to go incremental mode
 */
function subprogramStart(initialPosition, abc, incremental) {
  var comment = getParameter("operation-comment", "");
  var startBlock;
  if (getProperty("useFilesForSubprograms")) {
    var _fileName = subprogramState.currentSubprogram;
    var subprogramExtension = extension;
    if (settings.subprograms.files) {
      if (settings.subprograms.files.prefix != undefined) {
        _fileName = subprogramResolveSetting(settings.subprograms.files.prefix, subprogramState.currentSubprogram);
      }
      if (settings.subprograms.files.extension) {
        subprogramExtension = settings.subprograms.files.extension;
      }
    }
    var path = FileSystem.getCombinedPath(FileSystem.getFolderPath(getOutputPath()), _fileName + "." + subprogramExtension);
    redirectToFile(path);
    startBlock = subprogramResolveSetting(settings.subprograms.startBlock.files, subprogramState.currentSubprogram, comment);
  } else {
    redirectToBuffer();
    startBlock = subprogramResolveSetting(settings.subprograms.startBlock.embedded, subprogramState.currentSubprogram, comment);
  }
  writeln(startBlock);

  subprogramState.saveShowSequenceNumbers = getProperty("showSequenceNumbers", undefined);
  if (subprogramState.saveShowSequenceNumbers != undefined) {
    setProperty("showSequenceNumbers", "false");
  }
  if (incremental) {
    setAbsIncMode(true, initialPosition, abc);
  }
  if (typeof gPlaneModal != "undefined" && typeof gMotionModal != "undefined") {
    forceModals(gPlaneModal, gMotionModal);
  }
}

/** Output the command for calling a subprogram by its subprogram number. */
function subprogramCall() {
  var callBlock;
  if (getProperty("useFilesForSubprograms")) {
    callBlock = subprogramResolveSetting(settings.subprograms.callBlock.files, subprogramState.currentSubprogram);
  } else {
    callBlock = subprogramResolveSetting(settings.subprograms.callBlock.embedded, subprogramState.currentSubprogram);
  }
  writeBlock(callBlock); // call subprogram
}

/** End of subprogram and close redirection. */
function subprogramEnd() {
  if (isRedirecting()) {
    if (subprogramState.newSubprogram) {
      var finalPosition = getFramePosition(currentSection.getFinalPosition());
      var abc;
      if (currentSection.isMultiAxis() && machineConfiguration.isMultiAxisConfiguration()) {
        abc = currentSection.getFinalToolAxisABC();
      } else {
        abc = getCurrentDirection();
      }
      setAbsIncMode(false, finalPosition, abc);
      if (!getProperty("useFilesForSubprograms")) {
        var endBlockEmbedded = subprogramResolveSetting(settings.subprograms.endBlock.embedded);
        writeln(endBlockEmbedded);
        writeln("");
        subprogramState.subprograms += getRedirectionBuffer();
      }
    }
    if (getProperty("useFilesForSubprograms")) {
      var endBlockFiles = subprogramResolveSetting(settings.subprograms.endBlock.files);
      writeln(endBlockFiles);
    }
    forceAny();
    subprogramState.newSubprogram = false;
    subprogramState.cycleSubprogramIsActive = false;
    if (subprogramState.saveShowSequenceNumbers != undefined) {
      setProperty("showSequenceNumbers", subprogramState.saveShowSequenceNumbers);
    }
    closeRedirection();
  }
}

/** Returns true if the spatial vectors are significantly different. */
function areSpatialVectorsDifferent(_vector1, _vector2) {
  return (xyzFormat.getResultingValue(_vector1.x) != xyzFormat.getResultingValue(_vector2.x)) ||
    (xyzFormat.getResultingValue(_vector1.y) != xyzFormat.getResultingValue(_vector2.y)) ||
    (xyzFormat.getResultingValue(_vector1.z) != xyzFormat.getResultingValue(_vector2.z));
}

/** Returns true if the spatial boxes are a pure translation. */
function areSpatialBoxesTranslated(_box1, _box2) {
  return !areSpatialVectorsDifferent(Vector.diff(_box1[1], _box1[0]), Vector.diff(_box2[1], _box2[0])) &&
    !areSpatialVectorsDifferent(Vector.diff(_box2[0], _box1[0]), Vector.diff(_box2[1], _box1[1]));
}

/** Returns true if the spatial boxes are same. */
function areSpatialBoxesSame(_box1, _box2) {
  return !areSpatialVectorsDifferent(_box1[0], _box2[0]) && !areSpatialVectorsDifferent(_box1[1], _box2[1]);
}

/**
 * Search defined pattern subprogram by the given id.
 * @param {number} subprogramId Subprogram Id
 * @returns {Object} Returns defined subprogram if found, otherwise returns undefined
 */
function getDefinedPatternSubprogram(subprogramId) {
  for (var i = 0; i < subprogramState.definedSubprograms.length; ++i) {
    if ((SUB_PATTERN == subprogramState.definedSubprograms[i].type) && (subprogramId == subprogramState.definedSubprograms[i].id) &&
        matchesSubprogramSettings(subprogramState.definedSubprograms[i])) {
      return subprogramState.definedSubprograms[i];
    }
  }
  return undefined;
}

/**
 * Search defined cycle subprogram pattern by the given id, initialPosition, finalPosition.
 * @param {number} subprogramId Subprogram Id
 * @param {Vector} initialPosition Initial position of the cycle
 * @param {Vector} finalPosition Final position of the cycle
 * @returns {Object} Returns defined subprogram if found, otherwise returns undefined
 */
function getDefinedCycleSubprogram(subprogramId, initialPosition, finalPosition) {
  for (var i = 0; i < subprogramState.definedSubprograms.length; ++i) {
    if ((SUB_CYCLE == subprogramState.definedSubprograms[i].type) && (subprogramId == subprogramState.definedSubprograms[i].id) &&
        matchesSubprogramSettings(subprogramState.definedSubprograms[i]) &&
        !areSpatialVectorsDifferent(initialPosition, subprogramState.definedSubprograms[i].initialPosition) &&
        !areSpatialVectorsDifferent(finalPosition, subprogramState.definedSubprograms[i].finalPosition)) {
      return subprogramState.definedSubprograms[i];
    }
  }
  return undefined;
}

/**
 * Creates and returns new defined subprogram
 * @param {Section} section The section to create subprogram
 * @param {number} subprogramId Subprogram Id
 * @param {number} subprogramType Subprogram type, can be SUB_UNKNOWN, SUB_PATTERN or SUB_CYCLE
 * @param {Vector} initialPosition Initial position
 * @param {Vector} finalPosition Final position
 * @returns {Object} Returns new defined subprogram
 */
function defineNewSubprogram(section, subprogramId, subprogramType, initialPosition, finalPosition) {
  // determine if this is valid for creating a subprogram
  var isValid = subprogramIsValid(section, subprogramId, subprogramType);
  var subprogram = isValid ? subprogram = ++subprogramState.lastSubprogram : undefined;
  subprogramState.definedSubprograms.push({
    type           : subprogramType,
    id             : subprogramId,
    attitude       : section.getProperty("indexedAttitude", "automatic"),
    pressure       : sectionPressures[section.getId()],
    washdown       : washdownModes[section.getId()],
    extraction     : sectionExtractionCodes[section.getId()],
    subProgram     : subprogram,
    isValid        : isValid,
    initialPosition: initialPosition,
    finalPosition  : finalPosition
  });
  return subprogramState.definedSubprograms[subprogramState.definedSubprograms.length - 1];
}

function matchesSubprogramSettings(definition) {
  var pressure = sectionPressures[currentSection.getId()];
  return definition.attitude == currentSection.getProperty("indexedAttitude", "automatic") &&
    definition.washdown == washdownModes[currentSection.getId()] &&
    definition.extraction == sectionExtractionCodes[currentSection.getId()] &&
    definition.pressure.flood == pressure.flood && definition.pressure.bar == pressure.bar;
}

/** Returns true if the given section is a pattern **/
function isPatternOperation(section) {
  return section.isPatterned && section.isPatterned();
}

/** Returns true if the given section is a cycle operation **/
function isCycleOperation(section, minimumCyclePoints) {
  return !isGunDrillingSection(section) && section.doesStrictCycle &&
  (section.getNumberOfCycles() == 1) && (section.getNumberOfCyclePoints() >= minimumCyclePoints);
}

/** Returns true if the subroutine bit flag is enabled **/
function isSubProgramEnabledFor(subroutine) {
  return subroutineBitmasks[getProperty("useSubroutines")] & subroutine;
}

/**
 * Define subprogram based on the property "useSubroutines"
 * @param {Vector} _initialPosition Initial position
 * @param {Vector} _abc Machine axis angles
 */
function subprogramDefine(_initialPosition, _abc) {
  if (getSimulationStreamPath() != "" && getProperty("useSubroutines") != "none") {
    warning(subst(localize("Property '%1' is disabled during machine simulation."), properties.useSubroutines.title));
    setProperty("useSubroutines", "none");
  }

  if (getProperty("useSubroutines") == "none") {
    // Return early
    return;
  }

  if (subprogramState.lastSubprogram == undefined) { // initialize first subprogram number
    if (settings.subprograms.initialSubprogramNumber == undefined) {
      try {
        subprogramState.lastSubprogram = getAsInt(programName);
        subprogramState.mainProgramNumber = subprogramState.lastSubprogram; // mainProgramNumber must be a number
      } catch (e) {
        error(localize("Program name must be a number when using subprograms."));
        return;
      }
    } else {
      subprogramState.lastSubprogram = settings.subprograms.initialSubprogramNumber - 1;
      // if programName is a string set mainProgramNumber to undefined, if programName is a number set mainProgramNumber to programName
      subprogramState.mainProgramNumber = (!isNaN(programName) && !isNaN(parseInt(programName, 10))) ? getAsInt(programName) : undefined;
    }
  }

  // convert patterns into subprograms
  subprogramState.patternIsActive = false;
  if (isSubProgramEnabledFor(PATTERNS) && isPatternOperation(currentSection)) {
    var subprogramId = currentSection.getPatternId();
    var subprogramType = SUB_PATTERN;
    var subprogramDefinition = getDefinedPatternSubprogram(subprogramId);

    subprogramState.newSubprogram = !subprogramDefinition;
    if (subprogramState.newSubprogram) {
      subprogramDefinition = defineNewSubprogram(currentSection, subprogramId, subprogramType, _initialPosition, _initialPosition);
    }

    subprogramState.currentSubprogram = subprogramDefinition.subProgram;
    if (subprogramDefinition.isValid) {
      // make sure Z-position is output prior to subprogram call
      var z = zOutput.format(_initialPosition.z);
      if (!state.retractedZ && z) {
        validate(!validateLengthCompensation || state.lengthCompensationActive, "Tool length compensation is not active."); // make sure that length compensation is enabled
        var block = "";
        if (typeof gAbsIncModal != "undefined") {
          block += gAbsIncModal.format(90);
        }
        if (typeof gPlaneModal != "undefined") {
          block += gPlaneModal.format(17);
        }
        writeBlock(block);
        zOutput.reset();
        invokeOnRapid(xOutput.getCurrent(), yOutput.getCurrent(), _initialPosition.z);
      }

      // call subprogram
      subprogramCall();
      subprogramState.patternIsActive = true;

      if (subprogramState.newSubprogram) {
        subprogramStart(_initialPosition, _abc, subprogramState.incrementalSubprogram);
      } else {
        skipRemainingSection();
        setCurrentPosition(getFramePosition(currentSection.getFinalPosition()));
      }
    }
  }

  // Patterns are not used, check other cases
  if (!subprogramState.patternIsActive) {
    // Output cycle operation as subprogram
    if (isSubProgramEnabledFor(CYCLES) && isCycleOperation(currentSection, settings.subprograms.minimumCyclePoints)) {
      var finalPosition = getFramePosition(currentSection.getFinalPosition());
      var subprogramId = currentSection.getNumberOfCyclePoints();
      var subprogramType = SUB_CYCLE;
      var subprogramDefinition = getDefinedCycleSubprogram(subprogramId, _initialPosition, finalPosition);
      subprogramState.newSubprogram = !subprogramDefinition;
      if (subprogramState.newSubprogram) {
        subprogramDefinition = defineNewSubprogram(currentSection, subprogramId, subprogramType, _initialPosition, finalPosition);
      }
      subprogramState.currentSubprogram = subprogramDefinition.subProgram;
      subprogramState.cycleSubprogramIsActive = subprogramDefinition.isValid;
    }

    // Neither patterns and cycles are used, check other operations
    if (!subprogramState.cycleSubprogramIsActive && isSubProgramEnabledFor(ALLOPERATIONS)) {
      // Output all operations as subprograms
      subprogramState.currentSubprogram = ++subprogramState.lastSubprogram;
      if (subprogramState.mainProgramNumber != undefined && (subprogramState.currentSubprogram == subprogramState.mainProgramNumber)) {
        subprogramState.currentSubprogram = ++subprogramState.lastSubprogram; // avoid using main program number for current subprogram
      }
      subprogramCall();
      subprogramState.newSubprogram = true;
      subprogramStart(_initialPosition, _abc, false);
    }
  }
}

/**
 * Determine if this is valid for creating a subprogram
 * @param {Section} section The section to create subprogram
 * @param {number} subprogramId Subprogram Id
 * @param {number} subprogramType Subprogram type, can be SUB_UNKNOWN, SUB_PATTERN or SUB_CYCLE
 * @returns {boolean} If this is valid for creating a subprogram
 */
function subprogramIsValid(_section, subprogramId, subprogramType) {
  var sectionId = _section.getId();
  var numberOfSections = getNumberOfSections();
  var validSubprogram = subprogramType != SUB_CYCLE;

  var masterPosition = new Array();
  masterPosition[0] = getFramePosition(_section.getInitialPosition());
  masterPosition[1] = getFramePosition(_section.getFinalPosition());
  var tempBox = _section.getBoundingBox();
  var masterBox = new Array();
  masterBox[0] = getFramePosition(tempBox[0]);
  masterBox[1] = getFramePosition(tempBox[1]);

  var rotation = getRotation();
  var translation = getTranslation();
  subprogramState.incrementalSubprogram = undefined;

  for (var i = 0; i < numberOfSections; ++i) {
    var section = getSection(i);
    if (section.getId() != sectionId && section.getProperty("indexedAttitude", "automatic") == _section.getProperty("indexedAttitude", "automatic")) {
      defineWorkPlane(section, false);

      // check for valid pattern
      if (subprogramType == SUB_PATTERN) {
        if (section.getPatternId() == subprogramId) {
          var patternPosition = new Array();
          patternPosition[0] = getFramePosition(section.getInitialPosition());
          patternPosition[1] = getFramePosition(section.getFinalPosition());
          tempBox = section.getBoundingBox();
          var patternBox = new Array();
          patternBox[0] = getFramePosition(tempBox[0]);
          patternBox[1] = getFramePosition(tempBox[1]);

          if (areSpatialBoxesSame(masterPosition, patternPosition) && areSpatialBoxesSame(masterBox, patternBox) && !section.isMultiAxis()) {
            subprogramState.incrementalSubprogram = subprogramState.incrementalSubprogram ? subprogramState.incrementalSubprogram : false;
          } else if (!areSpatialBoxesTranslated(masterPosition, patternPosition) || !areSpatialBoxesTranslated(masterBox, patternBox) || section.isMultiAxis() || isTCPSupportedByOperation(section)) {
            validSubprogram = false;
            break;
          } else {
            subprogramState.incrementalSubprogram = true;
          }
        }

      // check for valid cycle operation
      } else if (subprogramType == SUB_CYCLE) {
        if ((section.getNumberOfCyclePoints() == subprogramId) && (section.getNumberOfCycles() == 1)) {
          var patternInitial = getFramePosition(section.getInitialPosition());
          var patternFinal = getFramePosition(section.getFinalPosition());
          if (!areSpatialVectorsDifferent(patternInitial, masterPosition[0]) && !areSpatialVectorsDifferent(patternFinal, masterPosition[1])) {
            validSubprogram = true;
            break;
          }
        }
      }
    }
  }
  setRotation(rotation);
  setTranslation(translation);
  return (validSubprogram);
}

/**
 * Sets xyz and abc output formats to incremental or absolute type
 * @param {boolean} incremental true: Sets incremental mode, false: Sets absolute mode
 * @param {Vector} xyz Linear axis values for formating
 * @param {Vector} abc Rotary axis values for formating
*/
function setAbsIncMode(incremental, xyz, abc) {
  var outputFormats = [xOutput, yOutput, zOutput, aOutput, bOutput, cOutput];
  for (var i = 0; i < outputFormats.length; ++i) {
    outputFormats[i].setType(incremental ? TYPE_INCREMENTAL : TYPE_ABSOLUTE);
    if (typeof incPrefix != "undefined" && typeof absPrefix != "undefined") {
      outputFormats[i].setPrefix(incremental ? incPrefix[i] : absPrefix[i]);
    }
    if (i <= 2) { // xyz
      outputFormats[i].setCurrent(xyz.getCoordinate(i));
    } else { // abc
      outputFormats[i].setCurrent(abc.getCoordinate(i - 3));
    }
  }
  subprogramState.incrementalMode = incremental;
  if (typeof gAbsIncModal != "undefined") {
    if (incremental) {
      forceModals(gAbsIncModal);
    }
    writeBlock(gAbsIncModal.format(incremental ? 91 : 90));
  }
}

function setCyclePosition(_position) {
  var _spindleAxis;
  if (typeof gPlaneModal != "undefined") {
    _spindleAxis = gPlaneModal.getCurrent() == 17 ? Z : (gPlaneModal.getCurrent() == 18 ? Y : X);
  } else {
    var _spindleDirection = machineConfiguration.getSpindleAxis().getAbsolute();
    _spindleAxis = isSameDirection(_spindleDirection, new Vector(0, 0, 1)) ? Z : isSameDirection(_spindleDirection, new Vector(0, 1, 0)) ? Y : X;
  }
  switch (_spindleAxis) {
  case Z:
    zOutput.format(_position);
    break;
  case Y:
    yOutput.format(_position);
    break;
  case X:
    xOutput.format(_position);
    break;
  }
}

/**
 * Place cycle operation in subprogram
 * @param {Vector} initialPosition Initial position
 * @param {Vector} abc Machine axis angles
 * @param {boolean} incremental If the subprogram needs to go incremental mode
 */
function handleCycleSubprogram(initialPosition, abc, incremental) {
  subprogramState.cycleSubprogramIsActive &= !(cycleExpanded || isProbeOperation());
  if (subprogramState.cycleSubprogramIsActive) {
    // call subprogram
    subprogramCall();
    subprogramStart(initialPosition, abc, incremental);
  }
}

function writeSubprograms() {
  if (subprogramState.subprograms.length > 0) {
    writeln("");
    write(subprogramState.subprograms);
  }
}
// <<<<< INCLUDED FROM include_files/subprograms.cpi

// >>>>> INCLUDED FROM include_files/onRapid_heidenhain.cpi
function onRapid(_x, _y, _z) {
  var x = xOutput.format(_x);
  var y = yOutput.format(_y);
  var z = zOutput.format(_z);
  if (x || y || z) {
    if (pendingRadiusCompensation >= 0) {
      error(localize("Radius compensation mode cannot be changed at rapid traversal."));
      return;
    }
    writeBlock("L", x, y, z, radiusCompensationTable.lookup(radiusCompensation), "FMAX");
    forceFeed();
  }
}
// <<<<< INCLUDED FROM include_files/onRapid_heidenhain.cpi
// >>>>> INCLUDED FROM include_files/onLinear_heidenhain.cpi
function onLinear(_x, _y, _z, feed) {
  var x = xOutput.format(_x);
  var y = yOutput.format(_y);
  var z = zOutput.format(_z);
  var f = getFeed(feed);
  if (x || y || z) {
    pendingRadiusCompensation = -1;
    writeBlock("L", x, y, z, radiusCompensationTable.lookup(radiusCompensation), f);
  } else if (f) {
    if (getNextRecord().isMotion()) { // try not to output feed without motion
      forceFeed(); // force feed on next line
    } else {
      pendingRadiusCompensation = -1;
      writeBlock("L", radiusCompensationTable.lookup(radiusCompensation), f);
    }
  }
}
// <<<<< INCLUDED FROM include_files/onLinear_heidenhain.cpi
// >>>>> INCLUDED FROM include_files/onRapid5D_heidenhain.cpi
function onRapid5D(_x, _y, _z, _a, _b, _c) {
  if (pendingRadiusCompensation >= 0) {
    error(localize("Radius compensation mode cannot be changed at rapid traversal."));
    return;
  }
  if (!currentSection.isOptimizedForMachine()) {
    forceXYZ();
  }
  var x = xOutput.format(_x);
  var y = yOutput.format(_y);
  var z = zOutput.format(_z);
  var a = currentSection.isOptimizedForMachine() ? aOutput.format(_a) : toolVectorOutputI.format(_a);
  var b = currentSection.isOptimizedForMachine() ? bOutput.format(_b) : toolVectorOutputJ.format(_b);
  var c = currentSection.isOptimizedForMachine() ? cOutput.format(_c) : toolVectorOutputK.format(_c);
  var motionMode = currentSection.isOptimizedForMachine() ? "L" : "LN";

  if (x || y || z || a || b || c) {
    writeBlock(motionMode, x, y, z, a, b, c, radiusCompensationTable.lookup(radiusCompensation), "FMAX");
    forceFeed();
  }
}
// <<<<< INCLUDED FROM include_files/onRapid5D_heidenhain.cpi
// >>>>> INCLUDED FROM include_files/onLinear5D_heidenhain.cpi
function onLinear5D(_x, _y, _z, _a, _b, _c, feed, feedMode) {
  if (pendingRadiusCompensation >= 0) {
    error(localize("Radius compensation cannot be activated/deactivated for 5-axis move."));
    return;
  }
  if (!currentSection.isOptimizedForMachine()) {
    forceXYZ();
  }
  var x = xOutput.format(_x);
  var y = yOutput.format(_y);
  var z = zOutput.format(_z);
  var a = currentSection.isOptimizedForMachine() ? aOutput.format(_a) : toolVectorOutputI.format(_a);
  var b = currentSection.isOptimizedForMachine() ? bOutput.format(_b) : toolVectorOutputJ.format(_b);
  var c = currentSection.isOptimizedForMachine() ? cOutput.format(_c) : toolVectorOutputK.format(_c);
  var motionMode = currentSection.isOptimizedForMachine() ? "L" : "LN";
  var f = getFeed(feed);

  if (x || y || z || a || b || c) {
    writeBlock(motionMode, x, y, z, a, b, c, radiusCompensationTable.lookup(radiusCompensation), f);
  } else if (f) {
    if (getNextRecord().isMotion()) { // try not to output feed without motion
      forceFeed(); // force feed on next line
    } else {
      pendingRadiusCompensation = -1;
      writeBlock(motionMode, radiusCompensationTable.lookup(radiusCompensation), f);
    }
  }
}
// <<<<< INCLUDED FROM include_files/onLinear5D_heidenhain.cpi
// >>>>> INCLUDED FROM include_files/onCircular_heidenhain.cpi
function onCircular(clockwise, cx, cy, cz, x, y, z, feed) {
  if (pendingRadiusCompensation >= 0) {
    error(localize("Radius compensation cannot be activated/deactivated for a circular move."));
    return;
  }
  var start = getCurrentPosition();
  var motionCode = "CC";
  var sweep = (clockwise ? -1 : 1) * Math.abs(getCircularSweep());
  var dir = clockwise ? "DR-" : "DR+";
  var plane = getCircularPlane();

  if (plane == -1) {
    linearize(tolerance); // linearize if circular plane is not XY, ZX, or YZ
    return;
  }
  if (isHelical()) {
    if (plane != PLANE_XY) {
      linearize(tolerance);
      return;
    }
  }
  if (subprogramState.incrementalMode) {
    switch (plane) {
    case PLANE_XY:
      writeBlock(motionCode, "IX" + xyzFormat.format(cx - start.x), "IY" + xyzFormat.format(cy - start.y));
      break;
    case PLANE_ZX:
      writeBlock(motionCode, "IX" + xyzFormat.format(cx - start.x), "IZ" + xyzFormat.format(cz - start.z));
      break;
    case PLANE_YZ:
      writeBlock(motionCode, "IY" + xyzFormat.format(cy - start.y), "IZ" + xyzFormat.format(cz - start.z));
      break;
    }
  } else {
    switch (plane) {
    case PLANE_XY:
      writeBlock(motionCode, "X" + xyzFormat.format(cx), "Y" + xyzFormat.format(cy));
      break;
    case PLANE_ZX:
      writeBlock(motionCode, "X" + xyzFormat.format(cx), "Z" + xyzFormat.format(cz));
      break;
    case PLANE_YZ:
      writeBlock(motionCode, "Y" + xyzFormat.format(cy), "Z" + xyzFormat.format(cz));
      break;
    }
  }

  if (false && !isHelical() && (Math.abs(getCircularSweep()) <= 2 * Math.PI * 0.9)) { // use IPA to avoid radius compensation errors
    motionCode = "C";
    switch (getCircularPlane()) {
    case PLANE_XY:
      writeBlock(motionCode, xOutput.format(x), yOutput.format(y), dir, radiusCompensationTable.lookup(radiusCompensation), getFeed(feed));
      break;
    case PLANE_ZX:
      writeBlock(motionCode, xOutput.format(x), zOutput.format(z), dir, radiusCompensationTable.lookup(radiusCompensation), getFeed(feed));
      break;
    case PLANE_YZ:
      writeBlock(motionCode, yOutput.format(y), zOutput.format(z), dir, radiusCompensationTable.lookup(radiusCompensation), getFeed(feed));
      break;
    default:
      linearize(tolerance);
    }
    return;
  }

  if (isHelical()) {
    if (getCircularPlane() == PLANE_XY) {
      writeBlock("CP IPA" + paFormat.format(sweep), zOutput.format(z), dir, getFeed(feed));
      forceModals(xOutput, yOutput);
    }
  } else {
    // IPA must have same sign as DR
    writeBlock("CP IPA" + paFormat.format(sweep), dir, getFeed(feed));
    switch (getCircularPlane()) {
    case PLANE_XY:
      forceModals(xOutput, yOutput);
      break;
    case PLANE_ZX:
      forceModals(xOutput, zOutput);
      break;
    case PLANE_YZ:
      forceModals(yOutput, zOutput);
      break;
    default:
      forceXYZ();
    }
  }
  if (subprogramState.incrementalMode) {
    xOutput.format(x);
    yOutput.format(y);
    zOutput.format(z);
  }
}

// <<<<< INCLUDED FROM include_files/onCircular_heidenhain.cpi
// >>>>> INCLUDED FROM include_files/workPlaneFunctions_heidenhain.cpi
function getSpindleAxisLetter(axis) {
  if (isSameDirection(axis, new Vector(1, 0, 0))) {
    return "X";
  } else if (isSameDirection(axis, new Vector(0, 1, 0))) {
    return "Y";
  } else if (isSameDirection(axis, new Vector(0, 0, 1))) {
    return "Z";
  } else {
    error(localize("Unsuported spindle axis."));
    return 0;
  }
}

var currentWorkPlaneABC = undefined;
function forceWorkPlane() {
  currentWorkPlaneABC = undefined;
}

function writeIndexedPlane(abc, positionAxes) {
  // On this A/B table the iTNC 530 can reset B with PLANE SPATIAL at A-90.
  // Define the physical angles with STAY, then position the axes explicitly.
  if (abc.isNonZero()) {
    writeBlock("PLANE AXIAL", "A" + abcFormat.format(abc.x), "B" + abcFormat.format(abc.y), "STAY");
  } else {
    writeBlock("PLANE RESET STAY");
  }
  if (positionAxes) {
    positionABC(abc, true);
  }
  state.twpIsActive = abc.isNonZero();
  machineSimulation({});
  currentWorkPlaneABC = abc;
}

function setWorkPlane(abc, programEnd, afterToolChange) {
  var changed = programEnd || currentWorkPlaneABC == undefined ||
    abcFormat.areDifferent(abc.x, currentWorkPlaneABC.x) || abcFormat.areDifferent(abc.y, currentWorkPlaneABC.y);
  writeStartBlocks(changed, function () {
    // STAY does not move the table. After a tool change, positionABC runs M47
    // with the incoming tool before unlocking or moving either rotary axis.
    if (!afterToolChange) {
      writeRetract(Z);
    }
    writeIndexedPlane(abc, true);
    if (programEnd || (!currentSection.isMultiAxis() && !isPolarModeActive())) {
      onCommand(COMMAND_LOCK_MULTI_AXIS);
    }
  });
}

function cancelWorkPlane(force) {
  if (state.twpIsActive || force) {
    writeBlock("PLANE RESET STAY");
    state.twpIsActive = false;
    machineSimulation({});
    forceWorkPlane();
  }
}
// <<<<< INCLUDED FROM include_files/workPlaneFunctions_heidenhain.cpi
// >>>>> INCLUDED FROM include_files/writeRetract_heidenhain.cpi
function writeRetract(axis) {
  validate(axis == Z, localize("G550 automatic retracts use the spindle axis."));
  setTCP(false);
  if (!state.retractedZ) {
    writeBlock(mFormat.format(47)); // GROB retracts the tip to the tunnel entrance and retains the plane and datum.
    zOutput.reset();
    state.retractedZ = true;
    // The PLC determines the endpoint. The Fusion machine definition has no tunnel-entrance position.
  }
}
// <<<<< INCLUDED FROM include_files/writeRetract_heidenhain.cpi
// >>>>> INCLUDED FROM include_files/positionABC_heidenhain.cpi
function positionABC(abc, force) {
  if (!machineConfiguration.isMultiAxisConfiguration()) {
    error("Function 'positionABC' can only be used with multi-axis machine configurations.");
  }
  if (typeof unwindABC == "function") {
    unwindABC(abc);
  }
  if (force) {
    forceABC();
  }
  var a = aOutput.format(abc.x);
  var b = bOutput.format(abc.y);
  var c = cOutput.format(abc.z);
  if (a || b || c) {
    writeRetract(Z);
    onCommand(COMMAND_UNLOCK_MULTI_AXIS);
    writeBlock("L", a, b, c, "R0 FMAX", mFormat.format(94));
    setCurrentABC(abc); // required for machine simulation
    machineSimulation({a:abc.x, b:abc.y, c:abc.z, coordinates:MACHINE, rotaryMode:SHORTEST});
  }
}
// <<<<< INCLUDED FROM include_files/positionABC_heidenhain.cpi
// >>>>> INCLUDED FROM include_files/writeWCS_heidenhain.cpi
var workOffsetLabels = {};
var nextLabel = 1;
function writeWCS() {
  if (currentSection.workOffset != currentWorkOffset) {
    if (currentSection.workOffset <= 9999) {
      if (useCycl247) {
        var workOffsetLabel = workOffsetLabels[currentSection.workOffset];
        if (workOffsetLabel) {
          writeBlock("CALL LBL", workOffsetLabel, ";DATUM");
        } else {
          workOffsetLabels[currentSection.workOffset] = nextLabel;
          writeBlock("LBL", nextLabel++);
          writeBlock(
            "CYCL DEF 247", localize("DATUM SETTING"), "~" + EOL,
            " Q339=" + currentSection.workOffset, ";", localize("DATUM NUMBER")
          );
          writeBlock("LBL 0");
        }
      }
      if (useCycl7) {
        writeBlock("CYCL DEF 7.0", localize("DATUM SHIFT"));
        writeBlock("CYCL DEF 7.1 #" + currentSection.workOffset);
      }
    } else {
      error(localize("Work offset out of range."));
    }
    currentWorkOffset = currentSection.workOffset;
    if (revision >= 50338 && getCurrentSectionId() > 0 && currentSection.workOffset != getPreviousSection().workOffset) {
      simulation.activateWorkCoordsForNextOperation();
    }
  }
}
// <<<<< INCLUDED FROM include_files/writeWCS_heidenhain.cpi
// >>>>> INCLUDED FROM include_files/initialPositioning_heidenhain.cpi
/**
 * Writes the initial positioning procedure for a section to get to the start position of the toolpath.
 * @param {Vector} position The initial position to move to
 * @param {boolean} isRequired true: Output full positioning, false: Output full positioning in optional state or output simple positioning only
 * @param {String} codes1 Allows to add additional code to the first positioning line
 * @param {String} codes2 Allows to add additional code to the second positioning line (if applicable)
 * @example
  var myVar1 = formatWords("T" + tool.number, currentSection.wcs);
  var myVar2 = getCoolantCodes(tool.coolant);
  writeInitialPositioning(initialPosition, isRequired, myVar1, myVar2);
*/
function writeInitialPositioning(position, isRequired, codes1, codes2) {
  var feed = (highFeedMapping != HIGH_FEED_NO_MAPPING) ? formatWords("R0", getFeed(highFeedrate)) : "";
  var feedCode = {single:"R0 FMAX", multi:"R0 FMAX"};
  switch (highFeedMapping) {
  case HIGH_FEED_MAP_ANY:
    feedCode = {single:feed, multi:feed}; // map all rapid traversals to high feed
    break;
  case HIGH_FEED_MAP_MULTI:
    feedCode = {single:feedCode.single, multi:feed}; // map rapid traversal along more than one axis to high feed
    break;
  }
  var additionalCodes = [formatWords(codes1), formatWords(codes2)];
  var simPosition = position;

  writeStartBlocks(isRequired, function() {
    setTCP(false);
    // multi axis prepositioning with TWP
    if (currentSection.isMultiAxis() && getSetting("workPlaneMethod.prepositionWithTWP", true) && getSetting("workPlaneMethod.useTiltedWorkplane", false) &&
      tcp.isSupportedByOperation && getCurrentDirection().isNonZero()) {
      var machineABC = getCurrentDirection();
      var W = machineConfiguration.getOrientation(machineABC);
      simPosition = W.getTransposed().multiply(position); // use the rotated position for simulation

      setDatumShift(position);
      setWorkPlane(machineABC);
      writeBlock("L", xOutput.format(0), yOutput.format(0), feedCode.multi, additionalCodes[0]);
      machineSimulation({x:simPosition.x, y:simPosition.y});
      writeBlock("L", zOutput.format(0), feedCode.single, additionalCodes[1]);
      machineSimulation({z:simPosition.z});
      setDatumShift(new Vector(0, 0, 0));
      cancelWorkPlane(); // cancel TWP for multi axis operations
      setTCP(tcp.isSupportedByOperation);
      forceXYZ();
    } else {
      setTCP(tcp.isSupportedByOperation);
      writeBlock("L", xOutput.format(position.x), yOutput.format(position.y), feedCode.multi, additionalCodes[0]);
      machineSimulation({x:simPosition.x, y:simPosition.y});
      writeBlock("L", zOutput.format(position.z), feedCode.single, additionalCodes[1]);
      machineSimulation(tcp.isSupportedByOperation ? {x:simPosition.x, y:simPosition.y, z:simPosition.z} : {z:simPosition.z});
    }
    if (isRequired) {
      additionalCodes = []; // clear additionalCodes buffer
    }
  });

  if (!isRequired) { // simple positioning
    forceXYZ();
    if (!state.retractedZ && xyzFormat.getResultingValue(getCurrentPosition().z) < xyzFormat.getResultingValue(position.z)) {
      writeBlock("L", zOutput.format(position.z), feedCode.single);
      machineSimulation({z:simPosition.z});
    }
    radiusCompensationTable.reset();
    writeBlock("L", xOutput.format(position.x), yOutput.format(position.y), feedCode.multi, additionalCodes);
    machineSimulation({x:simPosition.x, y:simPosition.y});
  }
  if (!state.tcpIsActive && isTCPSupportedByOperation(currentSection)) {
    error(localize("Internal error, TCP is required but was not output by the postprocessor."));
  }
}

function setDatumShift(position) {
  writeBlock("CYCL DEF 7.0 " + localize("DATUM SHIFT"));
  writeBlock("CYCL DEF 7.1 X" + xyzFormat.format(position.x));
  writeBlock("CYCL DEF 7.2 Y" + xyzFormat.format(position.y));
  writeBlock("CYCL DEF 7.3 Z" + xyzFormat.format(position.z));
  forceXYZ();
}
// <<<<< INCLUDED FROM include_files/initialPositioning_heidenhain.cpi
// >>>>> INCLUDED FROM include_files/rewind.cpi
function onMoveToSafeRetractPosition() {
  writeRetract(Z);
}

/** Rotate axes to new position above reentry position */
function onRotateAxes(_x, _y, _z, _a, _b, _c) {
  writeRetract(Z);
  // position rotary axes
  xOutput.disable();
  yOutput.disable();
  zOutput.disable();
  if (typeof unwindABC == "function") {
    unwindABC(new Vector(_a, _b, _c), false);
  }
  onRapid5D(_x, _y, _z, _a, _b, _c);
  setCurrentABC(new Vector(_a, _b, _c));
  machineSimulation({a:_a, b:_b, c:_c, coordinates:MACHINE});
  xOutput.enable();
  yOutput.enable();
  zOutput.enable();
  forceXYZ();
}

/** Return from safe position after indexing rotaries. */
function onReturnFromSafeRetractPosition(_x, _y, _z) {
  if (!machineConfiguration.isHeadConfiguration()) {
    writeInitialPositioning(new Vector(_x, _y, _z), true);
    if (highFeedMapping != HIGH_FEED_NO_MAPPING) {
      onLinear5D(_x, _y, _z, getCurrentDirection().x, getCurrentDirection().y, getCurrentDirection().z, highFeedrate);
    } else {
      onRapid5D(_x, _y, _z, getCurrentDirection().x, getCurrentDirection().y, getCurrentDirection().z);
    }
    machineSimulation({x:_x, y:_y, z:_z, a:getCurrentDirection().x, b:getCurrentDirection().y, c:getCurrentDirection().z});
  } else {
    if (tcp.isSupportedByOperation) {
      setTCP(true);
    }
    forceXYZ();
    xOutput.reset();
    yOutput.reset();
    zOutput.disable();
    if (highFeedMapping != HIGH_FEED_NO_MAPPING) {
      onLinear(_x, _y, _z, highFeedrate);
    } else {
      onRapid(_x, _y, _z);
    }
    machineSimulation({x:_x, y:_y});
    zOutput.enable();
    invokeOnRapid(_x, _y, _z);
  }
}
// <<<<< INCLUDED FROM include_files/rewind.cpi
// >>>>> INCLUDED FROM include_files/drillCycles_heidenhain.cpi
var EOL_ = " ~" + EOL + "  ";
var expandCurrentCycle = false;
var gunDrillCoolantOrientationError = "Gun drilling with coolant requires a fixed drilling orientation to start coolant at pilot depth. Use 3-axis or indexed 3+2 drilling.";
function isGunDrillingSection(section, checkAllCycles) {
  if (section.getParameter("operation:cycleType", "") == "gun-drilling") {
    return true;
  }
  var count = checkAllCycles ? section.getNumberOfCycles() : Math.min(1, section.getNumberOfCycles());
  for (var i = 0; i < count; ++i) {
    if (section.getCycleId(i) == "gun-drilling") {
      return true;
    }
  }
  return false;
}

function writeDrillCycle(cycle, x, y, z) {
  if (!isSameDirection(machineConfiguration.getSpindleAxis(), getForwardDirection(currentSection))) {
    if (cycleType == "gun-drilling") {
      validate(tool.coolant == COOLANT_OFF, localize(gunDrillCoolantOrientationError));
    }
    expandCyclePoint(x, y, z);
    return;
  }
  // Cycle 241 accepts one M-code at pilot depth. Expand when several outputs
  // must switch together at coolant onset and cutoff inside each hole.
  if (cycleType == "gun-drilling" && (coolantNeedsAuxiliaries(tool.coolant) || !tool.clockwise || cycle.dwellDepth > 0 || cycle.spindleSpeedDwell > 0 ||
      tool.coolant == COOLANT_FLOOD_THROUGH_TOOL || (tool.coolant == COOLANT_THROUGH_TOOL && activeThroughToolBar))) {
    writeExpandedGunDrill(cycle, x, y, z);
    return;
  }
  if (isFirstCyclePoint()) {
    expandCurrentCycle = false; // reset

    if (cycle.clearance != undefined) {
      if (xyzFormat.getResultingValue(getCurrentPosition().z) < xyzFormat.getResultingValue(cycle.clearance)) {
        writeBlock("L", zOutput.format(cycle.clearance), radiusCompensationTable.lookup(radiusCompensation), "FMAX");
        setCurrentPositionZ(cycle.clearance);
      }
    }
    var Q200 = formatQword("Q200", xyzFormat.format(cycle.retract - cycle.stock), "SET-UP CLEARANCE");
    var Q201 = formatQword("Q201", xyzFormat.format(-cycle.depth), "DEPTH");
    var Q202 = formatQword("Q202", xyzFormat.format(cycle.depth), "INFEED DEPTH");
    var Q203 = formatQword("Q203", xyzFormat.format(cycle.stock), "SURFACE COORDINATE");
    var Q204 = formatQword("Q204", xyzFormat.format(cycle.clearance - cycle.stock), "2ND SET-UP CLEARANCE");
    var Q205 = formatQword("Q205", xyzFormat.format(cycle.minimumIncrementalDepth), "MIN. PLUNGING DEPTH");
    var Q206 = formatQword("Q206", feedFormat.format(cycle.feedrate), "FEED RATE FOR PLUNGING");
    var Q207 = formatQword("Q207", feedFormat.format(cycle.feedrate), "FEED RATE FOR MILLING");
    var Q208 = formatQword("Q208", "MAX", "RETRACTION FEED RATE");
    var Q210 = formatQword("Q210", secFormat.format(0), "DWELL AT TOP");
    var Q211 = formatQword("Q211", secFormat.format(cycle.dwell), "DWELL AT BOTTOM");
    var Q212 = formatQword("Q212", xyzFormat.format(cycle.incrementalDepthReduction), "DECREMENT");

    switch (cycleType) {
    case "drilling":// G81 style
    case "counter-boring":
      if (currentSection.getParameter("operation:cycle_isSpotDrill", 0) == 1 ||
          tool.type == TOOL_DRILL_CENTER || tool.type == TOOL_DRILL_SPOT) {
        // Use diameter mode only for a matching conical tip and an explicit CAM diameter target.
        var targetDiameter = currentSection.getParameter("operation:toChamferDiameter", 0);
        var bottomMode = currentSection.getParameter("operation:bottomHeight_mode", "");
        var diameterAtDepth = 2 * cycle.depth * Math.tan(tool.taperAngle / 2);
        var useDiameter = bottomMode.toLowerCase().indexOf("diameter") != -1 &&
          xyzFormat.getResultingValue(targetDiameter) > 0 && targetDiameter <= tool.diameter &&
          tool.tipDiameter == 0 && !xyzFormat.areDifferent(targetDiameter, diameterAtDepth);
        writeBlock(["CYCL DEF 240 CENTERING", Q200, formatQword("Q343", useDiameter ? 1 : 0, "SELECT DEPTH/DIA."),
          useDiameter ? formatQword("Q201", 0, "DEPTH") : Q201,
          formatQword("Q344", useDiameter ? xyzFormat.format(-targetDiameter) : 0, "DIAMETER"),
          Q206, Q211, Q203, Q204].join(EOL_));
        break;
      }
      writeBlock(["CYCL DEF 200 " + localize("DRILLING"), Q200, Q201, Q206, Q202, Q210, Q203, Q204, Q211].join(EOL_));
      break;
    case "chip-breaking":
      Q202 = formatQword("Q202", xyzFormat.format(cycle.incrementalDepth), "INFEED DEPTH");
      var Q213 = formatQword("Q213", cycle.plungesPerRetract, "BREAKS");
      var Q256 = formatQword("Q256", xyzFormat.format((cycle.chipBreakDistance != undefined) ? cycle.chipBreakDistance : machineParameters.chipBreakingDistance), "DIST. FOR CHIP BRKNG");

      writeBlock(["CYCL DEF 203 " + localize("UNIVERSAL DRILLING"), Q200, Q201, Q206, Q202, Q210, Q203, Q204, Q212, Q213, Q205, Q211, Q208, Q256].join(EOL_));
      break;
    case "deep-drilling":
      Q202 = formatQword("Q202", xyzFormat.format(cycle.incrementalDepth), "INFEED DEPTH");
      var Q258 = formatQword("Q258", xyzFormat.format(toPreciseUnit(0.5, MM)), "UPPER ADV. STOP DIST.");
      var Q259 = formatQword("Q259", xyzFormat.format(toPreciseUnit(1, MM)), "LOWER ADV. STOP DIST.");
      var Q257 = formatQword("Q257", 0, "FULL RETRACT PECKS");
      var Q256 = formatQword("Q256", xyzFormat.format(toPreciseUnit(0.2, MM)), "DIST. FOR CHIP BRKNG");
      var Q379 = formatQword("Q379", 0, "STARTING POINT");
      var Q253 = formatQword("Q253", feedFormat.format(cycle.feedrate), "F PRE-POSITIONING");
      Q208 = formatQword("Q208", cycle.retractFeedrate > 0 ? feedFormat.format(cycle.retractFeedrate) : "MAX", "RETRACT FEED RATE");
      writeBlock(["CYCL DEF 205 " + localize("UNIVERSAL PECKING"), Q200, Q201, Q206, Q202, Q203, Q204, Q212, Q205,
        Q258, Q259, Q257, Q256, Q211, Q379, Q253, Q208, formatQword("Q395", 0, "TOOL TIP DEPTH")].join(EOL_));
      break;
    case "gun-drilling":
      var coolantCode = getGunDrillCoolant(tool.coolant);
      setCoolant(COOLANT_OFF); // Also covers intermediate files without operation:cycleType.
      var Q379 = formatQword("Q379", xyzFormat.format(cycle.startingDepth), "STARTING POINT");
      var Q253 = formatQword("Q253", feedFormat.format(cycle.positioningFeedrate), "F PRE-POSITIONING");
      Q208 = formatQword("Q208", feedFormat.format(cycle.retractFeedrate), "RETRACT FEED RATE");
      var Q426 = formatQword("Q426", cycle.stopSpindle ? 5 : (tool.clockwise ? 3 : 4), "DIR. OF SPINDLE ROT.");
      var Q427 = formatQword("Q427", rpmFormat.format(checkedSpindleSpeed(cycle.positioningSpindleSpeed || tool.spindleRPM)), "ENTRY EXIT SPEED");
      var Q428 = formatQword("Q428", rpmFormat.format(checkedSpindleSpeed(tool.spindleRPM)), "DRILLING SPEED");
      var Q429 = formatQword("Q429", coolantCode.on, "COOLANT ON");
      var Q430 = formatQword("Q430", coolantCode.off, "COOLANT OFF");
      var Q435 = formatQword("Q435", xyzFormat.format(0), "DWELL DEPTH");

      writeBlock(["CYCL DEF 241 " + localize("SINGLE-FLUTED DEEP-HOLE DRILLING"), Q200, Q201, Q206, Q211,
        Q203, Q204, Q379, Q253, Q208, Q426, Q427, Q428, Q429, Q430, Q435].join(EOL_));
      break;
    case "tapping":
    case "left-tapping":
    case "right-tapping":
      var Q239 = formatQword("Q239", pitchFormat.format((tool.type == TOOL_TAP_LEFT_HAND ? -1 : 1) * tool.threadPitch), "THREAD PITCH");

      writeBlock(["CYCL DEF 207 " + localize("RIGID TAPPING NEW"), Q200, Q201, Q239, Q203, Q204].join(EOL_));
      break;
    case "tapping-with-chip-breaking":
    case "left-tapping-with-chip-breaking":
    case "right-tapping-with-chip-breaking":
      var Q239 = formatQword("Q239", pitchFormat.format((tool.type == TOOL_TAP_LEFT_HAND ? -1 : 1) * tool.threadPitch), "THREAD PITCH");
      var Q257 = formatQword("Q257", xyzFormat.format(cycle.incrementalDepth), "DEPTH FOR CHIP BRKNG");
      var Q256 = formatQword("Q256", xyzFormat.format((cycle.chipBreakDistance != undefined) ? cycle.chipBreakDistance : machineParameters.chipBreakingDistance), "DIST. FOR CHIP BRKNG");
      var Q336 = formatQword("Q336", angleFormat.format(0), "ANGLE OF SPINDLE");

      writeBlock(["CYCL DEF 209 " + localize("TAPPING W/ CHIP BRKG"), Q200, Q201, Q239, Q203, Q204, Q257, Q256, Q336].join(EOL_));
      break;
    case "reaming":
      Q208 = formatQword("Q208", feedFormat.format(cycle.retractFeedrate), "RETRACTION FEED RATE");

      writeBlock(["CYCL DEF 201 " + localize("REAMING"), Q200, Q201, Q206, Q211, Q208, Q203, Q204].join(EOL_));
      break;
    case "stop-boring":
    case "fine-boring":
      var Q214 = formatQword("Q214", cycleType == "stop-boring" ? 0 : getDisengagementDirection(cycle.shiftDirection), "DISENGAGING DIRECTION");
      var Q336 = formatQword("Q336", angleFormat.format(cycle.compensatedShiftOrientation), "ANGLE OF SPINDLE");

      writeBlock(["CYCL DEF 202 " + localize("BORING"), Q200, Q201, Q206, Q211, Q208, Q203, Q204, Q214, Q336].join(EOL_));
      break;
    case "back-boring":
      var Q249 = formatQword("Q249", xyzFormat.format(cycle.backBoreDistance), "DEPTH REDUCTION");
      var Q250 = formatQword("Q250", xyzFormat.format(cycle.depth), "MATERIAL THICKNESS");
      var Q251 = formatQword("Q251", xyzFormat.format(cycle.shift), "OFF-CENTER DISTANCE");
      var Q252 = formatQword("Q252", xyzFormat.format(0), "TOOL EDGE HEIGHT");
      var Q253 = formatQword("Q253", "MAX", "F PRE-POSITIONING");
      var Q254 = formatQword("Q254", feedFormat.format(cycle.feedrate), "F COUNTERBORING");
      var Q255 = formatQword("Q255", secFormat.format(cycle.dwell), "DWELL AT BOTTOM");
      var Q214 = formatQword("Q214", getDisengagementDirection(cycle.shiftDirection), "DISENGAGING DIRECTION");
      var Q336 = formatQword("Q336", angleFormat.format(cycle.compensatedShiftOrientation), "ANGLE OF SPINDLE");

      writeBlock(["CYCL DEF 204 " + localize("BACK BORING"), Q200, Q249, Q250, Q251, Q252, Q253, Q254, Q255, Q203, Q204, Q214, Q336].join(EOL_));
      break;
    case "boring":
      var Q214 = formatQword("Q214", 0, "DISENGAGING DIRECTION");
      var Q336 = formatQword("Q336", angleFormat.format(cycle.compensatedShiftOrientation), "ANGLE OF SPINDLE");
      Q208 = formatQword("Q208", feedFormat.format(cycle.retractFeedrate), "RETRACTION FEED RATE");

      writeBlock(["CYCL DEF 202 " + localize("BORING"), Q200, Q201, Q206, Q211, Q208, Q203, Q204, Q214, Q336].join(EOL_));
      break;
    case "bore-milling":
      var Q334 = formatQword("Q334", pitchFormat.format(cycle.pitch), "PITCH");
      var Q335 = formatQword("Q335", xyzFormat.format(cycle.diameter), "NOMINAL DIAMETER");
      var Q342 = formatQword("Q342", xyzFormat.format(tool.diameter), "ROUGHING DIAMETER");

      if ((cycle.numberOfSteps != undefined && cycle.numberOfSteps > 1)) {
        expandCurrentCycle = true;
      } else {
        writeBlock(["CYCL DEF 208 " + localize("BORE MILLING"), Q200, Q201, Q206, Q334, Q203, Q204, Q335, Q342].join(EOL_));
      }
      break;
    case "thread-milling":
      if (cycle.numberOfSteps != undefined && cycle.numberOfSteps > 1) {
        expandCurrentCycle = true;
      } else {
        var Q335 = formatQword("Q335", xyzFormat.format(cycle.diameter), "NOMINAL DIAMETER");
        Q201 = formatQword("Q201", xyzFormat.format(-cycle.depth), "THREAD DEPTH");
        Q206 = formatQword("Q206", feedFormat.format(cycle.plungeFeedrate), "FEED RATE FOR PLUNGING");
        var Q239 = formatQword("Q239", pitchFormat.format(cycle.pitch), "PITCH");
        var Q355 = formatQword("Q355", xyzFormat.format(1), "THREADS PER STEP"); // defalut to 1
        var Q253 = formatQword("Q253", feedFormat.format(cycle.feedrate), "F PRE-POSITIONING");
        var Q351 = formatQword("Q351", xyzFormat.format(cycle.direction == "climb" ? 1 : -1), "CLIMB OR UP-CUT");

        writeBlock(["CYCL DEF 262 " + localize("THREAD MILLING"), Q335, Q239, Q201, Q355, Q253, Q351, Q200, Q203, Q204, Q207].join(EOL_));
      }
      break;
    case "circular-pocket-milling":
      if (tool.taperAngle > 0) {
        error(localize("Circular pocket milling is not supported for taper tools."));
      }
      Q202 = formatQword("Q202", xyzFormat.format(cycle.incrementalDepth), "INFEED DEPTH");
      Q206 = formatQword("Q206", feedFormat.format(cycle.plungeFeedrate), "FEED RATE FOR PLUNGING");
      var Q215 = formatQword("Q215", "1", "MACHINE OPERATION");
      var Q223 = formatQword("Q223", xyzFormat.format(cycle.diameter), "CIRCLE DIAMETER");
      var Q368 = formatQword("Q368", xyzFormat.format(0), "FINISHING ALLOWANCE FOR SIDE");
      var Q351 = formatQword("Q351", xyzFormat.format(cycle.direction == "climb" ? 1 : -1), "CLIMB OR UP-CUT");
      var Q369 = formatQword("Q369", xyzFormat.format(0), "FINISHING ALLOWANCE FOR FLOOR");
      var Q338 = formatQword("Q338", "0", "INFEED FOR FINISHING");
      var Q370 = formatQword("Q370", ratioFormat.format(cycle.stepover / (tool.diameter / 2)), "TOOL PATH OVERLAP");
      var Q366 = formatQword("Q366", "0", "PLUNGING");
      var Q385 = formatQword("Q385", feedFormat.format(cycle.feedrate), "FEED RATE FOR FINISHING");

      writeBlock(["CYCL DEF 252 " + localize("CIRCULAR POCKET"), Q215, Q223, Q368, Q207, Q351, Q201, Q202, Q369, Q206, Q338, Q200, Q203, Q204, Q370, Q366, Q385].join(EOL_));
      break;
    default:
      expandCurrentCycle = true;
    }
    if (subprogramsAreSupported()) {
      // place cycle operation in subprogram
      handleCycleSubprogram(new Vector(x, y, z), new Vector(0, 0, 0), false);
      if (subprogramState.incrementalMode) { // set current position to clearance height
        setCyclePosition(cycle.clearance);
      }
    }
  }
  if (cycleExpanded || expandCurrentCycle) {
    if (expandCurrentCycle) {
      if (isTappingCycle()) {
        error(localize("Tapping cycle cannot be expanded."));
      }
      expandCyclePoint(x, y, z);
      return;
    } else {
      cycleNotSupported();
    }
  } else {
    if (subprogramsAreSupported() && subprogramState.incrementalMode) { // set current position to retract height
      setCyclePosition(cycle.retract);
    }
    var hasRepeatPass = cycle.repeatPass != undefined && cycle.repeatPass > 0;
    var words = [];
    if (isPolarModeActive() || ((currentSection.getPolarMode && currentSection.getPolarMode() != POLAR_MODE_OFF) && currentSection.isMultiAxis())) {
      var polarPosition = getPolarPosition(x, y, z);
      setCurrentPositionAndDirection(polarPosition);
      words = ["L", xOutput.format(polarPosition.first.x), yOutput.format(polarPosition.first.y), aOutput.format(polarPosition.second.x),
        bOutput.format(polarPosition.second.y), cOutput.format(polarPosition.second.z), "FMAX", mFormat.format(99)];
    } else {
      words = ["L", xOutput.format(x), yOutput.format(y), "FMAX", mFormat.format(99)];
    }
    writeBlock(words);
    if (hasRepeatPass) {
      writeBlock(words);
    }
    if (subprogramsAreSupported() && subprogramState.incrementalMode) { // set current position to clearance height
      setCyclePosition(cycle.clearance);
    }
  }
}

// Cycle 241 always drills clockwise and its intermediate dwell occurs on the way in.
// Fusion can also drill counterclockwise or dwell while withdrawing from full depth.
function writeExpandedGunDrill(cycle, x, y, z) {
  var direction = tool.clockwise ? COMMAND_SPINDLE_CLOCKWISE : COMMAND_SPINDLE_COUNTERCLOCKWISE;
  var positioningRPM = cycle.positioningSpindleSpeed || tool.spindleRPM;

  setCoolant(COOLANT_OFF);
  if (cycle.stopSpindle) {
    onCommand(COMMAND_STOP_SPINDLE);
  } else {
    onSpindleSpeed(positioningRPM);
    onCommand(direction);
  }
  repositionToCycleClearance(cycle, x, y, z);
  invokeOnRapid(x, y, cycle.clearance);
  invokeOnRapid(x, y, cycle.retract);
  invokeOnLinear(x, y, cycle.stock - cycle.startingDepth, cycle.positioningFeedrate);
  onSpindleSpeed(tool.spindleRPM);
  onCommand(direction);
  setCoolant(tool.coolant);
  if (cycle.spindleSpeedDwell > 0) {
    onDwell(cycle.spindleSpeedDwell);
  }
  invokeOnLinear(x, y, z, cycle.feedrate);
  if (cycle.dwellDepth > 0) {
    invokeOnLinear(x, y, z + cycle.dwellDepth, cycle.feedrate);
  }
  if (cycle.dwell > 0) {
    onDwell(cycle.dwell);
  }
  setCoolant(COOLANT_OFF);
  if (cycle.stopSpindle) {
    onCommand(COMMAND_STOP_SPINDLE);
    forceSpindleSpeed = true;
  } else {
    onSpindleSpeed(positioningRPM);
  }
  invokeOnLinear(x, y, cycle.retract, cycle.retractFeedrate);
  invokeOnRapid(x, y, cycle.clearance);
}

function formatQword(qword, value, comment) {
  return formatWords(qword + "=" + value, formatComment(localize(comment)));
}

// Q429/Q430 each take one numeric M function. Reading the table leaves the
// modal coolant state off, matching the control after each hole.
function getGunDrillCoolant(coolant) {
  if (tool.type == TOOL_PROBE || !getProperty("useCoolant", true)) {
    coolant = COOLANT_OFF;
  }
  for (var i = 0; i < settings.coolant.coolants.length; ++i) {
    var entry = settings.coolant.coolants[i];
    if (entry.id == coolant) {
      var on = coolant == COOLANT_OFF ? entry.off : entry.on;
      if (typeof on == "number" && typeof entry.off == "number") {
        return {on:on, off:entry.off};
      }
      break;
    }
  }
  error(localize("Cycle 241 requires a supported coolant mode with a single on and off M function."));
}

/** Returns the best discrete disengagement direction for the specified direction. */
function getDisengagementDirection(direction) {
  var quadrant = getQuadrant(direction + 45 * Math.PI / 180);
  var disengagementDirection = {0:3, 1:4, 2:1, 3:2}[quadrant];
  if (!disengagementDirection) {
    error(localize("Invalid disengagement direction."));
  }
  return disengagementDirection;
}
// <<<<< INCLUDED FROM include_files/drillCycles_heidenhain.cpi
// >>>>> INCLUDED FROM include_files/probeCycles_heidenhain.cpi
var outputErrorLabel = false;
function writeProbeCycle(cycle, x, y, z) {
  validate(tool.type == TOOL_PROBE, localize("Workpiece probing requires a calibrated workpiece probe tool."));
  var probeGeometry = hasParameter("operation-strategy") && (getParameter("operation-strategy") == "probe_geometry");
  var probeOutputWorkOffset = getParameter("probe-output-work-offset", currentSection.probeWorkOffset);
  var angularMode = currentSection.getProperty("angularAlignment", "fusion");
  if (angularMode != "fusion") {
    validate(cycleType == "probing-x-plane-angle" || cycleType == "probing-y-plane-angle", localize("Angular alignment requires an X or Y angular probing cycle."));
    validate(!cycle.updateToolWear, localize("Angular alignment cannot update tool wear."));
    probeGeometry = angularMode == "measure";
    if (angularMode == "b") {
      validate(!abcFormat.areDifferent(currentWorkPlaneABC.x, toRad(-90)),
        localize("An XY edge can align B only at A-90. At A0 select two face or side-wall points in Inspect Surface."));
      validate(getProperty("indexedProbe403"), localize("Confirm support for tilted Cycle 403 with Q312=0 and enable Indexed Cycle 403 with automatic axis selection."));
      validate(!pendingAngular403 && currentSection.getNumberOfCycles() == 1 && getNumberOfCyclePoints() == 1,
        localize("Use a single unpatterned angular measurement to align B."));
      validateAngularPreset(probeOutputWorkOffset);
    } else if (angularMode == "basic") {
      validate(!state.twpIsActive, localize("Apply basic rotation requires an untilted setup plane."));
      if (!probeOutputWorkOffset) {
        probeOutputWorkOffset = currentSection.workOffset;
      }
    }
  }
  if (cycleType != "probing-z" && !isSameDirection(getRotation().right, new Vector(1, 0, 0))) {
    error(localize("For this probing cycle, align the operation X and Y directions with the indexed table frame."));
    return;
  }
  if (!isSameDirection(machineConfiguration.getSpindleAxis(), currentSection.workPlane.forward)) {
    if (!settings.probing.allowIndexingWCSProbing && currentSection.strategy == "probe" && angularMode != "b" && angularMode != "measure") {
      error(localize("Updating WCS / work offset using probing is only supported by the CNC in the WCS frame."));
    }
  }
  var isMirrored = currentSection.getInternalPatternId && currentSection.getInternalPatternId() != currentSection.getPatternId();
  validate(!isMirrored, "Mirror pattern is not supported for Probing toolpaths.");
  if (currentSection.isPatterned && currentSection.isPatterned()) {
    // probe cycles that cannot be used with patterns
    var unsupportedCycleTypes = ["probing-x", "probing-y", "probing-xy-inner-corner", "probing-xy-outer-corner", "probing-x-plane-angle", "probing-y-plane-angle"];
    if (unsupportedCycleTypes.indexOf(cycleType) > -1 && (!Matrix.diff(new Matrix(), currentSection.workPlane).isZero())) {
      error(subst("Rotary type patterns are not supported for the Probing cycle type '%1'.", cycleType));
    }
  }

  var Q330 = formatQword("Q330", "+0", "TOOL");
  if (cycle.updateToolWear == 1) {
    if (getProperty("toolAsName")) {
      if (cycle.toolDescription.toUpperCase() == "") {
        warning(localize("The description of the tool to be updated is empty. It will not be updated."));
      } else {
        Q330 = formatQword("QS330", "\"" + (cycle.toolDescription.toUpperCase()) + "\"", "TOOL NAME");
      }
    } else {
      Q330 = formatQword("Q330", xyzFormat.format(cycle.toolWearNumber), "TOOL NUMBER");
    }
  }

  var tolerancePosition = cycle.hasPositionalTolerance ? cycle.tolerancePosition : 0;
  var probeClearance = cycle.probeClearance ? cycle.probeClearance : 0;
  var stopOnError = cycle.wrongSizeAction && cycle.wrongSizeAction == "stop-message" || cycle.outOfPositionAction && cycle.outOfPositionAction == "stop-message";
  var approachSign = cycle.approach1 ? approach(cycle.approach1) : 0;
  var probeToleranceSize = cycle.hasSizeTolerance ? cycle.toleranceSize : 0;
  var nominalShift = cycle.hasSizeTolerance && getParameter("operation:isProbingSizeType", 0) ?
    (getParameter("operation:probingUpperToleranceSize", 0) + getParameter("operation:probingLowerToleranceSize", 0)) / 2 : 0;
  var nominalWidth1 = cycle.width1 ? cycle.width1 - nominalShift : 0;
  var nominalWidth2 = cycle.width2 ? cycle.width2 - nominalShift : 0;
  var surfaceCoordinateX = x + approachSign * (probeClearance + tool.diameter / 2);
  var surfaceCoordinateY = y + approachSign * (probeClearance + tool.diameter / 2);
  var surfaceCoordinateZ = z - cycle.depth;
  var nominalCoordinateX = surfaceCoordinateX + approachSign * nominalShift;
  var nominalCoordinateY = surfaceCoordinateY + approachSign * nominalShift;
  var nominalCoordinateZ = surfaceCoordinateZ + approachSign * nominalShift;
  if (probeOutputWorkOffset != 0 && !probeGeometry) {
    currentWorkOffset = undefined; // force WCS output to load the correct datum after the probe WCS cycle
  }
  var QLvalue = undefined;

  // CAM heights refer to the stylus tip. TNC touch cycles position its ball center.
  var Q260 = probeQ(260, Math.max(cycle.clearance, cycle.stock) + tool.diameter / 2, "CLEARANCE HEIGHT");
  var Q261 = formatQword("Q261", xyzFormat.format((z + tool.diameter / 2) - cycle.depth), "MEASURING HEIGHT");
  var Q263 = formatQword("Q263", xyzFormat.format(x), "1ST POINT 1ST AXIS");
  var Q264 = formatQword("Q264", xyzFormat.format(y), "1ST POINT 2ND AXIS");
  var Q267 = formatQword("Q267", xyzFormat.format((approachSign)), "TRAVERSE DIRECTION");
  var Q272 = formatQword("Q272", xyzFormat.format(1), "MEASURING AXIS");
  var Q273 = formatQword("Q273", xyzFormat.format(x), "CENTER IN 1ST AXIS");
  var Q274 = formatQword("Q274", xyzFormat.format(y), "CENTER IN 2ND AXIS");
  var Q279 = formatQword("Q279", xyzFormat.format(tolerancePosition), "TOLERANCE 1ST CENTER");
  var Q280 = formatQword("Q280", xyzFormat.format(tolerancePosition), "TOLERANCE 2ND CENTER");
  var Q281 = formatQword("Q281", xyzFormat.format(cycle.printResults || 0), "MEASURING LOG");
  var Q288 = formatQword("Q288", xyzFormat.format(surfaceCoordinateX + probeToleranceSize), "MAXIMUM DIMENSION");
  var Q289 = formatQword("Q289", xyzFormat.format(surfaceCoordinateX - probeToleranceSize), "MINIMUM DIMENSION");
  var Q301 = formatQword("Q301", xyzFormat.format(1), "MOVE TO CLEARANCE");
  var Q303 = formatQword("Q303", xyzFormat.format(1), "MEAS. VALUE TRANSFER");
  var Q305 = formatQword("Q305", xyzFormat.format(probeOutputWorkOffset), "NUMBER IN TABLE");
  var Q307 = formatQword("Q307", xyzFormat.format(0), "PRESET ROTATION ANG.");
  var Q309 = formatQword("Q309", xyzFormat.format(stopOnError ? 1 : 0), "PGM-STOP IF ERROR");
  var Q310 = formatQword("Q310", xyzFormat.format(0), "OFFS. 2ND MEASUREMNT");
  var Q311 = formatQword("Q311", xyzFormat.format(nominalWidth1), "NOMINAL LENGTH");
  var Q320 = formatQword("Q320", xyzFormat.format(probeClearance), "SET-UP CLEARANCE");
  var Q321 = formatQword("Q321", xyzFormat.format(x), "CENTER IN 1ST AXIS");
  var Q322 = formatQword("Q322", xyzFormat.format(y), "CENTER IN 2ND AXIS");
  var Q328 = formatQword("Q328", xyzFormat.format(x), "STARTNG PNT 1ST AXIS");
  var Q329 = formatQword("Q329", xyzFormat.format(y), "STARTNG PNT 2ND AXIS");
  var Q331 = formatQword("Q331", xyzFormat.format(x), "DATUM");
  var Q332 = formatQword("Q332", xyzFormat.format(y), "DATUM");
  var Q333 = formatQword("Q333", xyzFormat.format(0), "DATUM");
  var Q365 = formatQword("Q365", xyzFormat.format(1), "TYPE OF TRAVERSE");
  var Q380 = formatQword("Q380", xyzFormat.format(0), "REFERENCE ANGLE");
  var Q381 = formatQword("Q381", xyzFormat.format(0), "PROBE IN TS AXIS");
  var Q382 = formatQword("Q382", xyzFormat.format(0), "1ST CO. FOR TS AXIS");
  var Q383 = formatQword("Q383", xyzFormat.format(0), "2ND CO. FOR TS AXIS");
  var Q384 = formatQword("Q384", xyzFormat.format(0), "3RD CO. FOR TS AXIS");
  var Q405 = formatQword("Q405", xyzFormat.format(x), "DATUM");
  var Q423 = formatQword("Q423", xyzFormat.format(4), "NO. OF MEAS. POINTS");

  switch (cycleType) {
  case "probing-x":
    Q333 = formatQword("Q333", xyzFormat.format(nominalCoordinateX), "DATUM");
    Q263 = formatQword("Q263", xyzFormat.format(nominalCoordinateX), "1ST POINT 1ST AXIS");
    if (probeGeometry) {
      writeBlock([("TCH PROBE 427 " + localize("MEASURE COORDINATE")), Q263, Q264, Q261, Q320, Q272, Q267, Q260, Q281, Q288, Q289, Q309, Q330].join(EOL_));
      logFileName = (cycle.printResults > 0) ? "TCHPR427.TXT" : undefined;
    } else {
      writeBlock([("TCH PROBE 419 " + localize("DATUM IN ONE AXIS")), Q263, Q264, Q261, Q320, Q260, Q272, Q267, Q305, Q333, Q303].join(EOL_));
    }
    break;
  case "probing-y":
    Q264 = formatQword("Q264", xyzFormat.format(nominalCoordinateY), "1ST POINT 2ND AXIS");
    Q272 = formatQword("Q272", xyzFormat.format(2), "MEASURING AXIS");
    Q288 = formatQword("Q288", xyzFormat.format(surfaceCoordinateY + probeToleranceSize), "MAXIMUM DIMENSION");
    Q289 = formatQword("Q289", xyzFormat.format(surfaceCoordinateY - probeToleranceSize), "MINIMUM DIMENSION");
    Q333 = formatQword("Q333", xyzFormat.format(nominalCoordinateY), "DATUM");

    if (probeGeometry) {
      writeBlock([("TCH PROBE 427 " + localize("MEASURE COORDINATE")), Q263, Q264, Q261, Q320, Q272, Q267, Q260, Q281, Q288, Q289, Q309, Q330].join(EOL_));
      logFileName = (cycle.printResults > 0) ? "TCHPR427.TXT" : undefined;
    } else {
      writeBlock([("TCH PROBE 419 " + localize("DATUM IN ONE AXIS")), Q263, Q264, Q261, Q320, Q260, Q272, Q267, Q305, Q333, Q303].join(EOL_));
    }
    break;
  case "probing-z":
    Q261 = formatQword("Q261", xyzFormat.format(nominalCoordinateZ), "MEASURING HEIGHT");
    Q272 = formatQword("Q272", xyzFormat.format(3), "MEASURING AXIS");
    Q288 = formatQword("Q288", xyzFormat.format(surfaceCoordinateZ + probeToleranceSize), "MAXIMUM DIMENSION");
    Q289 = formatQword("Q289", xyzFormat.format(surfaceCoordinateZ - probeToleranceSize), "MINIMUM DIMENSION");
    var Q294 = formatQword("Q294", xyzFormat.format(nominalCoordinateZ), "1ST POINT 3RD AXIS");
    Q333 = formatQword("Q333", xyzFormat.format(nominalCoordinateZ), "DATUM");

    if (probeGeometry) {
      writeBlock([("TCH PROBE 427 " + localize("MEASURE COORDINATE")), Q263, Q264, Q261, Q320, Q272, Q267, Q260, Q281, Q288, Q289, Q309, Q330].join(EOL_));
      logFileName = (cycle.printResults > 0) ? "TCHPR427.TXT" : undefined;
    } else {
      writeBlock([("TCH PROBE 417 " + localize("DATUM IN TS AXIS")), Q263, Q264, Q294, Q320, Q260, Q305, Q333, Q303].join(EOL_));
    }
    break;
  case "probing-x-channel":
  case "probing-x-channel-with-island":
  case "probing-y-channel":
  case "probing-y-channel-with-island":
    Q288 = formatQword("Q288", xyzFormat.format(cycle.width1 + probeToleranceSize), "MAXIMUM DIMENSION");
    Q289 = formatQword("Q289", xyzFormat.format(cycle.width1 - probeToleranceSize), "MINIMUM DIMENSION");
    Q301 = formatQword("Q301", xyzFormat.format(cycleType == "probing-x-channel" ? 0 : 1), "MOVE TO CLEARANCE");
    QLvalue = x;
    if (cycleType == "probing-y-channel" || cycleType == "probing-y-channel-with-island") {
      Q272 = formatQword("Q272", xyzFormat.format(2), "MEASURING AXIS");
      Q405 = formatQword("Q405", xyzFormat.format(y), "DATUM");
      Q301 = formatQword("Q301", xyzFormat.format(cycleType == "probing-y-channel" ? 0 : 1), "MOVE TO CLEARANCE");
      QLvalue = y;
    }

    if (probeGeometry) {
      if (validateProbeResult(probeGeometry, QLvalue)) {
        writeBlock("FN 0: Q157=" + xyzFormat.format(QLvalue));
      }
      var slotWords = ["TCH PROBE 425 " + localize("MEASURE INSIDE WIDTH"), Q328, Q329, Q310, Q272, Q261, Q260, Q311, Q288, Q289, Q281, Q309, Q330];
      if (cycleType.indexOf("with-island") >= 0) {
        // Start beside the positive wall; the nominal center can be solid stock.
        var startOffset = nominalWidth1 / 2 - tool.diameter / 2 - probeClearance;
        validate(startOffset > 0, localize("The slot must have room for the probe and its approach clearance."));
        var alongX = cycleType == "probing-x-channel-with-island";
        slotWords[alongX ? 1 : 2] = probeQ(alongX ? 328 : 329, (alongX ? x : y) + startOffset, "PROBE START");
        slotWords.push(Q320, Q301);
      }
      writeBlock(slotWords.join(EOL_));
      logFileName = (cycle.printResults > 0) ? "TCHPR425.TXT" : undefined;
    } else {
      Q311 = formatQword("Q311", xyzFormat.format(nominalWidth1), "SLOT WIDTH");
      writeBlock([("TCH PROBE 408 " + localize("SLOT CENTER REF PT")), Q321, Q322, Q311, Q272, Q261, Q320, Q260, Q301, Q305, Q405, Q303, Q381, Q382, Q383, Q384, Q333].join(EOL_));
    }
    break;
  case "probing-x-wall":
    var Q266 = formatQword("Q266", xyzFormat.format(y), "2ND POINT 2ND AXIS");
    Q288 = formatQword("Q288", xyzFormat.format(cycle.width1 + probeToleranceSize), "MAXIMUM DIMENSION");
    Q289 = formatQword("Q289", xyzFormat.format(cycle.width1 - probeToleranceSize), "MINIMUM DIMENSION");

    if (probeGeometry) {
      var firstPoint = x + (nominalWidth1 / 2);
      var secondPoint = x - (nominalWidth1 / 2);
      Q263 = formatQword("Q263", xyzFormat.format(Math.max(firstPoint, secondPoint)), "1ST POINT 1ST AXIS");
      var Q265 = formatQword("Q265", xyzFormat.format(Math.min(firstPoint, secondPoint)), "2ND POINT 1ST AXIS");
      QLvalue = x;

      if (validateProbeResult(probeGeometry, QLvalue)) {
        writeBlock("FN 0: Q157=" + xyzFormat.format(QLvalue));
      }
      writeBlock([("TCH PROBE 426 " + localize("MEASURE RIDGE WIDTH")), Q263, Q264, Q265, Q266, Q272, Q261, Q320, Q260, Q311, Q288, Q289, Q281, Q309, Q330].join(EOL_));
      logFileName = (cycle.printResults > 0) ? "TCHPR426.TXT" : undefined;
    } else {
      Q311 = formatQword("Q311", xyzFormat.format(nominalWidth1), "RIDGE WIDTH");
      writeBlock([("TCH PROBE 409 " + localize("RIDGE CENTER REF PT")), Q321, Q322, Q311, Q272, Q261, Q320, Q260, Q305, Q405, Q303, Q381, Q382, Q383, Q384, Q333].join(EOL_));
    }
    break;
  case "probing-y-wall":
    var Q265 = formatQword("Q265", xyzFormat.format(x), "2ND POINT 1ST AXIS");
    Q272 = formatQword("Q272", xyzFormat.format(2), "MEASURING AXIS");
    Q288 = formatQword("Q288", xyzFormat.format(cycle.width1 + probeToleranceSize), "MAXIMUM DIMENSION");
    Q289 = formatQword("Q289", xyzFormat.format(cycle.width1 - probeToleranceSize), "MINIMUM DIMENSION");
    Q405 = formatQword("Q405", xyzFormat.format(y), "DATUM");
    QLvalue = y;

    if (probeGeometry) {
      var firstPoint = y + (nominalWidth1 / 2);
      var secondPoint = y - (nominalWidth1 / 2);
      Q264 = formatQword("Q264", xyzFormat.format(Math.max(firstPoint, secondPoint)), "1ST POINT 2ND AXIS");
      var Q266 = formatQword("Q266", xyzFormat.format(Math.min(firstPoint, secondPoint)), "2ND POINT 2ND AXIS");

      if (validateProbeResult(probeGeometry, QLvalue)) {
        writeBlock("FN 0: Q157=" + xyzFormat.format(QLvalue));
      }
      writeBlock([("TCH PROBE 426 " + localize("MEASURE RIDGE WIDTH")), Q263, Q264, Q265, Q266, Q272, Q261, Q320, Q260, Q311, Q288, Q289, Q281, Q309, Q330].join(EOL_));
      logFileName = (cycle.printResults > 0) ? "TCHPR426.TXT" : undefined;
    } else {
      Q311 = formatQword("Q311", xyzFormat.format(nominalWidth1), "RIDGE WIDTH");
      writeBlock([("TCH PROBE 409 " + localize("RIDGE CENTER REF PT")), Q321, Q322, Q311, Q272, Q261, Q320, Q260, Q305, Q405, Q303, Q381, Q382, Q383, Q384, Q333].join(EOL_));
    }
    break;
  case "probing-xy-inner-corner":
  case "probing-xy-outer-corner":
    writeCornerProbe(cycle, x, y, z, probeGeometry, probeOutputWorkOffset);
    break;
  case "probing-xy-pcd-hole":
  case "probing-xy-pcd-hole-with-island":
  case "probing-xy-pcd-boss":
    writePitchCircleProbe(cycle, x, y, z, probeGeometry, probeOutputWorkOffset);
    break;
  case "probing-xy-circular-hole":
  case "probing-xy-circular-hole-with-island":
  case "probing-xy-circular-partial-hole":
  case "probing-xy-circular-partial-hole-with-island":
    var Q262 = formatQword("Q262", xyzFormat.format(nominalWidth1), "NOMINAL DIAMETER");
    var circle = getProbeCircleAngles(cycle);
    var Q325 = probeQ(325, circle.start, "STARTING ANGLE");
    var Q247 = probeQ(247, circle.step, "STEPPING ANGLE");
    Q423 = probeQ(423, circle.count, "NO. OF MEAS. POINTS");
    Q301 = formatQword("Q301", xyzFormat.format(cycleType.indexOf("with-island") >= 0 ? 1 : 0), "MOVE TO CLEARANCE");
    var Q275 = formatQword("Q275", xyzFormat.format(cycle.hasSizeTolerance ? cycle.width1 + probeToleranceSize : 0), "MAXIMUM DIMENSION");
    var Q276 = formatQword("Q276", xyzFormat.format(cycle.hasSizeTolerance ? cycle.width1 - probeToleranceSize : 0), "MINIMUM DIMENSION");

    if (probeGeometry) {
      writeBlock([("TCH PROBE 421 " + localize("MEASURE HOLE")), Q273, Q274, Q262, Q325, Q247, Q261, Q320, Q260, Q301, Q275, Q276, Q279, Q280, Q281, Q309, Q330, Q423, Q365].join(EOL_));
      logFileName = (cycle.printResults > 0) ? "TCHPR421.TXT" : undefined;
    } else {
      Q262 = formatQword("Q262", xyzFormat.format(nominalWidth1), "NOMINAL DIAMETER");
      writeBlock([("TCH PROBE 412 " + localize("DATUM INSIDE CIRCLE")), Q321, Q322, Q262, Q325, Q247, Q261, Q320, Q260, Q301, Q305, Q331, Q332, Q303, Q381, Q382, Q383, Q384, Q333, Q423, Q365].join(EOL_));
    }
    break;
  case "probing-xy-rectangular-hole":
  case "probing-xy-rectangular-hole-with-island":
    var Q282 = formatQword("Q282", xyzFormat.format(nominalWidth1), "1ST SIDE LENGTH");
    var Q283 = formatQword("Q283", xyzFormat.format(nominalWidth2), "2ND SIDE LENGTH");
    Q301 = formatQword("Q301", xyzFormat.format(cycleType == "probing-xy-rectangular-hole" ? 0 : 1), "MOVE TO CLEARANCE");
    var Q284 = formatQword("Q284", xyzFormat.format(cycle.width1 + probeToleranceSize), "MAX. LIMIT 1ST SIDE");
    var Q285 = formatQword("Q285", xyzFormat.format(cycle.width1 - probeToleranceSize), "MIN. LIMIT 1ST SIDE");
    var Q286 = formatQword("Q286", xyzFormat.format(cycle.width2 + probeToleranceSize), "MAX. LIMIT 2ND SIDE");
    var Q287 = formatQword("Q287", xyzFormat.format(cycle.width2 - probeToleranceSize), "MIN. LIMIT 2ND SIDE");

    if (probeGeometry) {
      writeBlock([("TCH PROBE 423 " + localize("MEAS. RECTAN. INSIDE")), Q273, Q274, Q282, Q283, Q261, Q320, Q260, Q301, Q284, Q285, Q286, Q287, Q279, Q280, Q281, Q309, Q330].join(EOL_));
      logFileName = (cycle.printResults > 0) ? "TCHPR423.TXT" : undefined;
    } else {
      var Q323 = formatQword("Q323", xyzFormat.format(nominalWidth1), "FIRST SIDE LENGTH");
      var Q324 = formatQword("Q324", xyzFormat.format(nominalWidth2), "2ND SIDE LENGTH");
      writeBlock([("TCH PROBE 410 " + localize("DATUM INSIDE RECTAN.")), Q321, Q322, Q323, Q324, Q261, Q320, Q260, Q301, Q305, Q331, Q332, Q303, Q381, Q382, Q383, Q384, Q333].join(EOL_));
    }
    break;
  case "probing-xy-circular-boss":
  case "probing-xy-circular-partial-boss":
    var Q262 = formatQword("Q262", xyzFormat.format(nominalWidth1), "NOMINAL DIAMETER");
    var circle = getProbeCircleAngles(cycle);
    var Q325 = probeQ(325, circle.start, "STARTING ANGLE");
    var Q247 = probeQ(247, circle.step, "STEPPING ANGLE");
    Q423 = probeQ(423, circle.count, "NO. OF MEAS. POINTS");
    var Q277 = formatQword("Q277", xyzFormat.format(cycle.hasSizeTolerance ? cycle.width1 + probeToleranceSize : 0), "MAXIMUM DIMENSION");
    var Q278 = formatQword("Q278", xyzFormat.format(cycle.hasSizeTolerance ? cycle.width1 - probeToleranceSize : 0), "MINIMUM DIMENSION");

    if (probeGeometry) {
      writeBlock([("TCH PROBE 422 " + localize("MEAS. CIRCLE OUTSIDE")), Q273, Q274, Q262, Q325, Q247, Q261, Q320, Q260, Q301, Q277, Q278, Q279, Q280, Q281, Q309, Q330, Q423, Q365].join(EOL_));
      logFileName = (cycle.printResults > 0) ? "TCHPR422.TXT" : undefined;
    } else {
      writeBlock([("TCH PROBE 413 " + localize("DATUM OUTSIDE CIRCLE")), Q321, Q322, Q262, Q325, Q247, Q261, Q320, Q260, Q301, Q305, Q331, Q332, Q303, Q381, Q382, Q383, Q384, Q333, Q423, Q365].join(EOL_));
    }
    break;
  case "probing-xy-rectangular-boss":
    var Q282 = formatQword("Q282", xyzFormat.format(nominalWidth1), "1ST SIDE LENGTH");
    var Q283 = formatQword("Q283", xyzFormat.format(nominalWidth2), "2ND SIDE LENGTH");
    var Q284 = formatQword("Q284", xyzFormat.format(cycle.width1 + probeToleranceSize), "MAX. LIMIT 1ST SIDE");
    var Q285 = formatQword("Q285", xyzFormat.format(cycle.width1 - probeToleranceSize), "MIN. LIMIT 1ST SIDE");
    var Q286 = formatQword("Q286", xyzFormat.format(cycle.width2 + probeToleranceSize), "MAX. LIMIT 2ND SIDE");
    var Q287 = formatQword("Q287", xyzFormat.format(cycle.width2 - probeToleranceSize), "MIN. LIMIT 2ND SIDE");

    if (probeGeometry) {
      writeBlock([("TCH PROBE 424 " + localize("MEAS. RECTAN. OUTS.")), Q273, Q274, Q282, Q283, Q261, Q320, Q260, Q301, Q284, Q285, Q286, Q287, Q279, Q280, Q281, Q309, Q330].join(EOL_));
      logFileName = (cycle.printResults > 0) ? "TCHPR424.TXT" : undefined;
    } else {
      var Q323 = formatQword("Q323", xyzFormat.format(nominalWidth1), "FIRST SIDE LENGTH");
      var Q324 = formatQword("Q324", xyzFormat.format(nominalWidth2), "2ND SIDE LENGTH");
      writeBlock([("TCH PROBE 411 " + localize("DATUM OUTS. RECTAN.")), Q321, Q322, Q323, Q324, Q261, Q320, Q260, Q301, Q305, Q331, Q332, Q303, Q381, Q382, Q383, Q384, Q333].join(EOL_));
    }
    break;
  case "probing-x-plane-angle":
  case "probing-y-plane-angle":
    var alongY = cycleType == "probing-x-plane-angle";
    var half = cycle.probeSpacing / 2;
    // Keep the legacy point order for existing operations. Explicit settings
    // use a positive baseline, so a square edge has reference 0 or +90.
    var stepY = angularMode == "fusion" ? half : -half;
    Q263 = probeQ(263, alongY ? surfaceCoordinateX : x - half, "1ST POINT 1ST AXIS");
    Q264 = probeQ(264, alongY ? y + stepY : surfaceCoordinateY, "1ST POINT 2ND AXIS");
    var Q265 = probeQ(265, alongY ? surfaceCoordinateX : x + half, "2ND POINT 1ST AXIS");
    var Q266 = probeQ(266, alongY ? y - stepY : surfaceCoordinateY, "2ND POINT 2ND AXIS");
    Q272 = probeQ(272, alongY ? 1 : 2, "MEASURING AXIS");
    var points = [Q263, Q264, Q265, Q266, Q272, Q267, Q261, Q320, Q260, Q301];
    var reference = alongY ? 90 : 0;
    if (angularMode != "fusion") {
      validate(half > 0 && xyzFormat.areDifferent(2 * half, 0), localize("Use positive spacing between the angular contacts."));
      validate(cycle.nominalAngle == undefined || Math.abs(Math.sin(toRad(cycle.nominalAngle - reference))) < 1e-6,
        localize("Explicit angular alignment requires a nominal edge along X or Y of the posted probing frame."));
    }
    var compensation = angularMode == "fusion" ? getCompensationAxis() : (angularMode == "b" ? 0 : -1);
    var checkAngle = angularMode != "fusion" && cycle.angleAskewAction == "stop-message";
    if (probeGeometry || checkAngle || (angularMode != "fusion" && cycle.printResults)) {
      writeBlock(["TCH PROBE 420 " + localize("MEASURE ANGLE")].concat(points, [Q281]).join(EOL_));
      logFileName = (cycle.printResults > 0) ? "TCHPR420.TXT" : undefined;
      if (angularMode != "fusion") {
        writeBlock("Q150 = ATAN ( TAN ( Q150 - " + reference + " ) )", formatComment("SIGNED EDGE ANGLE ERROR DEG"));
        if (checkAngle) {
          validate(isFinite(cycle.toleranceAngle) && cycle.toleranceAngle >= 0, localize("Specify a nonnegative angular tolerance."));
          writeBlock("QL61 = ABS ( Q150 )");
          writeBlock('FN 11: IF QL61 GT', cycle.toleranceAngle.toFixed(3), 'GOTO LBL "ERROR_OUT_OF_TOLERANCE"');
          outputErrorLabel = true;
        }
      }
    }
    if (probeGeometry) {
      break;
    }
    if (compensation < 0) {
      if (angularMode == "basic") {
        Q307 = probeQ(307, reference, "PRESET ROTATION ANG.");
      }
      writeBlock(["TCH PROBE 400 " + localize("BASIC ROTATION")].concat(points, [Q307, Q305]).join(EOL_));
    } else {
      if (angularMode == "b") {
        Q305 = probeQ(305, currentSection.workOffset, "SETUP PRESET");
        Q380 = probeQ(380, reference, "REFERENCE ANGLE");
      }
      var rotaryCycle = ["TCH PROBE 403 " + localize("ROT IN ROTARY AXIS")].concat(points,
        [probeQ(312, compensation, "COMPENSATION AXIS"), probeQ(337, 1, "SET TO ZERO"), Q305, Q303, Q380]);
      if (angularMode == "b") {
        pendingAngular403 = rotaryCycle;
      } else {
        writeBlock(rotaryCycle.join(EOL_));
      }
    }
    break;
  default:
    cycleNotSupported();
  }
  if (validateProbeResult(probeGeometry, QLvalue)) {
    writeBlock("FN 1: QL1 =", xyzFormat.format(QLvalue), "+", xyzFormat.format(tolerancePosition), formatComment("UPPER POSITION"));
    writeBlock("FN 2: QL2 =", xyzFormat.format(QLvalue), "-", xyzFormat.format(tolerancePosition), formatComment("LOWER POSITION"));
    writeBlock("FN 11: IF Q157 GT QL1 GOTO LBL \"ERROR_OUT_OF_TOLERANCE\"");
    writeBlock("FN 12: IF Q157 LT QL2 GOTO LBL \"ERROR_OUT_OF_TOLERANCE\"");
    outputErrorLabel = true;
  }
}

function probeQ(number, value, description) {
  return formatQword("Q" + number, xyzFormat.format(value), description);
}

// Fusion supplies three absolute angles in degrees. The TNC uses a signed step.
function getProbeCircleAngles(cycle) {
  if (cycleType.indexOf("-partial-") < 0) {
    return {start:0, step:90, count:4};
  }
  validate(!cycle.updateToolWear || ((!cycle.toolWearUpdateThreshold) && (cycle.toolWearErrorCorrection == undefined || cycle.toolWearErrorCorrection == 100)),
    localize("The TNC partial-circle cycle supports full tool wear correction with zero update threshold."));
  var step = signedProbeAngle(cycle.partialCircleAngleB - cycle.partialCircleAngleA);
  var nextStep = signedProbeAngle(cycle.partialCircleAngleC - cycle.partialCircleAngleB);
  validate(Math.abs(step - nextStep) < 0.0001 && Math.abs(step) >= 5 - 0.00001 && Math.abs(step) <= 120 + 0.00001,
    localize("Select three equally spaced probe points 5 to 120 degrees apart for an iTNC partial circle."));
  return {start:signedProbeAngle(cycle.partialCircleAngleA), step:step, count:3};
}

function signedProbeAngle(degrees) {
  return ((degrees % 360 + 540) % 360) - 180;
}

function writeCornerProbe(cycle, x, y, z, measure, preset) {
  var sx = approach(cycle.approach1);
  var sy = approach(cycle.approach2);
  var offset = cycle.probeClearance + tool.diameter / 2;
  var cx = x + sx * offset;
  var cy = y + sy * offset;
  var outer = cycleType == "probing-xy-outer-corner";
  var alongX = outer ? sx : -sx;
  var alongY = outer ? sy : -sy;
  var spacing = cycle.probeSpacing || 0;
  var height = probeQ(261, z - cycle.depth + tool.diameter / 2, "MEASURING HEIGHT");
  var safety = probeQ(320, cycle.probeClearance, "SET-UP CLEARANCE");
  var clearance = probeQ(260, Math.max(cycle.clearance, cycle.stock) + tool.diameter / 2, "CLEARANCE HEIGHT");
  var target = probeQ(305, preset, "NUMBER IN PRESET TABLE");
  var transfer = probeQ(303, 1, "WRITE PRESET");
  validate(!cycle.updateToolWear, localize("A corner has two independent position errors. Disable Update Tool Wear, or probe one face to update a cutter."));
  validate(spacing >= 0, localize("Corner probing requires nonnegative contact spacing."));
  var checkPosition = cycle.outOfPositionAction == "stop-message";
  if (!measure && (checkPosition || cycle.angleAskewAction == "stop-message" || cycle.printResults)) {
    // Check both faces and write any requested logs before changing either preset axis.
    writeCornerProbe(cycle, x, y, z, true, preset);
  }
  if (spacing > 0 && !measure) {
    // 414 determines the outer corner from the two face coordinates. 415
    // takes the nominal inner corner and its pocket quadrant (iTNC 530).
    var args = outer ? [
      "TCH PROBE 414 DATUM OUTSIDE CORNER", probeQ(263, cx + alongX * offset, "FIRST POINT X"), probeQ(264, cy, "FIRST POINT Y"),
      probeQ(326, spacing, "SPACING IN X"), probeQ(296, cx, "THIRD POINT X"), probeQ(297, cy + alongY * offset, "THIRD POINT Y"),
      probeQ(327, spacing, "SPACING IN Y")
    ] : [
      "TCH PROBE 415 DATUM INSIDE CORNER", probeQ(263, cx, "CORNER X"), probeQ(264, cy, "CORNER Y"),
      probeQ(326, spacing, "SPACING IN X"), probeQ(327, spacing, "SPACING IN Y"),
      probeQ(308, sy < 0 ? (sx < 0 ? 1 : 2) : (sx < 0 ? 4 : 3), "CORNER")
    ];
    writeBlock(args.concat([height, safety, clearance, probeQ(301, 1, "MOVE TO CLEARANCE"), probeQ(304, 1, "BASIC ROTATION"),
      target, probeQ(331, cx, "DATUM X"), probeQ(332, cy, "DATUM Y"), transfer, probeQ(381, 0, "PROBE IN TS AXIS"),
      probeQ(382, 0, "X FOR TS AXIS"), probeQ(383, 0, "Y FOR TS AXIS"), probeQ(384, 0, "Z FOR TS AXIS"), probeQ(333, 0, "DATUM Z")]).join(EOL_));
    return;
  }
  if (!spacing) {
    validate(cycle.angleAskewAction != "stop-message", localize("A two-point corner cannot measure angular misalignment."));
  }
  for (var axis = 1; axis <= 2; ++axis) {
    var nominal = axis == 1 ? cx : cy;
    var measuringAxis = probeQ(272, axis, "MEASURING AXIS");
    var direction = probeQ(267, axis == 1 ? sx : sy, "TRAVERSE DIRECTION");
    var contacts = spacing > 0 ? 2 : 1;
    for (var i = 0; i < contacts; ++i) {
      var alongFace = offset + i * spacing;
      var position = [probeQ(263, axis == 1 ? cx : cx + alongX * alongFace, "CONTACT X"),
        probeQ(264, axis == 2 ? cy : cy + alongY * alongFace, "CONTACT Y")];
      if (measure) {
        // For a four-contact inspection, compare the fitted corner with its
        // nominal after all contacts. Individual touches are on angled faces.
        var limit = !spacing && cycle.hasPositionalTolerance;
        writeBlock(["TCH PROBE 427 MEASURE COORDINATE"].concat(position, [height, safety, measuringAxis, direction, clearance,
          probeQ(281, spacing ? 0 : (cycle.printResults || 0), "MEASURING LOG"), probeQ(288, limit ? nominal + cycle.tolerancePosition : 0, "MAXIMUM"),
          probeQ(289, limit ? nominal - cycle.tolerancePosition : 0, "MINIMUM"), probeQ(309, !spacing && checkPosition ? 1 : 0, "PGM STOP IF ERROR"),
          probeQ(330, 0, "TOOL")]).join(EOL_));
        writeBlock("FN 0: QL" + (30 + (axis - 1) * 2 + i) + " = Q160");
        if (cycle.printResults && !spacing) {
          saveProbeLog("TCHPR427.TXT", axis == 1 ? "_X" : "_Y");
        }
      }
      if (!measure) {
        writeBlock(["TCH PROBE 419 DATUM IN ONE AXIS"].concat(position, [height, safety, clearance, measuringAxis, direction, target,
          probeQ(333, nominal, "DATUM"), transfer]).join(EOL_));
        if (axis == 1 && preset && preset != currentSection.workOffset) {
          // Cycle 419 requires the new row to be active before it adds the second axis.
          writeBlock(["CYCL DEF 247 DATUM SETTING", probeQ(339, preset, "DATUM NUMBER")].join(EOL_));
        }
      }
    }
  }
  if (measure && !spacing) {
    writeBlock("FN 0: Q151 = QL30");
    writeBlock("FN 0: Q152 = QL32");
  } else if (measure) {
    // Fit x = mx*y + ax and y = my*x + ay relative to the nominal corner,
    // then solve the two lines for their intersection without writing a preset.
    writeBlock("QL34 = ( QL31 - QL30 ) /", xyzFormat.format(alongY * spacing));
    writeBlock("QL35 = ( QL33 - QL32 ) /", xyzFormat.format(alongX * spacing));
    writeBlock("QL36 = QL30 -", xyzFormat.format(cx), "- QL34 *", xyzFormat.format(alongY * offset));
    writeBlock("QL37 = QL32 -", xyzFormat.format(cy), "- QL35 *", xyzFormat.format(alongX * offset));
    writeBlock("QL38 = 1 - QL34 * QL35");
    writeBlock("QL39 = ABS ( QL38 )");
    writeBlock('FN 12: IF QL39 LT +0.0001 GOTO LBL "ERROR_OUT_OF_TOLERANCE"');
    outputErrorLabel = true;
    writeBlock("QL39 = ( QL36 + QL34 * QL37 ) / QL38");
    writeBlock("Q151 =", xyzFormat.format(cx), "+ QL39");
    writeBlock("Q152 =", xyzFormat.format(cy), "+ QL37 + QL35 * QL39");
    if (cycle.printResults) {
      writeFittedProbeReport(cx, cy);
    }
    if (checkPosition) {
      checkProbeLimits("Q151", cx, cycle.tolerancePosition);
      checkProbeLimits("Q152", cy, cycle.tolerancePosition);
    }
    if (cycle.angleAskewAction == "stop-message") {
      validate(cycle.toleranceAngle >= 0 && cycle.toleranceAngle < 90, localize("Corner angular tolerance must be below 90 degrees."));
      var slopeLimit = Math.tan(toRad(cycle.toleranceAngle));
      checkProbeLimits("QL34", 0, slopeLimit);
      checkProbeLimits("QL35", 0, slopeLimit);
    }
  }
}

function writePitchCircleProbe(cycle, x, y, z, measure, preset) {
  var count = cycle.numberOfSubfeatures;
  var hole = cycleType == "probing-xy-pcd-hole";
  var diameter = cycle.widthPCD;
  var height = probeQ(261, z - cycle.depth + tool.diameter / 2, "MEASURING HEIGHT");
  var clearance = probeQ(260, Math.max(cycle.clearance, cycle.stock) + tool.diameter / 2, "CLEARANCE HEIGHT");
  validate(!cycle.updateToolWear, localize("The pitch circle locates separate features. Disable cutter wear compensation for this measurement."));
  validate(count >= 3 && Math.floor(count) == count && diameter > 0 && cycle.widthFeature > 0, localize("A pitch circle needs at least three features and positive feature and pitch diameters."));
  if (hole && (count == 3 || (!measure && count == 4))) {
    if (!measure && (cycle.printResults || cycle.outOfPositionAction == "stop-message" || cycle.wrongSizeAction == "stop-message")) {
      writePitchCircleProbe(cycle, x, y, z, true, preset);
    }
    var words;
    if (count == 4) {
      words = ["TCH PROBE 418 DATUM FROM 4 HOLES"];
      var coordinates = [268, 270, 316, 318];
      for (var i = 0; i < 4; ++i) {
        // Cycle 418 intersects holes 1/3 and 2/4. Supply the holes in angular order.
        var theta = toRad(cycle.pcdStartingAngle + i * 90);
        words.push(probeQ(coordinates[i], x + diameter / 2 * Math.cos(theta), "HOLE CENTER X"),
          probeQ(coordinates[i] + 1, y + diameter / 2 * Math.sin(theta), "HOLE CENTER Y"));
      }
    } else {
      var words = [measure ? "TCH PROBE 430 MEAS. BOLT HOLE CIRC" : "TCH PROBE 416 DATUM CIRCLE CENTER",
        probeQ(273, x, "CENTER IN X"), probeQ(274, y, "CENTER IN Y"), probeQ(262, diameter, "PITCH DIAMETER")];
      for (var i = 0; i < 3; ++i) {
        words.push(probeQ(291 + i, signedProbeAngle(cycle.pcdStartingAngle + i * 120), "HOLE ANGLE"));
      }
    }
    words.push(height, clearance);
    if (measure) {
      words = words.concat([probeQ(288, cycle.hasSizeTolerance ? diameter + cycle.toleranceSize : 0, "MAXIMUM DIAMETER"),
        probeQ(289, cycle.hasSizeTolerance ? diameter - cycle.toleranceSize : 0, "MINIMUM DIAMETER"),
        probeQ(279, cycle.hasPositionalTolerance ? cycle.tolerancePosition : 0, "TOLERANCE X"),
        probeQ(280, cycle.hasPositionalTolerance ? cycle.tolerancePosition : 0, "TOLERANCE Y"),
        probeQ(281, cycle.printResults || 0, "MEASURING LOG"),
        probeQ(309, 0, "PGM STOP IF ERROR"), probeQ(330, 0, "TOOL")]);
      logFileName = cycle.printResults ? "TCHPR430.TXT" : undefined;
    } else {
      words = words.concat([probeQ(305, preset, "NUMBER IN PRESET TABLE"), probeQ(331, x, "DATUM X"), probeQ(332, y, "DATUM Y"),
        probeQ(303, 1, "WRITE PRESET"), probeQ(381, 0, "PROBE IN TS AXIS"), probeQ(382, 0, "X FOR TS AXIS"),
        probeQ(383, 0, "Y FOR TS AXIS"), probeQ(384, 0, "Z FOR TS AXIS"), probeQ(333, 0, "DATUM Z")]);
    }
    writeBlock(words.join(EOL_));
    if (measure) {
      checkPitchCircleTolerance(cycle, x, y);
    }
    return;
  }
  validate(measure, localize("Use three or four plain holes for a pitch-circle datum. Other pitch-circle patterns support geometry measurement."));
  if (count > 4) {
    for (var sum = 40; sum <= 46; ++sum) {
      writeBlock("FN 0: QL" + sum + " = +0");
    }
  }
  var boss = cycleType == "probing-xy-pcd-boss";
  for (var i = 0; i < count; ++i) {
    var angle = toRad(cycle.pcdStartingAngle + i * 360 / count);
    writeBlock([boss ? "TCH PROBE 422 MEAS. CIRCLE OUTSIDE" : "TCH PROBE 421 MEASURE HOLE",
      probeQ(273, x + diameter / 2 * Math.cos(angle), "FEATURE CENTER X"), probeQ(274, y + diameter / 2 * Math.sin(angle), "FEATURE CENTER Y"),
      probeQ(262, cycle.widthFeature, "FEATURE DIAMETER"), probeQ(325, 0, "STARTING ANGLE"), probeQ(247, 90, "STEPPING ANGLE"),
      height, probeQ(320, cycle.probeClearance, "SET-UP CLEARANCE"), clearance, probeQ(301, 1, "MOVE TO CLEARANCE"),
      probeQ(boss ? 277 : 275, 0, "MAXIMUM"), probeQ(boss ? 278 : 276, 0, "MINIMUM"),
      probeQ(279, 0, "TOLERANCE X"), probeQ(280, 0, "TOLERANCE Y"), probeQ(281, 0, "MEASURING LOG"),
      probeQ(309, 0, "PGM STOP IF ERROR"), probeQ(330, 0, "TOOL"), probeQ(423, 4, "NO. OF MEAS. POINTS"), probeQ(365, 1, "TYPE OF TRAVERSE")].join(EOL_));
    if (count <= 4) {
      writeBlock("FN 0: QL" + (30 + 2 * i) + " = Q151");
      writeBlock("FN 0: QL" + (31 + 2 * i) + " = Q152");
    } else {
      accumulatePitchCirclePoint(x, y);
    }
  }
  if (count <= 4) {
    writeBlock((count == 3 ? "FN 23:" : "FN 24:"), "Q151 = CDATA QL30");
    writeBlock("FN 3: Q153 = Q153 * +2", formatComment("PITCH DIAMETER"));
  } else {
    fitPitchCircle(x, y, count);
  }
  if (cycle.printResults) {
    writeFittedProbeReport(x, y, diameter);
  }
  checkPitchCircleTolerance(cycle, x, y);
}

function writeFittedProbeReport(x, y, diameter) {
  var pitchCircle = diameter != undefined;
  var name = pitchCircle ? "G550_PCD.A" : "G550_CORNER.A";
  var mask = [pitchCircle ? '"PITCH CIRCLE MEASUREMENT";' : '"CORNER MEASUREMENT";', '"PROGRAM: %S",CALL_PATH;',
    '"DATE: %2d-%2d-%4d",DAY,MONTH,YEAR4;', '"X = %12.4LF   DEVIATION X = %12.4LF",Q151,Q161;',
    '"Y = %12.4LF   DEVIATION Y = %12.4LF",Q152,Q162;'];
  if (pitchCircle) {
    mask.push('"DIAMETER = %12.4LF   DEVIATION D = %12.4LF",Q153,Q163;');
  }
  mask.push('M_CLOSE;');
  writeProbePrintMask(name, mask);
  var suffix = (pitchCircle ? "_PCD" : "_COR") + (currentSection.getId() + 1) + ".TXT";
  var result = (programName || "G550").replace(/[^a-zA-Z0-9_]/g, "_").substring(0, 25 - suffix.length) + suffix;
  var maskPath = "TNC:\\AUTODESK\\" + name;
  writeComment("PROBE REPORT FORMAT: " + maskPath);
  writeBlock("FN 2: Q161 = Q151 -", xyzFormat.format(x));
  writeBlock("FN 2: Q162 = Q152 -", xyzFormat.format(y));
  if (pitchCircle) {
    writeBlock("FN 2: Q163 = Q153 -", xyzFormat.format(diameter));
  }
  writeBlock("FN 16: F-PRINT", maskPath, "/", result);
}

function writeProbePrintMask(name, lines) {
  var path = FileSystem.getCombinedPath(FileSystem.getFolderPath(getOutputPath()), name);
  if (FileSystem.isFile(path)) {
    validate(loadText(path, "utf-8").replace(/\r\n?/g, "\n").trim() == lines.join("\n"),
      subst(localize("The NC output folder contains a different %1. Select a separate folder to generate the probe report format."), name));
    return;
  }
  var file = new TextFile(path, true, "ansi");
  for (var i = 0; i < lines.length; ++i) {
    file.writeln(lines[i]);
  }
  file.close();
}

// The control fits 3 or 4 centers with FN 23/24. For more features, fit all
// measured centers to x*x+y*y = a*x+b*y+c in coordinates about the nominal
// center. QL40..46 accumulate x, y, xx, xy, yy, x*(xx+yy), y*(xx+yy).
function accumulatePitchCirclePoint(x, y) {
  writeBlock("QL47 = Q151 -", xyzFormat.format(x));
  writeBlock("QL48 = Q152 -", xyzFormat.format(y));
  writeBlock("QL49 = QL47 * QL47 + QL48 * QL48");
  writeBlock("QL40 = QL40 + QL47");
  writeBlock("QL41 = QL41 + QL48");
  writeBlock("QL42 = QL42 + QL47 * QL47");
  writeBlock("QL43 = QL43 + QL47 * QL48");
  writeBlock("QL44 = QL44 + QL48 * QL48");
  writeBlock("QL45 = QL45 + QL47 * QL49");
  writeBlock("QL46 = QL46 + QL48 * QL49");
}

function fitPitchCircle(x, y, count) {
  // Eliminate c using the sample means, then solve the 2x2 system for a,b.
  writeBlock("QL50 = QL42 - QL40 * QL40 /", count);
  writeBlock("QL51 = QL43 - QL40 * QL41 /", count);
  writeBlock("QL52 = QL44 - QL41 * QL41 /", count);
  writeBlock("QL53 = QL45 - QL40 * ( QL42 + QL44 ) /", count);
  writeBlock("QL54 = QL46 - QL41 * ( QL42 + QL44 ) /", count);
  writeBlock("QL55 = QL50 * QL52 - QL51 * QL51");
  writeBlock('FN 9: IF QL55 EQU +0 GOTO LBL "ERROR_OUT_OF_TOLERANCE"');
  writeBlock('FN 12: IF QL55 LT +0 GOTO LBL "ERROR_OUT_OF_TOLERANCE"');
  outputErrorLabel = true;
  writeBlock("QL56 = ( QL53 * QL52 - QL54 * QL51 ) / QL55");
  writeBlock("QL57 = ( QL50 * QL54 - QL51 * QL53 ) / QL55");
  writeBlock("QL58 = ( QL42 + QL44 - QL56 * QL40 - QL57 * QL41 ) /", count);
  writeBlock("Q151 =", xyzFormat.format(x), "+ QL56 / 2");
  writeBlock("Q152 =", xyzFormat.format(y), "+ QL57 / 2");
  writeBlock("Q153 = SQRT ( QL56 * QL56 + QL57 * QL57 + 4 * QL58 )");
}

function checkPitchCircleTolerance(cycle, x, y) {
  if (cycle.outOfPositionAction == "stop-message") {
    checkProbeLimits("Q151", x, cycle.tolerancePosition);
    checkProbeLimits("Q152", y, cycle.tolerancePosition);
  }
  if (cycle.wrongSizeAction == "stop-message") {
    checkProbeLimits("Q153", cycle.widthPCD, cycle.toleranceSize);
  }
}

function checkProbeLimits(parameter, nominal, tolerance) {
  writeBlock("FN 11: IF", parameter, "GT", txyzFormat.format(nominal + tolerance), 'GOTO LBL "ERROR_OUT_OF_TOLERANCE"');
  writeBlock("FN 12: IF", parameter, "LT", txyzFormat.format(nominal - tolerance), 'GOTO LBL "ERROR_OUT_OF_TOLERANCE"');
  outputErrorLabel = true;
}

function validateProbeResult(probeGeometry, QLvalue) {
  return probeGeometry && QLvalue != undefined && (cycle.outOfPositionAction && cycle.outOfPositionAction == "stop-message");
}

function validateAngularPreset(target) {
  validate(currentSection.workOffset > 0 && (target == 0 || target == currentSection.workOffset),
    localize("Align B axis requires a numbered setup preset and the same probing output preset."));
  validate(sameTablePosition(currentWorkPlaneABC, new Vector(currentWorkPlaneABC.x, 0, 0)),
    localize("Start Align B axis at programmed B0. The alignment establishes B zero in the setup preset."));
}

var checkSideAlignment = false;
var checkAngularPreset = false;
var pendingAngular403;
var angularSurfacePauseWritten = false;

function runAngular403(words) {
  writeBlock(mFormat.format(45), formatComment("UNCLAMP B"));
  writeBlock(words.join(EOL_));
  writeBlock(mFormat.format(65), formatComment("CLAMP B"));
  state.retractedZ = false;
  finishAngularAlignment();
}

function finishAngularAlignment() {
  // Retract before loading the modified preset.
  writeRetract(Z);
  currentWorkOffset = undefined;
  writeWCS();
  writeBlock("FN 20: WAIT FOR SYNC");
  writeBlock("FN 18: SYSREAD QL63 = ID270 NR1 IDX5");
  writeBlock("QL61 = ABS ( QL63 )");
  writeBlock("QL61 = ABS ( QL61 - 360 * INT ( ( QL61 + 180 ) / 360 ) )");
  writeBlock('FN 11: IF QL61 GT +0.001 GOTO LBL "B_ALIGNMENT_PRESET"');
  checkAngularPreset = true;
  forceWorkPlane();
  forceAny();
}

function measureAngularSurfacePair(points, face, clearance, baseline) {
  for (var j = 0; j < points.length; ++j) {
    var pt = points[j];
    var coordinate = face ? pt.p.z : pt.p.x;
    // Inspection limits are signed distances along the outward surface normal.
    var upper = getParameter("operation:inspectUpperTolerance", 0);
    var lower = getParameter("operation:inspectLowerTolerance", 0);
    var low = coordinate + Math.min(-pt.sign * upper, -pt.sign * lower);
    var high = coordinate + Math.max(-pt.sign * upper, -pt.sign * lower);
    writeBlock(["TCH PROBE 427 MEASURE COORDINATE", probeQ(263, pt.p.x, "1ST POINT 1ST AXIS"),
      probeQ(264, pt.p.y, "1ST POINT 2ND AXIS"), probeQ(261, pt.p.z, "MEASURING HEIGHT"),
      probeQ(320, pt.clearance, "SET-UP CLEARANCE"), probeQ(272, pt.axis, "MEASURING AXIS"),
      probeQ(267, pt.sign, "TRAVERSE DIRECTION"), probeQ(260, clearance, "CLEARANCE HEIGHT"),
      probeQ(281, 0, "MEASURING LOG"), probeQ(288, pt.stop ? high : 0, "MAXIMUM DIMENSION"),
      probeQ(289, pt.stop ? low : 0, "MINIMUM DIMENSION"), probeQ(309, pt.stop ? 1 : 0, "STOP IF OUTSIDE"),
      probeQ(330, 0, "TOOL")].join(EOL_));
    if (j == 0) {
      writeBlock("FN 0: QL60 = Q160", formatComment("FIRST CONTACT"));
    }
  }
  // A positive right-hand rotation about Y raises X along +Z and lowers Z along +X.
  writeBlock("Q150 = ATAN ( (" + (face ? "QL60 - Q160" : "Q160 - QL60") + ") / " +
    xyzFormat.format(baseline) + " )", formatComment("SIGNED B ANGLE ERROR DEG"));
}

function inspectionCycleVector(index, names, scale) {
  var components = [];
  for (var i = 0; i < names.length; ++i) {
    var value = currentSection.getCycleParameter(index, names[i]);
    validate(typeof value == "number" && isFinite(value), localize("The inspection pair requires nominal points and normals."));
    components.push(value * scale);
  }
  return new Vector(components[0], components[1], components[2]);
}

function writeAngularSurfacePair(mode, abc, initialPosition) {
  validate(mode == "b" || mode == "measure", localize("For Apply basic rotation use an X/Y angular Probe WCS operation."));
  validate(!abcFormat.areDifferent(abc.x, 0), localize("Two-point G550 face and side-wall inspection requires A0."));
  validate(currentSection.getNumberOfCycles() == 2 && currentSection.getNumberOfCyclesWithId("inspect") == 2 && !currentSection.isPatterned(), localize("Select exactly two inspection points in one unpatterned Inspect Surface operation."));
  validate(!xyzFormat.areDifferent(getParameter("operation:inspectSurfaceOffset", 0), 0), localize("Select the nominal reference surface with zero inspection surface offset."));
  if (mode == "b") {
    validateAngularPreset(currentSection.workOffset);
  }
  var rotation = getRotation();
  // Section cycle parameters are in the source section unit, unlike cycle callbacks.
  var lengthScale = toPreciseUnit(1, currentSection.getUnit());
  var points = [];
  for (var i = 0; i < 2; ++i) {
    var direction = rotation.multiply(inspectionCycleVector(i, ["nominalI", "nominalJ", "nominalK"], 1)).normalized;
    var point = rotation.multiply(inspectionCycleVector(i, ["nominalX", "nominalY", "nominalZ"], lengthScale));
    var front = Math.abs(direction.z) > 0.999999;
    validate(front || Math.abs(direction.x) > 0.999999, localize("Probe the face along Z or the side wall along X."));
    var axis = front ? 3 : 1;
    var sign = (front ? direction.z : direction.x) > 0 ? -1 : 1;
    var approachClearance = currentSection.getCycleParameter(i, "probeClearance");
    validate(typeof approachClearance == "number" && isFinite(approachClearance) && approachClearance >= 0, localize("Inspection probe clearance must be nonnegative."));
    points.push({p:point, axis:axis, sign:sign,
      clearance:approachClearance * lengthScale, stop:currentSection.getCycleParameter(i, "outOfPositionAction") == "stop-message"});
  }
  var first = points[0], second = points[1];
  var face = first.axis == 3;
  validate(first.axis == second.axis && first.sign == second.sign && !xyzFormat.areDifferent(first.p.y, second.p.y) &&
    !xyzFormat.areDifferent(face ? first.p.z : first.p.x, face ? second.p.z : second.p.x),
    localize("Select two points on one nominal face at the same Y, with matching probe directions."));
  var baseline = face ? second.p.x - first.p.x : second.p.z - first.p.z;
  validate(xyzFormat.areDifferent(baseline, 0), localize("Separate the face points in X or the side-wall points in Z."));
  // A positive baseline makes the result independent of Fusion selection order.
  if (baseline < 0) {
    points.reverse();
    baseline = -baseline;
  }
  var clearance = initialPosition.z + tool.diameter / 2;
  validate(clearance > Math.max(first.p.z, second.p.z) + tool.diameter / 2,
    localize("Set the inspection clearance above both contacts and clear of the fixture during table rotation."));
  var limit = getProperty("sideBAlignmentLimit");
  if (mode == "b" && !face) {
    validate(isFinite(limit) && limit >= 0.001 && limit < 90,
      localize("Set a commissioned side-wall B correction limit below 90 degrees after verifying FN 25 and the active preset on this G550, or select Measure angle only."));
  }
  writeComment(face ? "B ANGLE FROM Z CONTACTS ACROSS X" : "B ANGLE FROM X CONTACTS AT TWO Z DEPTHS");
  writeRetract(Z);
  if (getProperty("commissioningMode") && !angularSurfacePauseWritten) {
    writeComment("VERIFY PROBE ACTIVE AND NATIVE CYCLE CLEARANCE BEFORE START");
    onCommand(COMMAND_STOP);
    angularSurfacePauseWritten = true;
  }
  if (mode == "measure" || !face || first.stop || second.stop) {
    measureAngularSurfacePair(points, face, clearance, baseline);
  }
  if (mode == "b") {
    if (face) {
      runAngular403(["TCH PROBE 403 ROT IN ROTARY AXIS", probeQ(263, points[0].p.x, "1ST POINT 1ST AXIS"),
        probeQ(264, points[0].p.y, "1ST POINT 2ND AXIS"), probeQ(265, points[1].p.x, "2ND POINT 1ST AXIS"),
        probeQ(266, points[1].p.y, "2ND POINT 2ND AXIS"), probeQ(272, 3, "MEASURING AXIS"),
        probeQ(267, first.sign, "TRAVERSE DIRECTION"), probeQ(261, first.p.z, "MEASURING HEIGHT"),
        probeQ(320, Math.max(first.clearance, second.clearance), "SET-UP CLEARANCE"), probeQ(260, clearance, "CLEARANCE HEIGHT"),
        probeQ(301, 1, "MOVE TO CLEARANCE"), probeQ(312, 5, "B AXIS"), probeQ(337, 1, "SET TO ZERO"),
        probeQ(305, currentSection.workOffset, "SETUP PRESET"), probeQ(303, 1, "PRESET TABLE"), probeQ(380, 0, "REFERENCE ANGLE")]);
    } else {
      state.retractedZ = false;
      writeRetract(Z);
      // TCP is off, PLANE is reset, A and displayed B are zero. Derive
      // the sign from the machine definition's tool direction for positive B.
      var bDirection = machineConfiguration.getDirection(new Vector(0, Math.PI / 2, 0)).x;
      validate(Math.abs(bDirection) > 0.999999, localize("Side-wall alignment requires the G550 B-about-Y kinematics."));
      writeBlock("QL61 = ABS ( Q150 )");
      writeBlock("FN 11: IF QL61 GT", limit.toFixed(3), 'GOTO LBL "B_ALIGNMENT_LIMIT"');
      writeBlock("QL62 =", bDirection > 0 ? "+Q150" : "-Q150", formatComment("B CORRECTION DEG"));
      writeBlock(mFormat.format(45), formatComment("UNCLAMP B"));
      writeBlock("L B+QL62 R0 F60 M94");
      writeBlock(mFormat.format(65), formatComment("CLAMP B"));
      measureAngularSurfacePair(points, false, clearance, baseline);
      state.retractedZ = false;
      writeRetract(Z);
      writeBlock("QL61 = ABS ( Q150 )", formatComment("RESIDUAL ANGLE DEG"));
      writeBlock('FN 11: IF QL61 GT +0.01 GOTO LBL "B_ALIGNMENT_RESIDUAL"');
      writeBlock("FN 20: WAIT FOR SYNC");
      writeBlock("FN 18: SYSREAD QL63 = ID270 NR1 IDX5", formatComment("CURRENT B IN ACTIVE FRAME"));
      writeBlock("FN 25: PRESET = B/+QL63/+0");
      checkSideAlignment = true;
      finishAngularAlignment();
    }
  } else {
    state.retractedZ = false;
    writeRetract(Z);
    forceAny();
  }
}

function getCompensationAxis() {
  var axes = [machineConfiguration.getAxisU(), machineConfiguration.getAxisV(), machineConfiguration.getAxisW()];
  for (var i = 0; i < axes.length; ++i) {
    if (axes[i].isEnabled() && isSameDirection((axes[i].getAxis()).getAbsolute(), machineConfiguration.getSpindleAxis()) && axes[i].isTable()) {
      return (axes[i].getCoordinate() + 4);
    }
  }
  return -1;
}

/** Convert approach to sign. */
function approach(value) {
  validate((value == "positive") || (value == "negative"), "Invalid approach.");
  return (value == "positive") ? 1 : -1;
}

var logfilePath = "";
var logFileName;
function saveProbeLog(file, suffix) {
  var comment = getParameter("operation-comment", "").replace(/[\s()]/g, "_");
  if (suffix || comment.length > 25) {
    suffix = "_" + currentSection.getId() + (suffix || "");
    comment = comment.substring(0, 25 - suffix.length) + suffix;
  }
  writeBlock("FUNCTION FILECOPY", "\"" + logfilePath + file + "\" TO", "\"" + logfilePath + comment + "\"");
  writeBlock("FUNCTION FILEDELETE", "\"" + logfilePath + file + "\"");
}

function writeProbeLog() {
  if (isProbeOperation()) {
    var mode = currentSection.getProperty("angularAlignment", "fusion");
    if (mode == "fusion" || mode == "basic") {
      currentWorkOffset = undefined;
      writeWCS();
    }
    if (logFileName != undefined) {
      saveProbeLog(logFileName, "");
      logFileName = undefined;
    }
  }
}
// <<<<< INCLUDED FROM include_files/probeCycles_heidenhain.cpi

// Surface inspection. Cycle 4 calibration and the MSR records follow Autodesk's
// Heidenhain Inspection post, revision 44245, for the iTNC 530.
properties.commissioningMode = {
  title: "Commission surface inspection",
  description: "Write MSR_MASK.a next to the NC program for TNC:\\AUTODESK, and pause before the first surface measurement.",
  group: "probing", type: "boolean", value: true, scope: "post"
};
var inspection = {
  results: "", point: 1, lastFinishedSection: -1, offlineAlignment: false,
  // Cycle 4 writes XYZ and status to four consecutive parameters.
  radius: "Q1600", radiusDelta: "Q1601", startX: "Q1602", startY: "Q1603", startZ: "Q1604",
  measuredX: "Q1605", measuredY: "Q1606", measuredZ: "Q1607", status: "Q1608",
  measureFeed: "Q1609", eccX: "Q1610", eccY: "Q1611", length: "Q1612",
  dx: "Q1613", dy: "Q1614", dz: "Q1615", deviation: "Q1616", direction: "Q1617"
};
var inspectionNormalFormat = createFormat({decimals:6, type:FORMAT_REAL});
var inspectionVectorFormat = createFormat({decimals:4, forceSign:true});
var inspectionIdFormat = createFormat({decimals:5, type:FORMAT_REAL});

function inspectionString(text) {
  return '"' + String(text).replace(/[\x00-\x1f"]/g, " ") + '"';
}

// QS1601 is the input to the controller's one-line FN 16 print mask.
function inspectionPrint(target) {
  writeBlock("FN 16: F-PRINT TNC:\\AUTODESK\\MSR_MASK.a /", target);
}

function writeInspectionAbort(label, message, errorNumber) {
  writeBlock("LBL", inspectionString(label));
  writeAuxiliariesOff();
  writeBlock(mFormat.format(23));
  writeBlock("DECLARE STRING QS1601 =", inspectionString(message));
  inspectionPrint("SCREEN:");
  writeBlock(errorNumber ? "FN 14: ERROR = " + errorNumber : mFormat.format(0));
  writeBlock(mFormat.format(30));
}

function inspectionRecord(text) {
  writeBlock("DECLARE STRING QS1601 =", inspectionString(text));
  inspectionPrint(inspection.results);
}

function inspectionStartProgram() {
  for (var i = 0; i < getNumberOfSections(); ++i) {
    var section = getSection(i);
    var mode = section.getProperty("angularAlignment", "fusion");
    if (mode != "fusion") {
      validate(["measure", "basic", "b"].indexOf(mode) >= 0 && section.getTool().type == TOOL_PROBE && !section.isMultiAxis() &&
        (isInspectionOperation(section) || section.hasCycle("probing-x-plane-angle") || section.hasCycle("probing-y-plane-angle")),
        localize("Angular alignment requires a fixed-axis angular probing operation or a two-point Inspect Surface operation."));
    }
    if (isInspectionOperation(section) && mode == "fusion") {
      validate(section.getTool().type == TOOL_PROBE && !section.isMultiAxis(), localize("Surface inspection requires a workpiece probe and a fixed or indexed probe orientation."));
      if (!inspection.results) {
        var stem = (programName || "G550").replace(/[^a-zA-Z0-9_]/g, "_");
        inspection.results = stem + "_RESULTS.MSR";
      }
    }
  }
  if (!inspection.results) {
    return;
  }
  if (getProperty("commissioningMode")) {
    writeProbePrintMask("MSR_MASK.a", ['"%s",QS1601;']);
    writeComment("SURFACE INSPECTION MASK: TNC:\\AUTODESK\\MSR_MASK.a");
  }
  inspectionRecord("START");
  if (hasGlobalParameter("document-id")) {
    inspectionRecord("DOCUMENTID " + getGlobalParameter("document-id"));
  }
  if (hasGlobalParameter("model-version")) {
    inspectionRecord("MODELVERSION " + getGlobalParameter("model-version"));
  }
}

function inspectionToolpathId(section) {
  var operationId = Number(section.getParameter("autodeskcam:operation-id", 0));
  var cycleId = Number(section.getParameter("cycleID", 0));
  var instance = 0;
  if (section.getInternalPatternId) {
    for (var i = 0; i <= section.getId(); ++i) {
      var candidate = getSection(i);
      if (candidate.getInternalPatternId() == operationId &&
          ((candidate.isPatterned && candidate.isPatterned()) || candidate.getInternalPatternId() != candidate.getPatternId())) {
        ++instance;
      }
    }
  }
  validate(instance <= 99 && cycleId <= 99, localize("Split inspection patterns and cycles into groups of at most 99 for Fusion results."));
  return inspectionIdFormat.format(operationId + cycleId * 0.01 + instance * 0.0001 + 0.00001);
}

function inspectionStartSection() {
  var v = inspection;
  writeBlock("FN 20: WAIT FOR SYNC");
  writeBlock("FN 18: SYSREAD", v.radius + "=ID350 NR11");
  writeBlock("FN 18: SYSREAD", v.measureFeed + "=ID1000 NR6120 IDX2");
  writeBlock("FN 18: SYSREAD", v.eccX + "=ID350 NR14 IDX1");
  writeBlock("FN 18: SYSREAD", v.eccY + "=ID350 NR14 IDX2");
  writeBlock("FN 18: SYSREAD", v.length + "=ID350 NR12");
  var positiveProbeData = [v.radius, v.measureFeed];
  for (var field = 0; field < positiveProbeData.length; ++field) {
    writeBlock("FN 9: IF", positiveProbeData[field], 'EQU +0 GOTO LBL "INSPECT_PROBE_DATA"');
    writeBlock("FN 12: IF", positiveProbeData[field], 'LT +0 GOTO LBL "INSPECT_PROBE_DATA"');
  }
  var lengthLabel = '"LENGTHOK' + currentSection.getId() + '"';
  writeBlock("FN 10: IF", v.length, "NE +0 GOTO LBL", lengthLabel);
  writeBlock(v.length + "=Q114");
  writeBlock("LBL", lengthLabel);
  if (unit == IN) {
    var dimensional = [v.radius, v.measureFeed, v.eccX, v.eccY, v.length];
    for (var i = 0; i < dimensional.length; ++i) {
      writeBlock(dimensional[i] + "=" + dimensional[i] + "/25.4");
    }
  }
  writeBlock(v.radiusDelta + "=" + xyzFormat.format(tool.diameter / 2) + "-" + v.radius);
  inspectionRecord("TOOLPATHID " + inspectionToolpathId(currentSection));
  var origin = currentSection.getModelOrigin();
  var cad = currentSection.getModelPlane().getTransposed().getEuler2(EULER_XYZ_S);
  inspectionRecord("G331 N" + v.point + " A" + abcFormat.format(cad.x) + " B" + abcFormat.format(cad.y) + " C" + abcFormat.format(cad.z) +
    " X" + xyzFormat.format(-origin.x) + " Y" + xyzFormat.format(-origin.y) + " Z" + xyzFormat.format(-origin.z));
  inspectionRecord(";TOOLPATH " + getParameter("operation-comment", ""));
  // The points and normals are posted in the physical PLANE AXIAL frame.
  // The remaining rotation between that frame and the CAM workplane is
  // already included in each nominal point and probing direction.
  var frame = machineConfiguration.getOrientation(currentWorkPlaneABC).getEuler2(EULER_XYZ_S);
  inspectionRecord("G330 N" + v.point + " A" + abcFormat.format(frame.x) + " B" + abcFormat.format(frame.y) + " C" + abcFormat.format(frame.z) + " X0 Y0 Z0 I0 R0");
}

function inspectSurfacePoint(cycle, x, y, z) {
  validate(getNumberOfCyclePoints() == 3, localize("Each surface inspection point needs an approach, a contact and a retract."));
  var v = inspection;
  if (isFirstCyclePoint() || isLastCyclePoint()) {
    writeBlock(v.startX + "=" + xyzFormat.format(x) + "-" + v.eccX);
    writeBlock(v.startY + "=" + xyzFormat.format(y) + "-" + v.eccY);
    writeBlock(v.startZ + "=" + xyzFormat.format(z) + "+" + v.radiusDelta);
    forceFeed();
    writeBlock("L X+" + v.startX, "Y+" + v.startY, "Z+" + v.startZ, "R0", getFeed(isFirstCyclePoint() ? cycle.safeFeed : cycle.linkFeed));
    state.retractedX = state.retractedY = state.retractedZ = false;
    forceXYZ();
    return;
  }

  var r = getRotation();
  var nominal = r.multiply(new Vector(cycle.nominalX, cycle.nominalY, cycle.nominalZ));
  var direction = r.multiply(new Vector(cycle.nominalI, cycle.nominalJ, cycle.nominalK)).normalized;
  var travel = cycle.probeClearance + cycle.probeOvertravel;
  validate(direction.isNonZero() && travel > 0, localize("Surface inspection requires a probe direction and a positive search distance."));
  if (v.point == 1 && getProperty("commissioningMode")) {
    writeBlock("DECLARE STRING QS1601 =", inspectionString("Verify the probe is active. The next move measures the first point."));
    inspectionPrint("SCREEN:");
    onCommand(COMMAND_STOP);
    inspectionPrint("SCLR:");
  }
  var upper = getParameter("operation:inspectUpperTolerance");
  var lower = getParameter("operation:inspectLowerTolerance");
  inspectionRecord("G800 N" + v.point + " X" + xyzFormat.format(nominal.x) + " Y" + xyzFormat.format(nominal.y) + " Z" + xyzFormat.format(nominal.z) +
    " I" + inspectionNormalFormat.format(direction.x) + " J" + inspectionNormalFormat.format(direction.y) + " K" + inspectionNormalFormat.format(direction.z) +
    " O" + xyzFormat.format(getParameter("operation:inspectSurfaceOffset")) + " U" + xyzFormat.format(upper) + " L" + xyzFormat.format(lower));
  writeBlock("TCH PROBE 4.0 MEASURING IN 3-D");
  writeBlock("TCH PROBE 4.1", v.measuredX);
  writeBlock("TCH PROBE 4.2 IX" + inspectionVectorFormat.format(-direction.x), "IY" + inspectionVectorFormat.format(-direction.y), "IZ" + inspectionVectorFormat.format(-direction.z));
  writeBlock("TCH PROBE 4.3 DIST", xyzFormat.format(travel), "F" + v.measureFeed, "MB" + xyzFormat.format(travel), "REFERENCE SYSTEM:0");
  writeBlock('FN 12: IF', v.status, 'LT 0 GOTO LBL "INSPECT_NO_CONTACT"');
  writeBlock(v.measuredZ + "=" + v.measuredZ + "-" + v.length + "+" + v.radius);
  var decimals = unit == MM ? " DECIMALS3)" : " DECIMALS4)";
  var measured = [v.measuredX, v.measuredY, v.measuredZ, v.radius];
  var words = [" X", " Y", " Z", " R"];
  writeBlock("DECLARE STRING QS1601 =", inspectionString("G801 N" + v.point));
  for (var i = 0; i < measured.length; ++i) {
    writeBlock("DECLARE STRING QS1602 =", inspectionString(words[i]));
    writeBlock("QS1603 = TOCHAR( DAT+" + measured[i] + decimals);
    writeBlock("QS1601 = QS1601 || QS1602 || QS1603");
  }
  inspectionPrint(v.results);
  if (cycle.outOfPositionAction == "stop-message") {
    // Signed distance of the measured contact (ball center minus radius times
    // normal) from the nominal surface, using Autodesk's MSR convention.
    var delta = [v.dx, v.dy, v.dz];
    var normals = [direction.x, direction.y, direction.z];
    var targets = [nominal.x, nominal.y, nominal.z];
    for (var j = 0; j < 3; ++j) {
      writeBlock(delta[j] + "=" + measured[j] + "-(" + inspectionNormalFormat.format(normals[j]) + "*" + v.radius + ")-(" + xyzFormat.format(targets[j]) + ")");
    }
    writeBlock(v.deviation + "=SQRT((" + v.dx + "*" + v.dx + ")+(" + v.dy + "*" + v.dy + ")+(" + v.dz + "*" + v.dz + "))");
    writeBlock(v.direction + "=(" + inspectionNormalFormat.format(direction.x) + "*" + v.dx + ")+(" + inspectionNormalFormat.format(direction.y) + "*" + v.dy + ")+(" + inspectionNormalFormat.format(direction.z) + "*" + v.dz + ")");
    var signLabel = '"INSPECT_SIGN' + v.point + '"';
    writeBlock("FN 11: IF", v.direction, "GT +0 GOTO LBL", signLabel);
    writeBlock(v.deviation + "=-" + v.deviation);
    writeBlock("LBL", signLabel);
    writeBlock("DECLARE STRING QS1601 =", inspectionString("G802 N" + v.point + " "));
    writeBlock("QS1602 = TOCHAR( DAT+" + v.deviation + decimals);
    writeBlock("QS1601 = QS1601 || QS1602");
    inspectionPrint(v.results);
    var failLabel = '"INSPECT_TOL' + v.point + '"';
    var passLabel = '"INSPECT_OK' + v.point + '"';
    writeBlock("FN 11: IF", v.deviation, "GT", xyzFormat.format(upper), "GOTO LBL", failLabel);
    writeBlock("FN 12: IF", v.deviation, "LT", xyzFormat.format(lower), "GOTO LBL", failLabel);
    writeBlock("FN 9: IF +1 EQU +1 GOTO LBL", passLabel);
    writeBlock("LBL", failLabel);
    writeBlock("DECLARE STRING QS1601 =", inspectionString("Inspection point " + v.point + " out of tolerance. Deviation = "));
    writeBlock("QS1601 = QS1601 || QS1602");
    inspectionPrint("SCREEN:");
    onCommand(COMMAND_STOP);
    inspectionPrint("SCLR:");
    writeBlock("LBL", passLabel);
  }
  ++v.point;
}

function onLiveAlignment() {
  for (var i = 0; i < getNumberOfSections(); ++i) {
    validate(getSection(i).getProperty("angularAlignment", "fusion") == "fusion",
      localize("Use Fusion operation for offline Part Alignment so all its inspection points are included in the MSR."));
  }
  validate(inspection.results && !hasNextRecord() && getCurrentSectionId() == -1 && inspection.lastFinishedSection == getNumberOfSections() - 1,
    localize("Post the part-alignment inspection as a separate NC program. Import the MSR file into Fusion and apply the alignment before posting the following machining operations."));
  if (!inspection.offlineAlignment) {
    inspection.offlineAlignment = true;
    warning(localize("Offline part alignment: import the MSR results into Fusion and post the aligned machining operations."));
    writeComment("IMPORT INSPECTION RESULTS IN FUSION AND POST THE ALIGNED MACHINING OPERATIONS");
  }
}

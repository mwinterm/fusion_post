"""Regression test for the G550 post. Run with the path to Autodesk's post executable."""
import argparse
import json
from pathlib import Path
import re
import struct
import subprocess
import tempfile


G550 = Path(__file__).resolve().parents[1]


def uint(value):
    return struct.pack("<I", value)


def field(name):
    value = name.encode("ascii")
    return uint(len(value)) + value


def with_mode(sample, mode):
    comment = field("http://www.cimco-software.com/namespace/nc/parameter/operation-comment")
    offset = sample.index(comment) - 4
    setting = uint(10) + field("operation_post_property:angularAlignment") + field(mode)
    return sample[:offset] + setting + sample[offset:]


def surface_pair(sample, positions, normal):
    """Reuse the tool and setup of Fusion's sample, replacing its inspection contacts."""
    start = uint(300) + field("http://www.cimco-software.com/namespace/nc/cycle/inspect")
    end = uint(301)
    first = sample.index(start)
    template = sample[first:sample.index(end, first) + len(end)]
    contacts = []
    for position in positions:
        record = bytearray(template)
        fields = [("nominalPoint", position)]
        fields.extend((name, (value,)) for name, value in zip(("nominalI", "nominalJ", "nominalK"), normal))
        for key, values in fields:
            offset = record.index(field(key)) + len(field(key))
            struct.pack_into("<" + "d" * len(values), record, offset, *values)
        contacts.append(record)
    return sample[:first] + b"".join(contacts) + sample[sample.rindex(end) + len(end):]


def indexed(sample):
    """Set the sample operation's frame to the G550 A-90 B0 orientation."""
    neutral = struct.pack("<9f", 1, 0, 0, 0, 1, 0, 0, 0, 1)
    tilted = struct.pack("<9f", 1, 0, 0, 0, 0, 1, 0, -1, 0)
    offset = sample.index(neutral)
    return sample[:offset] + tilted + sample[offset + len(neutral):]


def exercise(engine, samples, directory):
    def post(name, data, mode, *, error=None, **properties):
        src = directory / (name + ".cnc")
        out = src.with_suffix(".h")
        log = src.with_suffix(".log")
        src.write_bytes(with_mode(data, mode))
        args = [str(engine), "--noprogress", "--noeditor", "--nointeraction", "--nobackup", "--log", str(log),
                "--machine", str(G550 / "GROB G550.mch")]
        for key, value in properties.items():
            args.extend(["--property", key, json.dumps(value)])
        result = subprocess.run(args + [str(G550 / "Grob_G550_TNC530.cps"), str(src), str(out)], capture_output=True)
        if error:
            assert result.returncode and error in log.read_text(), log.read_text()
            return ""
        assert result.returncode == 0, log.read_text()
        nc = out.read_text()
        assert "M140" not in nc
        return nc

    def ordered(nc, *blocks):
        position = 0
        for block in blocks:
            offset = nc.find(block, position)
            assert offset >= 0, f"Missing or out-of-order block: {block}"
            position = offset + len(block)

    for axis, reference in [("X", 90), ("Y", 0)]:
        edge = (samples / f"{axis} Angular Probing.cnc").read_bytes()
        basic = post(axis + "-basic", edge, "basic")
        ordered(basic, "TCH PROBE 400", f"Q307=+{reference}")
        only = post(axis + "-measure", edge, "measure")
        ordered(only, "TCH PROBE 420", f"TAN ( Q150 - {reference} )")
        geometry = (samples / f"Probe Geometry {axis} Angular.cnc").read_bytes()
        inspected = post(axis + "-checked", geometry, "measure")
        ordered(inspected, "TCH PROBE 420", "SIGNED EDGE ANGLE ERROR DEG", "ABS ( Q150 )", 'GOTO LBL "ERROR_OUT_OF_TOLERANCE"')
        post(axis + "-neutral", edge, "b", error="A-90")
        tilted = indexed(edge)
        post(axis + "-disabled", tilted, "b", error="Confirm support")
        aligned = post(axis + "-indexed", tilted, "b", indexedProbe403=True)
        ordered(aligned, "PLANE AXIAL A-90 B+0 STAY", "M45", "TCH PROBE 403", "Q312=+0", "Q337=+1",
                "Q305=+1", f"Q380=+{reference}", "M65", "M47", "CALL LBL 1 ;DATUM",
                "M23", "TOOL CALL 2", "CALL LBL 1 ;DATUM", "PLANE RESET STAY", "L A+0 B+0")

    surface = (samples / "Inspection 3x single.cnc").read_bytes()
    post("too-many", surface, "measure", error="exactly two")
    for face, positions, normal in [(True, [(-20, 0, -1), (20, 0, -1)], (0, 0, 1)),
                                    (False, [(-12, 0, -20), (-12, 0, 10)], (-1, 0, 0))]:
        prefix = "face" if face else "wall"
        pair = surface_pair(surface, positions, normal)
        measure = post(prefix + "-measure", pair, "measure")
        assert measure.count("TCH PROBE 427") == 2 and "FN 25:" not in measure and "TCH PROBE 403" not in measure
        result = "QL60 - Q160" if face else "Q160 - QL60"
        ordered(measure, "TCH PROBE 427", "QL60 = Q160", "TCH PROBE 427", result, "M23")
        reverse = post(prefix + "-reverse", surface_pair(surface, positions[::-1], normal), "measure")
        contacts = r"TCH PROBE 427.*?SIGNED B ANGLE ERROR DEG"
        assert re.search(contacts, measure, re.S)[0] == re.search(contacts, reverse, re.S)[0]
        inch = post(prefix + "-inch", pair, "measure", unit=0)
        first_z = float(re.search(r"Q261=([+\-.\d]+)", inch)[1])
        assert abs(first_z - positions[0][2] / 25.4) < 0.00006
        if face:
            aligned = post("face-aligned", pair, "b")
            ordered(aligned, "TCH PROBE 403", "Q272=+3", "Q312=+5", "Q305=+1", "M65", "CALL LBL 1 ;DATUM")
        else:
            post("side-disabled", pair, "b", error="commissioned side-wall")
            aligned = post("wall-aligned", pair, "b", sideBAlignmentLimit=0.5)
            assert aligned.count("TCH PROBE 427") == 4
            # One tunnel retract provides clearance from the second contact through B unclamping.
            before_rotation = aligned.split("TCH PROBE 427", 2)[2].split("L B+QL62", 1)[0]
            assert len(re.findall(r"^\d+ M47$", before_rotation, re.M)) == 1
            ordered(aligned, "TCH PROBE 427", "QL60 = Q160", "TCH PROBE 427", "IF QL61 GT 0.500",
                    "M45", "L B+QL62", "M65", "TCH PROBE 427", "TCH PROBE 427", "RESIDUAL ANGLE",
                    "FN 25:", "CALL LBL 1 ;DATUM", "ID270 NR1 IDX5", "IF QL61 GT +0.001", "M23")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("engine", type=Path)
    parser.add_argument("--samples", type=Path, help="Fusion milling sample directory")
    args = parser.parse_args()
    engine = args.engine.resolve()
    library = args.samples or (engine.parent / "Data/post-editor-cnc/milling")
    with tempfile.TemporaryDirectory() as work:
        exercise(engine, library, Path(work))
    print("G550 angular-alignment post tests passed.")

"""Draw figures/datapath.svg, the datapath of RISC-V/core.v.

    python3 tools/draw_datapath.py

Every box is a module instantiated in core.v and every wire is a connection made there.
The select inputs of the multiplexers are named on each multiplexer instead of being drawn.
"""
import os

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
W, H = 1460, 760
INK, DATA, CTRL, MUTED, FILL, EXT = "#191919", "#191919", "#257de0", "#666666", "#f3f6fa", "#ffffff"
out = []


def box(x, y, w, h, lines, external=False):
    dash = ' stroke-dasharray="6 4"' if external else ""
    out.append(f'<rect x="{x}" y="{y}" width="{w}" height="{h}" rx="3" fill="{EXT if external else FILL}" stroke="{INK}" stroke-width="1.6"{dash}/>')
    y0 = y + h / 2 - (len(lines) - 1) * 8
    for i, t in enumerate(lines):
        out.append(f'<text x="{x + w / 2}" y="{y0 + i * 16 + 4.5}" text-anchor="middle" class="name">{t}</text>')


def mux(x, y, h, select, above=False):
    w = 36
    out.append(f'<polygon points="{x},{y} {x + w},{y + 14} {x + w},{y + h - 14} {x},{y + h}" fill="{FILL}" stroke="{INK}" stroke-width="1.6"/>')
    ty = y - 6 if above else y + h + 15
    out.append(f'<text x="{x + w / 2}" y="{ty}" text-anchor="middle" class="sel">{select}</text>')


def port(x, y, t, anchor="start"):
    out.append(f'<text x="{x}" y="{y + 4}" text-anchor="{anchor}" class="port">{t}</text>')


def wire(points, control=False, arrow=True):
    d = "M " + " L ".join(f"{x} {y}" for x, y in points)
    cls = "ctrl" if control else "data"
    end = f' marker-end="url(#{cls}-arrow)"' if arrow else ""
    out.append(f'<path d="{d}" class="{cls}"{end}/>')


def dot(x, y, control=False):
    out.append(f'<circle cx="{x}" cy="{y}" r="3.6" fill="{CTRL if control else DATA}"/>')


def label(x, y, t, anchor="start", control=False):
    out.append(f'<text x="{x}" y="{y}" text-anchor="{anchor}" class="{"clabel" if control else "label"}">{t}</text>')


# ---------------- modules ----------------
box(60, 400, 60, 90, ["PC"])
box(180, 380, 120, 130, ["Instruction", "ROM"], external=True)
box(335, 420, 86, 50, ["endian_", "converter"])
box(170, 90, 80, 60, ["Adder", "PC + 4"])
box(500, 200, 110, 70, ["Control"])
box(500, 340, 150, 170, ["Register_File"])
box(500, 560, 150, 60, ["Imm_Gen"])
box(640, 90, 90, 60, ["Adder", "PC + imm"])
box(760, 250, 140, 46, ["Operator_for_Jalr"])
mux(740, 440, 90, "ALUSrc", above=True)
box(840, 360, 110, 150, ["ALU"])
box(850, 590, 110, 50, ["ALU_Control"])
box(960, 60, 130, 44, ["Control_to_MUX"])
box(920, 523, 86, 44, ["endian_", "converter"])
box(1040, 380, 120, 190, ["Data", "memory"], external=True)
box(1170, 400, 76, 44, ["endian_", "converter"])
mux(1130, 100, 100, "taken")
mux(1230, 120, 100, "Jalr")
mux(1280, 400, 90, "MemtoReg")
mux(1350, 410, 100, "Jal or Jalr")

# port names inside the larger modules
port(506, 370, "rs1"); port(506, 400, "rs2"); port(506, 430, "rd"); port(506, 490, "Write data")
port(644, 395, "Read data 1", "end"); port(644, 462, "Read data 2", "end")
port(1046, 435, "address"); port(1046, 545, "write data"); port(1154, 422, "read", "end")
port(746, 462, "0"); port(746, 508, "1")
port(1136, 125, "1"); port(1136, 175, "0")
port(1236, 150, "0"); port(1236, 195, "1")
port(1286, 422, "1"); port(1286, 468, "0")
port(1356, 445, "0"); port(1356, 490, "1")

# ---------------- fetch ----------------
wire([(120, 445), (180, 445)]); label(182, 372, "mem_addr_I")
wire([(300, 445), (335, 445)])
wire([(421, 445), (460, 445)], arrow=False)
wire([(460, 235), (460, 660)], arrow=False)                 # instruction bus
dot(460, 445)
wire([(460, 235), (500, 235)]); label(455, 228, "opcode", "end")
for y in (370, 400, 430):
    wire([(460, y), (500, y)]); dot(460, y)
wire([(460, 590), (500, 590)]); dot(460, 590)
wire([(460, 660), (820, 660), (820, 615), (850, 615)]); label(560, 675, "opcode, funct3, funct7")

# ---------------- execute ----------------
wire([(650, 395), (840, 395)])
wire([(650, 462), (740, 462)])
wire([(650, 590), (690, 590), (690, 508), (740, 508)]); label(655, 583, "imm")
wire([(776, 485), (840, 485)])
wire([(905, 590), (905, 510)], control=True); label(899, 580, "operation", "end", control=True)

# ---------------- memory ----------------
wire([(950, 435), (1040, 435)]); label(956, 428, "mem_addr_D")
wire([(670, 462), (670, 545), (920, 545)]); dot(670, 462)
wire([(1006, 545), (1040, 545)])
wire([(1160, 422), (1170, 422)], arrow=False)
wire([(610, 220), (1100, 220), (1100, 380)], control=True); label(770, 213, "mem_wen_D", control=True)

# ---------------- write back ----------------
wire([(1246, 422), (1280, 422)])
wire([(1020, 435), (1020, 600), (1262, 600), (1262, 468), (1280, 468)]); dot(1020, 435)
wire([(1316, 445), (1350, 445)])
wire([(1386, 460), (1420, 460), (1420, 725), (480, 725), (480, 490), (500, 490)])
label(1000, 718, "value written to the register: ALU result, memory data, or PC + 4", "middle")

# ---------------- next PC ----------------
wire([(140, 445), (140, 76), (600, 76), (600, 105), (640, 105)]); dot(140, 445)
wire([(140, 120), (170, 120)]); dot(140, 120)
wire([(250, 120), (290, 120), (290, 175), (1130, 175)])
wire([(270, 120), (270, 44), (1335, 44), (1335, 490), (1350, 490)]); dot(270, 120)
label(300, 37, "PC + 4")
wire([(690, 508), (690, 150)]); dot(690, 508)
wire([(690, 285), (760, 285)]); dot(690, 285)
wire([(720, 395), (720, 262), (760, 262)]); dot(720, 395)
wire([(730, 125), (1130, 125)])
wire([(900, 273), (1200, 273), (1200, 195), (1230, 195)]); label(910, 266, "(rs1 + imm) with bit 0 cleared")
wire([(555, 200), (555, 72), (960, 72)], control=True); label(565, 65, "Branch, Jal", control=True)
wire([(930, 360), (930, 92), (960, 92)], control=True); label(936, 340, "Zero", control=True)
wire([(1090, 82), (1148, 82), (1148, 107)], control=True)
wire([(1166, 150), (1230, 150)])
wire([(1266, 170), (1300, 170), (1300, 20), (30, 20), (30, 445), (60, 445)]); label(40, 14, "next PC")

# ---------------- legend ----------------
out.append(f'<path d="M 60 735 L 100 735" class="data"/><text x="108" y="739" class="label">data</text>')
out.append(f'<path d="M 160 735 L 200 735" class="ctrl"/><text x="208" y="739" class="clabel">control</text>')
out.append(f'<rect x="282" y="727" width="30" height="16" rx="3" fill="{EXT}" stroke="{INK}" stroke-width="1.4" stroke-dasharray="6 4"/><text x="320" y="739" class="label">memory outside the core</text>')

svg = f'''<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {W} {H}" width="{W}" height="{H}" role="img" aria-label="Datapath of the single-cycle RISC-V core">
<defs>
  <marker id="data-arrow" viewBox="0 0 10 10" refX="9" refY="5" markerWidth="7" markerHeight="7" orient="auto"><path d="M 0 0 L 10 5 L 0 10 z" fill="{DATA}"/></marker>
  <marker id="ctrl-arrow" viewBox="0 0 10 10" refX="9" refY="5" markerWidth="7" markerHeight="7" orient="auto"><path d="M 0 0 L 10 5 L 0 10 z" fill="{CTRL}"/></marker>
  <style>
    text {{ font-family: -apple-system, "Segoe UI", Helvetica, Arial, sans-serif; fill: {INK}; }}
    .name {{ font-size: 13.5px; font-weight: 600; }}
    .port {{ font-size: 11px; fill: {MUTED}; }}
    .sel {{ font-size: 11.5px; fill: {CTRL}; }}
    .label {{ font-size: 12px; fill: {MUTED}; }}
    .clabel {{ font-size: 12px; fill: {CTRL}; }}
    .data {{ fill: none; stroke: {DATA}; stroke-width: 1.6; stroke-linejoin: round; }}
    .ctrl {{ fill: none; stroke: {CTRL}; stroke-width: 1.6; stroke-linejoin: round; stroke-dasharray: 5 3; }}
  </style>
</defs>
<rect width="{W}" height="{H}" fill="#ffffff"/>
{chr(10).join(out)}
</svg>
'''
os.makedirs(os.path.join(ROOT, "figures"), exist_ok=True)
with open(os.path.join(ROOT, "figures", "datapath.svg"), "w", encoding="utf-8") as f:
    f.write(svg)
print("wrote figures/datapath.svg")

import sys
from PIL import Image, ImageFont

FONT_PATH = "/usr/share/fonts/truetype/dejavu/DejaVuSansMono.ttf"
FIRST = 32
LAST = 126
CELL = 8


def glyph_rows(font, ascent, ch):
    img = Image.new("L", (32, 32), 0)
    from PIL import ImageDraw

    draw = ImageDraw.Draw(img)
    draw.text((1, 0), ch, font=font, fill=255)
    px = img.load()
    rows = [0] * CELL
    dy = (CELL - 1) - ascent
    for y in range(32):
        for x in range(32):
            if px[x, y] >= 128:
                cx = x - 1
                cy = y + dy
                if cx < 0 or cx >= CELL:
                    return None, f"width overflow {ch!r} at x={cx}"
                if 0 <= cy < CELL:
                    rows[cy] |= 1 << (7 - cx)
    return rows, None


def build(size):
    font = ImageFont.truetype(FONT_PATH, size=size)
    ascent = font.getmetrics()[0]
    table = {}
    for cp in range(FIRST, LAST + 1):
        ch = chr(cp)
        rows, err = glyph_rows(font, ascent, ch)
        if err:
            return None, err
        table[cp] = rows
    if any(table[32]):
        return None, "space not blank"
    for lo, hi, need in ((65, 90, 2), (97, 122, 2), (48, 57, 2)):
        for cp in range(lo, hi + 1):
            if sum(bin(r).count("1") for r in table[cp]) < need:
                return None, f"glyph {chr(cp)!r} too thin at size {size}"
    for ch in "MW@":
        if sum(bin(r).count("1") for r in table[ord(ch)]) < 6:
            return None, f"glyph {ch!r} too thin at size {size}"
    for ch in "!.:|":
        if sum(bin(r).count("1") for r in table[ord(ch)]) < 1:
            return None, f"glyph {ch!r} empty at size {size}"
    return (font, ascent, table), None


def preview(label, table):
    print(f"--- {label} ---")
    for ch in label:
        rows = table[ord(ch)]
        art = "  ".join(
            "".join("#" if rows[y] & (1 << (7 - x)) else "." for x in range(CELL))
            for y in range(CELL)
        )
        print(f"{ch!r}: {art}")


def emit_ada(table, out_path):
    lines = []
    lines.append("package body Alya.Font is")
    lines.append("")
    lines.append("   use type Row_Bits;")
    lines.append("")
    lines.append("   Glyph_Data : constant array (Code_Range) of Glyph_Rows :=")
    lines.append("     [")
    for cp in range(FIRST, LAST + 1):
        rows = table[cp]
        body = ", ".join(f"16#{r:02X}#" for r in rows)
        comma = "," if cp < LAST else ""
        lines.append(f"      {cp} => [{body}]{comma}")
    lines.append("     ];")
    lines.append("")
    lines.append("   function Supported (C : Character) return Boolean is")
    lines.append("     (C in Character'Val (First_Code) .. Character'Val (Last_Code));")
    lines.append("")
    lines.append("   function Rows (C : Code_Range) return Glyph_Rows is")
    lines.append("     (Glyph_Data (C));")
    lines.append("")
    lines.append("   function Rows (C : Character) return Glyph_Rows is")
    lines.append("     (Glyph_Data (Code_Range (Character'Pos (C))));")
    lines.append("")
    lines.append("   function Bit (Row : Row_Bits; Col : Natural) return Boolean is")
    lines.append(
        "     ((Row and Interfaces.Shift_Left (2#0000_0001#, 7 - Col)) /= 0);"
    )
    lines.append("")
    lines.append("end Alya.Font;")
    with open(out_path, "w") as f:
        f.write("\n".join(lines) + "\n")
    print(f"wrote {out_path}")


def main():
    out_path = sys.argv[1] if len(sys.argv) > 1 else "src/alya-font.adb"
    for size in (9, 8, 7):
        result, err = build(size)
        if result is not None:
            print(f"size {size} ok")
            break
        print(f"size {size} rejected: {err}")
    else:
        sys.exit("no usable size found")
    font, ascent, table = result
    print(f"ascent {ascent}")
    preview("AMga0y~", table)
    emit_ada(table, out_path)


if __name__ == "__main__":
    main()

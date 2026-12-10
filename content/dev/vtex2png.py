"""Decode simple Source 2 .vtex_c (DXT1/DXT5/RGBA8888/BGRA8888, top mip) to PNG. usage: vtex2png.py in.vtex_c out.png [scale]"""
import struct, sys, zlib

def c565(c):
    r, g, b = (c >> 11) & 31, (c >> 5) & 63, c & 31
    return (r * 255 // 31, g * 255 // 63, b * 255 // 31)

def color_block(b, o, dxt1):
    c0, c1, bits = struct.unpack_from('<HHI', b, o)
    p0, p1 = c565(c0), c565(c1)
    if c0 > c1 or not dxt1:
        pal = [p0 + (255,), p1 + (255,),
               tuple((2 * a + c) // 3 for a, c in zip(p0, p1)) + (255,),
               tuple((a + 2 * c) // 3 for a, c in zip(p0, p1)) + (255,)]
    else:
        pal = [p0 + (255,), p1 + (255,), tuple((a + c) // 2 for a, c in zip(p0, p1)) + (255,), (0, 0, 0, 0)]
    return [pal[(bits >> (2 * i)) & 3] for i in range(16)]

def alpha_block(b, o):
    a0, a1 = b[o], b[o + 1]
    bits = int.from_bytes(b[o + 2:o + 8], 'little')
    if a0 > a1:
        pal = [a0, a1] + [((7 - i) * a0 + i * a1) // 7 for i in range(1, 7)]
    else:
        pal = [a0, a1] + [((5 - i) * a0 + i * a1) // 5 for i in range(1, 5)] + [0, 255]
    return [pal[(bits >> (3 * i)) & 7] for i in range(16)]

def decode(path):
    b = open(path, 'rb').read()
    fsize, hv, ver, boff, bcount = struct.unpack_from('<IHHII', b, 0)
    pos = 8 + boff
    for i in range(bcount):
        t = b[pos:pos + 4]
        off, size = struct.unpack_from('<II', b, pos + 4)
        if t == b'DATA': d = pos + 4 + off
        pos += 12
    w, h, depth, fmt, mips = struct.unpack_from('<HHHBB', b, d + 20)
    # mips stored smallest first; top mip is at the end
    bpp = {1: 0.5, 2: 1, 4: 4, 28: 4}[fmt]
    top = int(w * h * bpp)
    data = b[len(b) - top:]
    px = [[(0, 0, 0, 0)] * w for _ in range(h)]
    if fmt in (1, 2):
        bs = 8 if fmt == 1 else 16
        i = 0
        for by in range(0, h, 4):
            for bx in range(0, w, 4):
                if fmt == 2:
                    al = alpha_block(data, i); cl = color_block(data, i + 8, False)
                    cl = [c[:3] + (a,) for c, a in zip(cl, al)]
                else:
                    cl = color_block(data, i, True)
                for k in range(16):
                    y, x = by + k // 4, bx + k % 4
                    if y < h and x < w: px[y][x] = cl[k]
                i += bs
    else:
        for y in range(h):
            for x in range(w):
                o = (y * w + x) * 4
                r, g, bb, a = data[o:o + 4]
                px[y][x] = (bb, g, r, a) if fmt == 28 else (r, g, bb, a)
    return w, h, px

def ycocg(px):
    out = []
    for row in px:
        nr = []
        for r, g, b, a in row:
            s = (b >> 3) + 1
            co = (r - 128) / s
            cg = (g - 128) / s
            y = a
            R, G, B = y + co - cg, y + cg, y - co - cg
            nr.append(tuple(max(0, min(255, int(round(v)))) for v in (R, G, B)) + (255,))
        out.append(nr)
    return out

def write_png(path, w, h, px, scale=1):
    raw = bytearray()
    for y in range(h * scale):
        raw.append(0)
        row = px[y // scale]
        for x in range(w * scale):
            raw += bytes(row[x // scale])
    def chunk(t, d):
        return struct.pack('>I', len(d)) + t + d + struct.pack('>I', zlib.crc32(t + d) & 0xffffffff)
    png = b'\x89PNG\r\n\x1a\n' + chunk(b'IHDR', struct.pack('>IIBBBBB', w * scale, h * scale, 8, 6, 0, 0, 0))
    png += chunk(b'IDAT', zlib.compress(bytes(raw), 9)) + chunk(b'IEND', b'')
    open(path, 'wb').write(png)

if __name__ == '__main__':
    w, h, px = decode(sys.argv[1])
    if '--ycocg' in sys.argv:
        px = ycocg(px); sys.argv.remove('--ycocg')
    write_png(sys.argv[2], w, h, px, int(sys.argv[3]) if len(sys.argv) > 3 else 1)
    print(sys.argv[2], w, h)

#!/usr/bin/env python3
"""Нарезает лист иконок 4 колонки x 4 строки на 14 значков 32x32 для assets/.

Использование: python3 tools/slice_icons.py docs/icons-sheet.png
Порядок ячеек (слева направо, сверху вниз) соответствует классам ORDER в main.lua.
Фон листа определяется по углу и делается прозрачным.
"""
import os, sys
from PIL import Image, ImageEnhance

ORDER = ['gm', 'brilliant', 'great', 'sly',
         'best', 'good', 'excellent', 'book',
         'fifty', 'forced', 'inaccuracy', 'mistake',
         'missed', 'blunder']
COLS, ROWS = 4, 4
SIZE = 32
ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..')

def key_background(cell, tol=28):
    bg = cell.getpixel((2, 2))[:3]
    px = cell.load()
    for y in range(cell.height):
        for x in range(cell.width):
            r, g, b, a = px[x, y]
            if abs(r - bg[0]) + abs(g - bg[1]) + abs(b - bg[2]) < tol:
                px[x, y] = (r, g, b, 0)
    return cell

def cut_cells(sheet):
    cw, ch = sheet.width // COLS, sheet.height // ROWS
    for i, name in enumerate(ORDER):
        r, c = divmod(i, COLS)
        box = (c * cw, r * ch, (c + 1) * cw, (r + 1) * ch)
        yield name, sheet.crop(box).convert('RGBA')

def to_sprite(cell):
    cell = key_background(cell)
    bbox = cell.getbbox()
    if bbox:
        cell = cell.crop(bbox)
    side = max(cell.size)
    square = Image.new('RGBA', (side, side), (0, 0, 0, 0))
    square.paste(cell, ((side - cell.width) // 2, (side - cell.height) // 2))
    small = square.resize((SIZE, SIZE), Image.BOX)
    # кадр 2 — чуть ярче, для мерцания как у печатей
    bright = ImageEnhance.Brightness(small).enhance(1.18)
    bright.putalpha(small.getchannel('A'))
    return small, bright

def main():
    src = sys.argv[1] if len(sys.argv) > 1 else os.path.join(ROOT, 'docs', 'icons-sheet.png')
    sheet = Image.open(src).convert('RGBA')
    out = os.path.join(ROOT, 'assets')
    os.makedirs(out, exist_ok=True)
    for name, cell in cut_cells(sheet):
        f1, f2 = to_sprite(cell)
        f1.save(os.path.join(out, f'{name}_1.png'))
        f2.save(os.path.join(out, f'{name}_2.png'))
    print('written', len(ORDER) * 2, 'sprites to', out)

if __name__ == '__main__':
    main()

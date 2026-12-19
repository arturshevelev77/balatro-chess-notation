#!/usr/bin/env python3
"""Генерирует 32px значки-печати (2 кадра на класс) в assets/. Нужен Pillow."""
import os, math
from PIL import Image
OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'assets')
COL = {'gm':(255,200,40),'brilliant':(27,172,166),'great':(92,139,176),'best':(150,188,75),
       'excellent':(120,170,70),'good':(140,180,90),'book':(168,136,101),
       'inaccuracy':(247,198,49),'mistake':(229,143,42),'blunder':(202,52,49),
       'sly':(150,110,230),'fifty':(140,70,200),'forced':(120,190,100),'missed':(230,90,90)}
# пиксельные глифы 3x5
G3 = {'!':['010','010','010','000','010'], '?':['110','001','010','000','010'],
      '*':['000','010','111','010','000'],
      '5':['111','100','111','001','111'], '0':['111','101','101','101','111']}
ARROW = ['00100','00110','11111','00110','00100']
X_ICON = ['10001','01010','00100','01010','10001']
CHECK = ['00000','00001','00010','10100','01000']
BOOK  = ['11111','10001','10001','10001','11111']
PLUS  = ['00000','00100','01110','00100','00000']
def glyph_rows(mark):
    if mark == 'check': return CHECK
    if mark == 'book':  return BOOK
    if mark == 'plus':  return PLUS
    if mark == 'star':  return ['00100','01110','11111','01110','00100']
    if mark == 'arrow': return ARROW
    if mark == 'x':     return X_ICON
    return None
def draw_mark(px, mark, cx, cy, dark, light):
    # эффект вдавленного знака, как у печатей: светлый край + тёмный знак
    rows = glyph_rows(mark)
    if rows is None:
        # текстовые знаки: строим по символам
        chars = mark
        scale = 2 if len(chars) <= 2 else 1
        cw = 3*scale + scale   # ширина символа + промежуток
        total = len(chars)*cw - scale
        x0 = cx - total//2; y0 = cy - (5*scale)//2
        for ci, ch in enumerate(chars):
            g = G3.get(ch)
            if g is None: continue
            for r, row in enumerate(g):
                for c, bit in enumerate(row):
                    if bit == '1':
                        for dy in range(scale):
                            for dx in range(scale):
                                x = x0 + ci*cw + c*scale + dx; y = y0 + r*scale + dy
                                if 0 <= x < 32 and 0 <= y < 32:
                                    px[y+1][x+1] = light + (255,) if 0 <= y+1 < 32 and 0 <= x+1 < 32 else px[y][x]
                                    px[y][x] = dark + (255,)
        return
    # иконки 5x5 масштаб 2
    x0 = cx - 5; y0 = cy - 5
    for r, row in enumerate(rows):
        for c, bit in enumerate(row):
            if bit == '1':
                for dy in range(2):
                    for dx in range(2):
                        x = x0 + c*2 + dx; y = y0 + r*2 + dy
                        if 0 <= x < 32 and 0 <= y < 32:
                            px[y][x] = dark + (255,)
def seal(col, frame, mark):
    W = 32
    px = [[(0,0,0,0) for _ in range(W)] for _ in range(W)]
    dark  = tuple(int(c*0.32) for c in col)
    mid   = col
    light = tuple(min(255, int(c*1.18+35)) for c in col)
    c0 = 15.5
    for y in range(W):
        for x in range(W):
            d = math.hypot(x - c0, y - c0)
            if d > 15.6: continue
            if d > 14.0: col_ = dark                       # тёмный контур
            elif d > 12.2: col_ = light if (x+y) < 32 else mid  # светлая обводка
            else: col_ = mid
            # мягкая тень снизу справа
            if d <= 12.2 and (x+y) > 40: col_ = tuple(int(v*0.82) for v in col_)
            px[y][x] = col_ + (255,)
    # блик сверху слева (как у печатей), во втором кадре смещается
    gx, gy = (9,9) if frame == 1 else (10,8)
    for dy in range(-2,3):
        for dx in range(-2,3):
            if abs(dx)+abs(dy) <= 2:
                px[gy+dy][gx+dx] = (255,255,255,255) if abs(dx)+abs(dy) <= 1 else tuple(min(255,v+70) for v in mid) + (255,)
    # знак
    draw_mark(px, mark, 16, 16, dark, light)
    if frame == 2:
        for (x,y) in [(25,6),(26,5),(26,7),(24,6)]:
            px[y][x] = (255,255,255,255)
    return px
MARK = {'gm':'!!!!','brilliant':'!!','great':'!','best':'star','excellent':'plus','good':'check',
        'book':'book','inaccuracy':'?!','mistake':'?','blunder':'??',
        'sly':'!?','fifty':'50','forced':'arrow','missed':'x'}
os.makedirs(OUT, exist_ok=True)
for k, col in COL.items():
    for f in (1,2):
        img = Image.new('RGBA', (32,32))
        px = seal(col, f, MARK[k])
        for y in range(32):
            for x in range(32):
                img.putpixel((x,y), px[y][x])
        img.save(os.path.join(OUT, f'{k}_{f}.png'))
print('seals ok', len(COL)*2)

#!/usr/bin/env python3
"""check.py FOLDER WIDTH HEIGHT [FROM TO] : looks through the raw pictures of a film for what an eye might miss.
Frozen pictures, black ones, single pictures in which blocks jump, and how much each one moves."""
import os, sys
from concurrent.futures import ProcessPoolExecutor
import numpy as np

d, w, h = sys.argv[1], int(sys.argv[2]), int(sys.argv[3])
a, b = (int(sys.argv[4]), int(sys.argv[5])) if len(sys.argv) > 5 else (0, 1380)
STEP, B = 4, 60

def small(i):
    p = f'{d}/{i:05d}.yuv'
    if not os.path.exists(p) or os.path.getsize(p) != w * h * 3 // 2:
        return i, None
    y = np.fromfile(p, np.uint8, w * h).reshape(h, w)[::STEP, ::STEP].astype(np.float32)
    return i, y

def main():
    with ProcessPoolExecutor(8) as pool:
        pics = dict(pool.map(small, range(a, b), chunksize=8))
    gone = [i for i in range(a, b) if pics[i] is None]
    have = [i for i in range(a, b) if pics[i] is not None]
    mean = {i: float(pics[i].mean()) for i in have}
    moves = {i: float(np.abs(pics[i] - pics[i - 1]).mean()) for i in have if i - 1 in mean}
    frozen = [i for i, m in moves.items() if m < 0.25]
    black = [i for i in have if mean[i] < 24]
    odd = []
    for i in have:
        if i - 1 in mean and i + 1 in mean:
            p, q, n = pics[i - 1], pics[i], pics[i + 1]
            # Blocks that differ from both neighbours while those are alike: a torn or broken picture.
            hh, ww = (q.shape[0] // 15) * 15, (q.shape[1] // 15) * 15
            f = lambda x: x[:hh, :ww].reshape(hh // 15, 15, ww // 15, 15).mean((1, 3))
            P, Q, M = f(p), f(q), f(n)
            jump = np.abs(Q - (P + M) / 2) - np.abs(P - M) * 0.75
            k = int((jump > 26).sum())
            odd.append((i, k, round(float(jump.max()))))
    print(f'{d}: {len(have)} pictures there, {len(gone)} not yet or broken' + (f' ({gone[0]}..{gone[-1]})' if gone else ''))
    print('  brightness %.0f to %.0f, least movement %.2f at %d, median %.2f' % (min(mean.values()), max(mean.values()), min(moves.values()), min(moves, key=moves.get), float(np.median(list(moves.values())))))
    print('  frozen', frozen[:20], ' black', black[:20])
    # Fast sparks do that for many pictures on end; a broken picture stands alone.
    n = {i: k for i, k, _ in odd}
    lone = [(i, k, m) for i, k, m in odd if k >= 6 and k > 3 * max(n.get(i - 1, 0), n.get(i + 1, 0)) + 5]
    print('  pictures that stand alone against both neighbours (number, blocks, how much):', lone)

if __name__ == '__main__':
    main()

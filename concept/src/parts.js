/* ---------- houses ---------- */
const win = (k, t, x, y, z, w, h, dir, on = R() < 0.6) => k.dec(t + (on ? '' : '-'), x, y, z, w, h, dir);
const side = (w, d, dir, u, o = 0) =>
  dir == 0 ? [u, d / 2 + o] : dir == 1 ? [w / 2 + o, -u] : dir == 2 ? [-u, -d / 2 - o] : [-w / 2 - o, u];
const awn = (k, x, y, z, w, c, D = 0.5) => {
  const n = 5,
    u = w / n;
  for (let i = 0; i < n; i++) {
    const X = x + (i - 2) * u,
      q = i % 2 ? 'white' : c;
    k.poly(
      's',
      [
        [X - u / 2, y, z],
        [X + u / 2, y, z],
        [X + u / 2, y - 0.2, z + D],
        [X - u / 2, y - 0.2, z + D],
      ],
      q,
      [X, y - 3, z],
    ).poly(
      's',
      [
        [X - u / 2, y - 0.2, z + D],
        [X + u / 2, y - 0.2, z + D],
        [X + u / 2, y - 0.3, z + D],
        [X - u / 2, y - 0.3, z + D],
      ],
      q,
      [X, y - 0.3, z],
    );
  }
};
const facade = (k, w, d, n, F, t, ww, wh, gap, skip) => {
  for (let i = 0; i < n; i++)
    for (let dir = 0; dir < 4; dir++) {
      if (!i && !dir && skip) continue;
      const L = dir % 2 ? d : w,
        m = Math.max(1, Math.round(L / gap));
      for (let j = 0; j < m; j++) {
        const [x, z] = side(w, d, dir, ((j - (m - 1) / 2) * L) / m);
        win(k, t, x, i * F + 0.3, z, ww, wh, dir);
      }
    }
};
const ground = (k, w, d, shop, door = 'doorB') => {
  const z = d / 2;
  if (shop) {
    win(k, 'shop', w * 0.14, 0.1, z, w * 0.58, 0.72, 0, true);
    k.dec(door, -w * 0.33, 0, z, 0.62, 0.88, 0);
    awn(k, w * 0.14, 1.02, z, w * 0.64, shop);
  } else {
    k.dec(door, 0, 0, z, 0.7, 0.9, 0);
    for (const s of [-1, 1]) if (w > 1.9) win(k, 'sash', s * w * 0.32, 0.22, z, 0.62, 0.66, 0);
  }
};
const flatTop = (k, w, d, h, c, rim = 'paper') => {
  for (let s = 0; s < 4; s++) {
    const L = s % 2 ? d : w,
      n = Math.round(L / 0.24);
    for (let i = 0; i < n; i++) {
      const [x, z] = side(w, d, s, ((i - (n - 1) / 2) * L) / n, 0.05);
      k.box(x, h - 0.13, z, 0.09, 0.11, 0.09, rim, 0);
    }
  }
  k.box(0, h - 0.02, 0, w + 0.22, 0.13, d + 0.22, rim, 0.03);
  k.box(0, h + 0.1, 0, w + 0.02, 0.02, d + 0.02, c, 0);
  for (const s of [-1, 1])
    k.box(0, h + 0.1, s * (d / 2 + 0.04), w + 0.22, 0.16, 0.12, rim, 0).box(
      s * (w / 2 + 0.04),
      h + 0.1,
      0,
      0.12,
      0.16,
      d + 0.22,
      rim,
      0,
    );
};
const chimney = (k, x, y, z, h = 0.6) => k.box(x, y, z, 0.26, h, 0.26, 'steel', 0.02);
const tank = (k, x, y, z, c = 'slate') =>
  k.cyl(x, y, z, 0.24, 0.42, c, 0.24, 16).cyl(x, y + 0.42, z, 0.24, 0.08, c, 0.1, 16);
const hut = (k, x, y, z) =>
  k.box(x, y, z, 0.8, 0.62, 0.7, 'paper', 0.03).box(x, y + 0.62, z, 0.94, 0.07, 0.84, 'stone', 0);
const B = {
  bengal(k, w, d, n, c, r, shop, o = 0) {
    const F = 1.06,
      h = n * F;
    k.box(0, 0, 0, w, h, d, c, 0.04);
    for (let i = 1; i < n; i++) k.box(0, i * F - 0.05, 0, w + 0.08, 0.07, d + 0.08, 'paper', 0);
    facade(k, w, d, n, F, 'green', 0.74, 0.68, 0.98, 1);
    ground(k, w, d, shop, 'doorB');
    if (n > 1 && o % 2 == 0) {
      k.box(0, F - 0.04, d / 2 + 0.22, w * 0.84, 0.08, 0.46, 'paper', 0).box(
        0,
        F + 0.04,
        d / 2 + 0.43,
        w * 0.84,
        0.24,
        0.05,
        'slate',
        0,
      );
      for (const s of [-1, 1]) k.box(s * w * 0.42, F + 0.04, d / 2 + 0.22, 0.05, 0.24, 0.44, 'slate', 0);
    }
    flatTop(k, w, d, h, r);
    o % 3 == 0
      ? hut(k, -w * 0.18, h + 0.12, -d * 0.16)
      : o % 3 == 1
        ? tank(k, w * 0.24, h + 0.12, -d * 0.22)
        : (k
            .box(-w * 0.12, h + 0.12, d * 0.06, w * 0.6, 0.12, d * 0.5, 'wood', 0.02)
            .box(-w * 0.12, h + 0.2, d * 0.06, w * 0.54, 0.06, d * 0.44, 'lawn', 0),
          [-0.3, -0.05, 0.12].forEach((u, j) =>
            k.at(w * u, h + 0.2, d * (0.02 + j * 0.08), (k) => tree.bush(k, 0.6)),
          ),
          tank(k, w * 0.3, h + 0.12, -d * 0.28));
    return h + 0.8;
  },
  pink(k, w, d, n, c, r, shop, o = 0) {
    const F = 1.06,
      h = n * F;
    k.box(0, 0, 0, w, h, d, c, 0.04);
    for (let i = 1; i < n; i++) k.box(0, i * F - 0.05, 0, w + 0.1, 0.08, d + 0.1, 'paper', 0);
    facade(k, w, d, n, F, 'arch', 0.62, 0.72, 0.84, 1);
    ground(k, w, d, shop, 'door');
    flatTop(k, w, d, h, r);
    if (o % 3 == 0) chhatri(k, 0, h + 0.12, 0, 0.46, 'ochre');
    else if (o % 3 == 1) hut(k, -w * 0.18, h + 0.12, -d * 0.14);
    else {
      chhatri(k, -w * 0.28, h + 0.12, d * 0.2, 0.3, 'paper');
      chhatri(k, w * 0.28, h + 0.12, d * 0.2, 0.3, 'paper');
    }
    return h + 1;
  },
  deco(k, w, d, n, c, r, shop, o = 0) {
    const F = 1.06,
      h = n * F;
    k.box(0, 0, 0, w, h, d, c, 0.22);
    for (let i = 1; i < n; i++) k.box(0, i * F - 0.07, 0.05, w + 0.22, 0.09, d + 0.28, 'white', 0.02);
    facade(k, w, d, n, F, 'wide', 0.86, 0.62, 1, 1);
    ground(k, w, d, shop, 'doorB');
    k.box(0, h - 0.03, 0, w + 0.22, 0.14, d + 0.22, 'white', 0.04)
      .box(0, h + 0.1, 0, w - 0.1, 0.05, d - 0.1, r, 0)
      .box(0, h + 0.1, d / 2 - 0.16, w * 0.36, 0.62, 0.16, 'white', 0.04)
      .box(0, h + 0.1, d / 2 - 0.1, w * 0.16, 0.82, 0.16, r, 0.04);
    o % 2 ? tank(k, w * 0.26, h + 0.1, -d * 0.2) : hut(k, -w * 0.16, h + 0.1, -d * 0.18);
    return h + 0.9;
  },
  tower(k, w, d, n, c, r) {
    const h = n * 1.0;
    k.box(0, 0, 0, w + 0.24, 0.95, d + 0.24, 'stone', 0.04).box(0, 0.95, 0, w, h, d, c, 0.1);
    for (let s = 0; s < 4; s++) {
      const [x, z] = side(w, d, s, 0);
      k.dec('tower', x, 1.1, z, (s % 2 ? d : w) * 0.84, h - 0.3, s);
    }
    win(k, 'shop', 0, 0.12, d / 2 + 0.12, w * 0.8, 0.7, 0, true);
    k.box(0, h + 0.93, 0, w + 0.16, 0.12, d + 0.16, r, 0.03).box(
      w * 0.1,
      h + 1.05,
      -d * 0.1,
      w * 0.46,
      0.42,
      d * 0.46,
      'paper',
      0.04,
    );
    return h + 1.6;
  },
  hill(k, w, d, n, c, r, shop, o = 0) {
    const F = 1.04,
      h = n * F,
      rh = w * 0.5,
      e = 0.22;
    k.box(0, -0.6, 0, w, h + 0.6, d, c, 0.03);
    facade(k, w, d, n, F, 'sash', 0.68, 0.72, 0.96, 1);
    ground(k, w, d, shop, 'doorB');
    k.poly(
      's',
      [
        [-w / 2, h, d / 2],
        [w / 2, h, d / 2],
        [0, h + rh, d / 2],
      ],
      c,
      [0, h, 0],
    ).poly(
      's',
      [
        [-w / 2, h, -d / 2],
        [w / 2, h, -d / 2],
        [0, h + rh, -d / 2],
      ],
      c,
      [0, h, 0],
    );
    k.dec('round', 0, h + 0.16, d / 2, 0.4, 0.4, 0);
    const t = 0.12,
      X = w / 2 + e,
      sl = rh / (w / 2),
      y0 = h - e * sl,
      sn = 0.52;
    for (const s of [-1, 1]) {
      const P = (u, y) => [s * X * (1 - u), mix(y0, h + rh, u) + y],
        D = d / 2 + e;
      const slab = (u0, k0, y1, y2) => {
        const a = P(u0, y1),
          b = P(1, y1),
          a2 = P(u0, y2),
          b2 = P(1, y2);
        k.poly(
          's',
          [
            [...a2, -D],
            [...a2, D],
            [...b2, D],
            [...b2, -D],
          ],
          k0,
          [0, h - 9, 0],
        )
          .poly(
            's',
            [
              [...a, -D],
              [...a, D],
              [...b, D],
              [...b, -D],
            ],
            k0,
            [s * X, h + 9, 0],
          )
          .poly(
            's',
            [
              [...a, -D],
              [...a, D],
              [...a2, D],
              [...a2, -D],
            ],
            k0,
            [0, h, 0],
          );
        for (const z of [-D, D])
          k.poly(
            's',
            [
              [...a, z],
              [...b, z],
              [...b2, z],
              [...a2, z],
            ],
            k0,
            [0, h, 0],
          );
      };
      slab(0, r, 0, t);
      slab(sn, 'white', t - 0.01, t + 0.09);
    }
    chimney(k, w * 0.24, h + rh * 0.3, -d * 0.2, rh * 0.75);
    return h + rh + 0.3;
  },
};
const M = '#fdf9f1',
  MS = '#efe9de';

/* ---------- vehicles ---------- */
const wh = (k, x, z, r = 0.17, n = [1, -1]) => {
  for (const j of n)
    for (const i of [-1, 1])
      k.mesh3(
        geo('tyre', () => new T.CylinderGeometry(1, 1, 1, 20)),
        'ink',
        i * x,
        r,
        j * z,
        0,
        0,
        PI / 2,
        r,
        0.14,
        r,
      );
};
const beams = (k, x, y, z) => {
  for (const s of [-1, 1])
    k.mesh3(
      geo('tyre', () => 0),
      'paper',
      s * x,
      y,
      z,
      PI / 2,
      0,
      0,
      0.07,
      0.04,
      0.07,
      'b',
    );
};
const car = (k, c, top, L = 1.7) => {
  wh(k, 0.38, L * 0.3);
  k.box(0, 0.16, 0, 0.88, 0.36, L, c, 0.1)
    .box(0, 0.5, -0.06, 0.74, 0.3, L * 0.52, 'ink', 0.06)
    .box(0, 0.78, -0.06, 0.76, 0.06, L * 0.5, top, 0);
  beams(k, 0.3, 0.36, L / 2);
};
const toy = {
  amby(k) {
    wh(k, 0.4, 0.54);
    k.box(0, 0.16, 0, 0.92, 0.34, 1.86, 'ochre', 0.12)
      .box(0, 0.44, 0.58, 0.66, 0.13, 0.62, 'ochre', 0.05)
      .box(0, 0.5, -0.1, 0.76, 0.32, 0.94, 'ink', 0.08)
      .box(0, 0.8, -0.1, 0.8, 0.1, 0.96, 'ochre', 0.04)
      .box(0, 0.9, -0.1, 0.26, 0.1, 0.16, 'paper', 0);
    beams(k, 0.32, 0.36, 0.93);
  },
  taxi(k) {
    wh(k, 0.4, 0.5);
    k.box(0, 0.16, 0, 0.9, 0.36, 1.75, 'ink', 0.1)
      .box(0, 0.5, -0.06, 0.74, 0.3, 0.9, 'glass', 0.06)
      .box(0, 0.78, -0.06, 0.78, 0.1, 0.92, 'ochre', 0.03);
    beams(k, 0.3, 0.36, 0.875);
  },
  car(k, i = 0) {
    car(k, HUES[i % 5], 'paper');
  },
  auto(k) {
    wh(k, 0.3, 0.38, 0.15);
    k.box(0, 0.14, 0, 0.78, 0.4, 1.2, 'teal', 0.1)
      .box(0, 0.52, -0.12, 0.64, 0.36, 0.74, 'ink', 0.04)
      .box(0, 0.86, -0.06, 0.8, 0.12, 1, 'ochre', 0.05);
    beams(k, 0.24, 0.32, 0.6);
  },
  bus(k, c) {
    c = typeof c == 'string' ? c : 'coral';
    wh(k, 0.46, 0.85, 0.2);
    k.box(0, 0.2, 0, 1.08, 0.62, 2.7, c, 0.08)
      .box(0, 0.8, 0, 1.04, 0.46, 2.62, 'glass', 0.05)
      .box(0, 1.24, 0, 1.08, 0.12, 2.7, 'paper', 0.04);
    for (let i = 0; i < 4; i++) k.box(0, 0.8, -1 + i * 0.66, 1.07, 0.46, 0.08, 'paper', 0);
    beams(k, 0.38, 0.42, 1.35);
  },
  mini(k) {
    toy.bus(k, 'teal');
  },
  tram(k) {
    for (const j of [-1, 1]) {
      k.at(0, 0, j * 1.62, (k) => {
        wh(k, 0.42, 0.8, 0.15);
        k.box(0, 0.18, 0, 1.1, 0.62, 3, 'teal', 0.08)
          .box(0, 0.78, 0, 1.06, 0.52, 2.92, 'glass', 0.05)
          .box(0, 1.28, 0, 1.14, 0.12, 3.04, 'paper', 0.04)
          .box(0, 1.4, 0, 0.6, 0.1, 2, 'stone', 0.02)
          .box(0, 0.66, 0, 1.12, 0.1, 3.02, 'paper', 0);
        for (let i = 0; i < 5; i++) k.box(0, 0.78, -1.2 + i * 0.6, 1.09, 0.52, 0.07, 'paper', 0);
      });
    }
    k.box(0, 0.3, 0, 0.5, 0.3, 0.4, 'ink', 0)
      .beam([0, 1.5, 1.4], [0, 2, 0.9], 0.05, 'slate')
      .box(0, 1.98, 0.9, 0.8, 0.05, 0.05, 'slate', 0);
    beams(k, 0.36, 0.42, 3.13);
    k.at(0, 0, 0, (k) => beams(k, 0.36, 0.42, -3.13), PI);
  },
  nouka(k, c = 'brick') {
    k.mesh3(
      geo('hull', () => {
        const q = new T.SphereGeometry(1, 28, 12, 0, TAU, PI / 2, PI / 2),
          p = q.attributes.position;
        for (let i = 0; i < p.count; i++) {
          const z = p.getZ(i);
          p.setY(i, p.getY(i) * 0.5 + 0.42 * z * z * z * z);
        }
        q.computeVertexNormals();
        return q;
      }),
      c,
      0,
      0.28,
      0,
      0,
      0,
      0,
      0.46,
      0.6,
      1.5,
    ).mesh3(
      geo('deck', () => new T.CylinderGeometry(1, 1, 1, 28)),
      'sand',
      0,
      0.27,
      0,
      0,
      0,
      0,
      0.42,
      0.03,
      1.3,
    );
    k.mesh3(
      geo('can', () => new T.CylinderGeometry(1, 1, 1, 20, 1, true, -PI / 2, PI)),
      'ochre',
      0,
      0.28,
      -0.1,
      -PI / 2,
      0,
      0,
      0.36,
      1,
      0.44,
    ).mesh3(
      geo('can2', () => new T.CylinderGeometry(0.96, 0.96, 1, 20, 1, true, -PI / 2, PI).scale(-1, 1, 1)),
      'wood',
      0,
      0.28,
      -0.1,
      -PI / 2,
      0,
      0,
      0.36,
      0.99,
      0.44,
    );
  },
  sail(k, c = 'coral') {
    k.at(0, 0, 0, (k) => {
      k.mesh3(
        geo('hull', () => 0),
        'paper',
        0,
        0.28,
        0,
        0,
        0,
        0,
        0.46,
        0.6,
        1.35,
      ).mesh3(
        geo('deck', () => 0),
        'sand',
        0,
        0.27,
        0,
        0,
        0,
        0,
        0.42,
        0.03,
        1.18,
      );
    });
    k.cyl(0, 0.28, 0.1, 0.035, 2.1, 'wood');
    for (const s of [-1, 1])
      k.poly(
        's',
        [
          [s * 0.012, 2.35, 0.04],
          [s * 0.012, 0.6, -0.95],
          [s * 0.012, 0.6, 0.04],
        ],
        'white',
        [-s, 1, 0],
      ).poly(
        's',
        [
          [s * 0.012, 2.1, 0.18],
          [s * 0.012, 0.6, 0.9],
          [s * 0.012, 0.6, 0.18],
        ],
        c,
        [-s, 1, 0],
      );
  },
  ferry(k) {
    k.box(0, 0, 0, 1.2, 0.42, 3, 'slate', 0.12)
      .box(0, 0.4, 0, 1.24, 0.08, 3.04, 'paper', 0)
      .box(0, 0.48, -0.15, 0.95, 0.5, 1.9, 'paper', 0.05)
      .box(0, 0.98, -0.15, 1.1, 0.07, 2.1, 'stone', 0)
      .box(0, 1.05, 0.35, 0.6, 0.4, 0.6, 'paper', 0.04)
      .cyl(0, 1.05, -0.6, 0.15, 0.5, 'coral', 0.15, 16);
    for (let i = 0; i < 4; i++)
      for (const s of [1, 3])
        win(k, 'sash', s == 1 ? 0.475 : -0.475, 0.56, -0.85 + i * 0.48, 0.42, 0.34, s, true);
  },
  elephant(k) {
    for (const i of [-1, 1])
      for (const j of [-1, 1]) k.cyl(i * 0.27, 0, j * 0.36, 0.16, 0.55, 'steel', 0.15, 14);
    k.ball(0, 0.86, 0, 0.6, 'steel', 0.86)
      .ball(0, 1.12, 0.66, 0.4, 'steel')
      .box(0, 1.2, -0.05, 0.86, 0.12, 0.7, 'coral', 0.03)
      .box(0, 1.3, -0.05, 0.6, 0.3, 0.5, 'ochre', 0.05);
    for (const s of [-1, 1])
      k.mesh3(
        geo('ear', () => new T.SphereGeometry(1, 16, 10)),
        'steel',
        s * 0.42,
        1.12,
        0.56,
        0,
        s * 0.5,
        0,
        0.24,
        0.32,
        0.06,
      );
    for (let i = 0; i < 6; i++)
      k.ball(0, 1 - i * 0.15, 1 + Math.sin(i * 0.5) * 0.12, 0.13 - i * 0.009, 'steel');
  },
  camel(k) {
    for (const i of [-1, 1])
      for (const j of [-1, 1]) k.cyl(i * 0.15, 0, j * 0.32, 0.06, 0.7, 'sand', 0.07, 10);
    k.ball(0, 0.9, 0, 0.42, 'sand', 0.72)
      .ball(0, 1.24, -0.04, 0.22, 'sand')
      .box(0, 1.16, -0.04, 0.5, 0.1, 0.4, 'plum', 0.02);
    k.beam([0, 0.95, 0.36], [0, 1.5, 0.68], 0.17, 'sand').ball(0, 1.58, 0.8, 0.19, 'sand', 0.85);
  },
  balloon(k, c = ['coral', 'paper']) {
    const p = [
        [0.24, -1.35],
        [0.72, -0.92],
        [1.16, -0.3],
        [1.3, 0.25],
        [1.14, 0.82],
        [0.7, 1.24],
        [0.02, 1.42],
      ],
      crv = new T.CatmullRomCurve3(p.map((q) => new T.Vector3(q[0], q[1], 0))).getPoints(18);
    for (let s = 0; s < 12; s++) {
      const g = geo(
        'gore',
        () =>
          new T.LatheGeometry(
            crv.map((v) => new T.Vector2(v.x, v.y)),
            4,
            0,
            TAU / 12,
          ),
      );
      k.mesh3(g, c[s % 2], 0, 2.9, 0, 0, (s * TAU) / 12, 0, 1);
    }
    k.cyl(0, 0.75, 0, 0.3, 0.42, 'wood', 0.34, 18).cyl(0, 1.14, 0, 0.36, 0.07, 'sand', 0.36, 18);
    for (let i = 0; i < 4; i++) {
      const a = (i * PI) / 2;
      k.beam(
        [Math.cos(a) * 0.3, 1.18, Math.sin(a) * 0.3],
        [Math.cos(a) * 0.24, 1.6, Math.sin(a) * 0.24],
        0.025,
        'slate',
      );
    }
  },
  kite(k, c) {
    for (const o of [0.012, -0.012]) {
      k.poly(
        's',
        [
          [0, 0.7, o],
          [0.52, 0.1, o],
          [0, 0.1, o],
        ],
        c,
        [0, 0, 0],
      )
        .poly(
          's',
          [
            [0, 0.7, o],
            [-0.52, 0.1, o],
            [0, 0.1, o],
          ],
          'paper',
          [0, 0, 0],
        )
        .poly(
          's',
          [
            [0, -0.6, o],
            [0.52, 0.1, o],
            [0, 0.1, o],
          ],
          'paper',
          [0, 0, 0],
        )
        .poly(
          's',
          [
            [0, -0.6, o],
            [-0.52, 0.1, o],
            [0, 0.1, o],
          ],
          c,
          [0, 0, 0],
        );
    }
    for (let i = 0; i < 4; i++) k.box(Math.sin(i) * 0.05, -0.8 - i * 0.2, 0, 0.13, 0.08, 0.02, c, 0);
  },
  engine(k) {
    wh(k, 0.42, 0.42, 0.2, [1, 0, -1]);
    k.box(0, 0.2, 0, 0.92, 0.2, 2.1, 'ink', 0.03)
      .mesh3(
        geo('tyre', () => 0),
        'coral',
        0,
        0.82,
        0.32,
        PI / 2,
        0,
        0,
        0.4,
        1.3,
        0.4,
      )
      .mesh3(
        geo('tyre', () => 0),
        'ink',
        0,
        0.82,
        0.98,
        PI / 2,
        0,
        0,
        0.42,
        0.08,
        0.42,
      )
      .box(0, 0.4, -0.62, 0.94, 1, 0.8, 'coral', 0.05)
      .box(0, 1.4, -0.62, 1.08, 0.1, 0.96, 'ink', 0.03)
      .cyl(0, 1.18, 0.68, 0.1, 0.42, 'ink', 0.17, 18);
    for (const s of [1, 3]) win(k, 'sash', s == 1 ? 0.47 : -0.47, 0.85, -0.62, 0.62, 0.52, s, true);
    beams(k, 0.24, 0.4, 1.05);
  },
  coach(k, c = 'coral') {
    wh(k, 0.42, 0.64, 0.17);
    k.box(0, 0.18, 0, 0.98, 0.56, 2.1, c, 0.06)
      .box(0, 0.72, 0, 0.94, 0.42, 2.04, 'glass', 0.04)
      .box(0, 1.12, 0, 1.02, 0.12, 2.14, 'paper', 0.04);
    for (let i = 0; i < 4; i++) k.box(0, 0.72, -0.84 + i * 0.56, 0.97, 0.42, 0.08, 'paper', 0);
  },
  cabin(k, c) {
    k.box(0, -1.2, 0, 0.74, 0.34, 0.74, c, 0.06)
      .box(0, -0.88, 0, 0.7, 0.32, 0.7, 'glass', 0.04)
      .box(0, -0.58, 0, 0.78, 0.08, 0.78, c, 0.02)
      .beam([0, -0.5, 0], [0, 0, 0], 0.04, 'slate');
  },
};

/* ---------- slab and ground ---------- */
const HS = 13,
  TH = 2.9,
  rect = (cx, cz, w, d, r = 0.5) =>
    corners(
      [
        [cx - w / 2, cz - d / 2],
        [cx + w / 2, cz - d / 2],
        [cx + w / 2, cz + d / 2],
        [cx - w / 2, cz + d / 2],
      ],
      r,
    ),
  box2 = (x0, z0, x1, z1, r = 0.5) => rect((x0 + x1) / 2, (z0 + z1) / 2, x1 - x0, z1 - z0, r),
  poly2 = (p, r = 1.1) => corners(p, r),
  oval = (cx, cz, a, b, n = 72) =>
    Array.from({ length: n }, (_, i) => [cx + Math.cos((i / n) * TAU) * a, cz + Math.sin((i / n) * TAU) * b]);
const plate = (k, P, y, c, h = 0, bev = 0, hole) => {
  P = P.filter((p, i) => {
    const q = P[(i + P.length - 1) % P.length];
    return Math.hypot(p[0] - q[0], p[1] - q[1]) > 1e-4;
  });
  const s = new T.Shape(P.map((p) => new T.Vector2(p[0], -p[1])));
  if (hole) s.holes.push(new T.Path(hole.map((p) => new T.Vector2(p[0], -p[1]))));
  let g = h
    ? new T.ExtrudeGeometry(s, {
        depth: h - bev,
        bevelEnabled: !!bev,
        bevelSize: bev,
        bevelThickness: bev,
        bevelOffset: -bev,
        bevelSegments: 3,
        curveSegments: 1,
      })
    : new T.ShapeGeometry(s);
  if (g.index) g = g.toNonIndexed();
  const A = g.attributes.position.array,
    Nn = g.attributes.normal.array;
  if (h) {
    const M = new Map(),
      key = (i) =>
        Math.round(A[i] * 500) + ',' + Math.round(A[i + 1] * 500) + ',' + Math.round(A[i + 2] * 500);
    for (let i = 0; i < A.length; i += 3) {
      const q = key(i);
      M.has(q) ? M.get(q).push(i) : M.set(q, [i]);
    }
    const O = Nn.slice();
    for (const L of M.values())
      for (const i of L) {
        let x = 0,
          y = 0,
          z = 0;
        for (const j of L)
          if (O[i] * O[j] + O[i + 1] * O[j + 1] + O[i + 2] * O[j + 2] > 0.62) {
            x += O[j];
            y += O[j + 1];
            z += O[j + 2];
          }
        const l = Math.hypot(x, y, z) || 1;
        Nn[i] = x / l;
        Nn[i + 1] = y / l;
        Nn[i + 2] = z / l;
      }
  }
  k.mesh3([A, Nn], c, 0, y, 0, -PI / 2);
};
const land = (f, edge) => {
  const O = outline(1, 520),
    n = O.length;
  let s = O.findIndex((p, i) => f(...p) < 0 && f(...O[(i + n - 1) % n]) >= 0);
  if (s < 0) return O;
  const P = [];
  while (f(...O[s % n]) < 0) P.push(O[s++ % n]);
  let E = edge.filter((p) => rim(...p) > 0.02);
  const l = P[P.length - 1],
    D = (a, b) => Math.hypot(a[0] - b[0], a[1] - b[1]);
  if (D(E[0], l) > D(E[E.length - 1], l)) E = E.reverse();
  return [...P, ...E];
};
const bar = (k, x0, z0, x1, z1, w, y, c, dash) => {
  const L = Math.hypot(x1 - x0, z1 - z0),
    ux = (x1 - x0) / L,
    uz = (z1 - z0) / L,
    st = dash ? dash[0] + dash[1] : L;
  for (let s = dash ? dash[1] / 2 : 0; s < L - 0.01; s += st) {
    const e = Math.min(L, s + (dash ? dash[0] : L)),
      v = (a, o) => [x0 + ux * a - uz * o, y, z0 + uz * a + ux * o],
      P = [v(s, -w / 2), v(s, w / 2), v(e, w / 2), v(e, -w / 2)];
    for (const j of [0, 1, 2, 0, 2, 3]) k.vert('s', ...P[j], 0, 1, 0, c);
  }
};
const zebra = (k, x, z, ang, w = 2) => {
  for (let i = 0; i < 6; i++) {
    const u = ((i - 2.5) * w) / 6;
    ang
      ? bar(k, x + u, z - 0.42, x + u, z + 0.42, 0.16, 0.012, 'white')
      : bar(k, x - 0.42, z + u, x + 0.42, z + u, 0.16, 0.012, 'white');
  }
};
const off = (t, o, n = 160) =>
    track(
      Array.from({ length: n }, (_, i) => {
        const p = t.at((i / n) * t.len);
        return [p[0] - p[3] * o, p[1] + p[2] * o];
      }),
    ),
  ease = (x) => x * x * x * (x * (6 * x - 15) + 10),
  shuttle = (t, T, hold = 0.08) => {
    const u = (((t / T) % 1) + 1) % 1,
      m = 0.5 - hold;
    return u < m ? ease(u / m) : u < 0.5 ? 1 : u < 1 - hold ? 1 - ease((u - 0.5) / m) : 0;
  };
const stairs = (k, n, w, dx, c = 'paper') => {
  for (let i = 0; i < n; i++) k.box(-i * dx, -0.12 - i * 0.12, 0, dx + 0.02, 0.14, w, c, 0);
};
const glassTower = (k, w, d, h, o = {}) => {
  const f = o.fin || 0.3,
    c = o.c || 'paper';
  k.box(0, 0, 0, w + 0.3, 0.9, d + 0.3, 'stone', 0.04);
  for (let s = 0; s < 4; s++) {
    const [x, z] = side(w + 0.3, d + 0.3, s, 0);
    k.panel('g', 'glass', x, 0.12, z, (s % 2 ? d : w) * 0.92, 0.62, s, 0, 0.015);
  }
  k.box(0, 0.9, 0, w, h - 0.9, d, 'glass', 0.02, 'w');
  for (const s of [0, 1, 2, 3]) {
    const L = s % 2 ? d : w,
      n = Math.round(L / f);
    for (let i = 0; i <= n; i++) {
      const [x, z] = side(w, d, s, (i / n - 0.5) * L, 0.02);
      k.box(x, 0.9, z, s % 2 ? 0.06 : 0.045, h - 0.9, s % 2 ? 0.045 : 0.06, c, 0);
    }
  }
  for (let y = 0.9; y < h - 0.8; y += 0.6)
    for (let s = 0; s < 4; s++) {
      const L = s % 2 ? d : w,
        n = Math.round(L / f);
      for (let i = 0; i < n; i++)
        if (R() < 0.2) {
          const [x, z] = side(w, d, s, ((i + 0.5) / n - 0.5) * L);
          k.panel('g', 'glass', x, y + 0.05, z, L / n - 0.05, 0.54, s, 0, 0.006);
        }
    }
  for (let y = 1.5; y < h - 0.2; y += 0.6) k.box(0, y, 0, w + 0.05, 0.05, d + 0.05, c, 0);
  k.box(0, h - 0.04, 0, w + 0.14, 0.18, d + 0.14, c, 0.03).box(
    0,
    h + 0.14,
    0,
    w - 0.2,
    0.02,
    d - 0.2,
    'lawn',
    0,
  );
  k.box(-w * 0.12, h + 0.14, -d * 0.1, w * 0.42, 0.42, d * 0.42, 'paper', 0.03);
  k.at(w * 0.28, h + 0.14, d * 0.28, (k) => tree.bush(k, 0.8));
  k.at(-w * 0.28, h + 0.14, d * 0.3, (k) => tree.bush(k, 0.7));
  return h + 1;
};

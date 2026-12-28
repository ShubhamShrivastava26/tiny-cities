const chhatri = (k, x, y, z, r, c, t = '#fff3e2') => {
  for (const i of [-1, 1])
    for (const j of [-1, 1]) k.cyl(x + i * r * 0.62, y, z + j * r * 0.62, 0.07, r * 1.05, t, 0.06, 6);
  k.box(x, y - 0.02, z, r * 1.7, 0.1, r * 1.7, t, 0, 'd')
    .cyl(x, y + r * 1.02, z, r * 1.28, 0.1, t, r * 1.1, 12)
    .dome(x, y + r * 1.08, z, r * 0.84, c);
};

/* ---------- landmarks ---------- */
function howrah(k) {
  const c = 'steel',
    c2 = 'steel',
    L = 13,
    Y = 1.5;
  k.box(0, Y - 0.18, 0, L + 1, 0.26, 2.9, '#e8ecf8', 0.06).box(
    0,
    Y + 0.07,
    0,
    L + 1,
    0.05,
    2.1,
    '#cfd2d8',
    0,
    'd',
  );
  for (let i = 0; i < 13; i++) k.box((i - 6) * 1.05, Y + 0.115, 0, 0.5, 0.02, 0.07, '#fff', 0, 'd');
  const top = (x) => {
    const a = Math.abs(x);
    return a < 4.1
      ? Y + 4.9 - 2.2 * Math.sin((((4.1 - a) / 4.1) * PI) / 2)
      : Y + 4.9 - (a - 4.1) * (4.2 / 2.9);
  };
  for (const s of [-1, 1]) {
    const z = s * 1.35,
      n = 26,
      P = [];
    for (let i = 0; i <= n; i++) {
      const x = (i / n - 0.5) * 14;
      P.push(x);
    }
    for (let i = 0; i < n; i++) {
      const a = P[i],
        b = P[i + 1];
      k.beam([a, top(a), z], [b, top(b), z], 0.19, c, 's');
      k.beam([a, Y + 0.12, z], [b, Y + 0.12, z], 0.15, c2, 's');
      if (i % 2 == 0) {
        k.beam([a, Y + 0.1, z], [a, top(a), z], 0.1, c);
        const m = (a + P[Math.min(n, i + 2)]) / 2;
        k.beam([a, Y + 0.1, z], [P[i + 2], top(P[i + 2]), z], 0.07, c2);
        k.beam([a, top(a), z], [P[i + 2], Y + 0.1, z], 0.07, c2);
      }
    }
    for (const t of [-1, 1])
      k.box(t * 4.1, -1.6, z, 0.46, Y + 1.6 + 5, 0.42, c, 0.05).ball(
        t * 4.1,
        Y + 5.1,
        z,
        0.12,
        '#fff',
        1,
        'g',
      );
  }
  for (let i = 0; i <= 12; i++) {
    const x = (i - 6) * 1.12;
    if (top(x) - Y > 1.6) k.beam([x, top(x), -1.35], [x, top(x), 1.35], 0.09, c);
  }
  for (const t of [-1, 1]) {
    for (let i = 0; i < 2; i++) {
      k.beam([t * 4.1, Y + 2.2 + i * 1.3, -1.35], [t * 4.1, Y + 3.4 + i * 1.3, 1.35], 0.09, c2);
      k.beam([t * 4.1, Y + 2.2 + i * 1.3, 1.35], [t * 4.1, Y + 3.4 + i * 1.3, -1.35], 0.09, c2);
    }
    k.box(t * 4.1, -1.8, 0, 1.1, 2.1, 3.6, 'stone', 0.08);
  }
  for (let i = 0; i < 9; i++)
    for (const s of [-1, 1]) k.ball((i - 4) * 1.5, Y + 0.75, s * 1.2, 0.001, '#fff', 1, 'x');
}
function victoria(k) {
  k.box(0, 0, 0, 10.4, 0.3, 5.6, '#f3e9f0', 0.08).box(0, 0.28, 0, 9.6, 0.26, 4.9, M, 0.06);
  for (let i = 0; i < 3; i++) k.box(0, 0.02 + i * 0.13, 2.9 - i * 0.16, 2.8, 0.13, 0.5, M, 0.02, 'd');
  const wing = (x, w) => {
    k.box(x, 0.5, 0, w, 1.9, 3.2, M, 0.05)
      .box(x, 2.36, 0, w + 0.24, 0.16, 3.44, MS, 0.03)
      .box(x, 2.5, 0, w, 0.24, 3.2, M, 0.03);
    const n = Math.round(w / 0.72);
    for (let i = 0; i < n; i++)
      for (const d of [0, 2]) {
        const u = ((i - (n - 1) / 2) * w) / n;
        win(k, 'arch', x + (d ? -u : u), 0.7, d ? -1.6 : 1.6, 0.52, 1.2, d);
        k.cyl(x + u + (w / n / 2) * (i < n - 1 ? 1 : 0), 0.5, d ? -1.72 : 1.72, 0.07, 1.85, M, 0.07, 6);
      }
  };
  wing(-2.9, 3);
  wing(2.9, 3);
  k.box(0, 0.5, 0, 2.9, 2.9, 3.9, M, 0.06).box(0, 3.35, 0, 3.2, 0.18, 4.2, MS, 0.03);
  k.mesh3(
    geo('bigA', () => new T.CylinderGeometry(1, 1, 0.2, 20, 1, false, -PI / 2, PI)),
    MS,
    0,
    2.1,
    1.95,
    PI / 2,
    0,
    0,
    1.05,
    1,
    1.05,
  );
  k.box(0, 0.5, 1.96, 2.1, 1.62, 0.2, MS, 0.02, 'd').dec('fan', 0, 0.55, 2.06, 1.5, 2.3, 0, '#fff4f8');
  for (const s of [-1, 1]) k.cyl(s * 1.22, 0.5, 2.02, 0.13, 2.8, M, 0.12, 8);
  k.cyl(0, 3.5, 0, 1.5, 0.3, M, 1.5, 20).cyl(0, 3.8, 0, 1.22, 1, M, 1.2, 20);
  for (let i = 0; i < 14; i++) {
    const a = (i / 14) * TAU;
    k.cyl(Math.cos(a) * 1.36, 3.8, Math.sin(a) * 1.36, 0.07, 1, M, 0.07, 6);
  }
  k.cyl(0, 4.78, 0, 1.52, 0.14, MS, 1.52, 20).mesh3(
    geo(
      'vd',
      () =>
        new T.LatheGeometry(
          [
            [1, 0],
            [1.02, 0.2],
            [0.97, 0.5],
            [0.84, 0.82],
            [0.62, 1.08],
            [0.34, 1.24],
            [0.2, 1.28],
            [0.2, 1.5],
            [0.12, 1.66],
            [0, 1.7],
          ].map((p) => new T.Vector2(...p)),
          22,
        ),
    ),
    M,
    0,
    4.9,
    0,
    0,
    0,
    0,
    1.3,
  );
  for (let i = 0; i < 10; i++) {
    const a = (i / 10) * TAU,
      p = (t) => [
        Math.cos(a) * 1.34 * Math.cos(t),
        4.98 + 1.42 * Math.sin(t),
        Math.sin(a) * 1.34 * Math.cos(t),
      ];
    k.beam(p(0), p(0.6), 0.05, MS).beam(p(0.6), p(1.15), 0.05, MS);
  }
  k.cone(0, 7.05, 0, 0.14, 0.55, 'slate', 8)
    .box(0, 7.35, 0, 0.5, 0.07, 0.1, 'slate', 0)
    .ball(0, 7.62, 0, 0.1, 'slate');
  for (const i of [-1, 1])
    for (const j of [-1, 1]) {
      const x = i * 4.4,
        z = j * 1.75;
      k.cyl(x, 0.5, z, 0.72, 2.5, M, 0.68, 14).cyl(x, 2.95, z, 0.86, 0.14, MS, 0.86, 14);
      for (let q = 0; q < 6; q++)
        k.cyl(
          x + Math.cos((q * PI) / 3) * 0.5,
          3.08,
          z + Math.sin((q * PI) / 3) * 0.5,
          0.06,
          0.62,
          M,
          0.06,
          5,
        );
      k.cyl(x, 3.68, z, 0.72, 0.1, MS, 0.66, 14).dome(x, 3.76, z, 0.56, M, 1);
      win(k, 'arch', x, 1, z + j * 0.72, 0.5, 1.2, j > 0 ? 0 : 2, true);
    }
  for (const s of [-1, 1]) {
    k.box(s * 3, 0.12, 4.6, 3.4, 0.16, 1.7, '#fff0e0', 0.05).box(
      s * 3,
      0.2,
      4.6,
      3,
      0.1,
      1.3,
      '#5fc8ee',
      0.02,
      'd',
    );
    k.cyl(s * 3, 0.28, 4.6, 0.1, 0.4, M, 0.16, 8).ball(s * 3, 0.78, 4.6, 0.13, '#d8f6ff');
    for (let i = 0; i < 4; i++)
      k.at(s * (1.3 + i * 1.15), 0, 5.75, (k) => tree.bush(k, 0.75, i % 2 ? 'pink' : 'green'));
  }
  k.cyl(0, 0.0, 4.7, 0.55, 0.35, M, 0.45, 10)
    .box(0, 0.35, 4.7, 0.5, 0.7, 0.4, 'slate', 0.08)
    .ball(0, 1.2, 4.7, 0.17, 'slate');
}
function dakshineswar(k) {
  const c = '#fff3dc',
    r = '#e2574c';
  k.box(0, 0, 0, 6, 0.3, 6, '#ffe2c8', 0.08).box(0, 0.28, 0, 5.2, 0.3, 5.2, '#fff', 0.05);
  for (let i = 0; i < 4; i++) k.box(0, 0.02 + i * 0.14, 3 - i * 0.15, 2, 0.14, 0.5, '#fff', 0.02, 'd');
  k.box(0, 0.55, 0, 4, 2.3, 4, c, 0.06);
  for (let d = 0; d < 4; d++)
    for (let i = 0; i < 3; i++) {
      const [x, z] = side(4, 4, d, (i - 1) * 1.2);
      k.dec('fan', x, 0.6, z, 0.9, 1.5, d);
      k.dec('stripe', ...(([a, b]) => [a, 2.2, b])(side(4, 4, d, (i - 1) * 1.2, 0.01)), 0.9, 0.1, d);
    }
  const roof = (y, w) => {
    for (let i = 0; i < 4; i++) {
      const n = 8;
      for (let j = 0; j < n; j++) {
        const u = ((j + 0.5) / n) * 2 - 1,
          [x, z] = side(w, w, i, (u * w) / 2, 0.14);
        k.at(
          x,
          y + (1 - u * u) * 0.24,
          z,
          (k) => k.box(0, 0, 0, w / n + 0.03, 0.2, 0.34, r, 0.04, 'd'),
          (i * PI) / 2,
        );
      }
    }
    k.box(0, y - 0.02, 0, w, 0.36, w, c, 0.1);
  };
  const ratna = (x, y, z, s) => {
    k.at(
      x,
      y,
      z,
      (k) => {
        k.box(0, 0, 0, 1, 1, 1, c, 0.05);
        for (let d = 0; d < 4; d++)
          k.dec('fan', ...(([a, b]) => [a, 0.05, b])(side(1, 1, d, 0)), 0.66, 0.82, d);
        k.box(0, 0.98, 0, 1.24, 0.12, 1.24, r, 0.04, 'd');
        k.mesh3(
          geo('rat', () => {
            const q = new T.LatheGeometry(
                [
                  [0.62, 0],
                  [0.66, 0.2],
                  [0.6, 0.55],
                  [0.42, 0.95],
                  [0.2, 1.25],
                  [0.08, 1.4],
                  [0, 1.5],
                ].map((p) => new T.Vector2(...p)),
                16,
              ),
              p = q.attributes.position;
            for (let j = 0; j < p.count; j++) {
              const a = Math.atan2(p.getZ(j), p.getX(j)),
                f = 1 + 0.07 * Math.cos(a * 8);
              p.setX(j, p.getX(j) * f);
              p.setZ(j, p.getZ(j) * f);
            }
            q.computeVertexNormals();
            return q;
          }),
          c,
          0,
          1.08,
          0,
        );
        k.ball(0, 2.6, 0, 0.12, '#ffcf4a').cone(0, 2.68, 0, 0.05, 0.5, '#ffcf4a', 6);
      },
      0,
      s,
    );
  };
  roof(2.85, 4.1);
  for (const i of [-1, 1]) for (const j of [-1, 1]) ratna(i * 1.55, 3.1, j * 1.55, 0.8);
  k.box(0, 3.1, 0, 2.5, 1.3, 2.5, c, 0.06);
  for (let d = 0; d < 4; d++) k.dec('fan', ...(([a, b]) => [a, 3.3, b])(side(2.5, 2.5, d, 0)), 1, 1, d);
  roof(4.4, 2.6);
  for (const i of [-1, 1]) for (const j of [-1, 1]) ratna(i * 0.95, 4.65, j * 0.95, 0.6);
  ratna(0, 4.6, 0, 1.25);
}
function station(k) {
  const c = '#e8705c',
    t = '#fff0d8';
  k.box(0, 0, 0, 3, 2.3, 8.4, c, 0.06).box(0, 2.24, 0, 3.3, 0.16, 8.7, t, 0.03);
  for (let i = 0; i < 8; i++) {
    win(k, 'arch', 1.5, 0.1, (i - 3.5) * 1.02, 0.78, 1.15, 1);
    win(k, 'sash', 1.5, 1.4, (i - 3.5) * 1.02, 0.55, 0.66, 1);
  }
  for (let d = 0; d < 4; d += 2)
    for (let i = 0; i < 3; i++) win(k, 'arch', (i - 1) * 0.9, 0.4, d ? -4.2 : 4.2, 0.62, 1.3, d);
  k.box(0.55, 0, 0, 2.6, 3.2, 2.4, c, 0.06)
    .box(0.55, 3.14, 0, 2.9, 0.16, 2.7, t, 0.03)
    .dec('fan', 1.86, 0.1, 0, 1.7, 2.5, 1);
  k.dec('balus', 0, 2.4, 4.2, 3, 0.4, 0);
  for (const s of [-1, 1]) {
    const z = s * 1.7;
    k.box(1.15, 0, z, 1.25, 4.5, 1.25, c, 0.06);
    for (const y of [2.3, 3.3, 4.45]) k.box(1.15, y, z, 1.5, 0.14, 1.5, t, 0.03, 'd');
    for (let d = 0; d < 4; d++)
      k.dec(
        'clock',
        1.15 + Math.sin((d * PI) / 2) * 0.63,
        3.5,
        z + Math.cos((d * PI) / 2) * 0.63,
        0.86,
        0.86,
        d,
      );
    win(k, 'arch', 1.78, 2.5, z, 0.5, 0.76, 1, true);
    k.mesh3(
      geo('sqd', () => new T.CylinderGeometry(0.18, 0.95, 1, 4, 1)),
      '#4fa08c',
      1.15,
      5.1,
      z,
      0,
      PI / 4,
      0,
      0.98,
      1,
      0.98,
    )
      .ball(1.15, 5.72, z, 0.14, '#ffcf4a')
      .cone(1.15, 5.8, z, 0.05, 0.55, '#ffcf4a', 6);
  }
  k.prism(-0.2, 2.4, -2.9, 2.6, 0.8, 2.4, '#4fa08c', 0.5).prism(
    -0.2,
    2.4,
    2.9,
    2.6,
    0.8,
    2.4,
    '#4fa08c',
    0.5,
  );
}
function stadium(k) {
  const N = 48;
  k.lathe(
    0,
    0,
    0,
    1,
    'paper',
    [
      [3.7, 0],
      [3.95, 1.5],
      [3.8, 1.62],
      [3.6, 1.5],
    ],
    N,
  ).lathe(
    0,
    0,
    0,
    1,
    'teal',
    [
      [2.55, 0.32],
      [2.95, 0.72],
    ]
      .reverse()
      .concat([])
      .reverse(),
    N,
  );
  for (const [a, b, y, c] of [
    [2.5, 2.95, 0.3, 'teal'],
    [2.95, 3.35, 0.72, 'paper'],
    [3.35, 3.72, 1.12, 'teal'],
  ])
    k.lathe(
      0,
      0,
      0,
      1,
      c,
      [
        [a, y - 0.3],
        [a, y],
        [b, y],
      ].map((p) => p),
      N,
    );
  for (const [a, b, y, c] of [
    [2.5, 2.95, 0.3, 'teal'],
    [2.95, 3.35, 0.72, 'paper'],
    [3.35, 3.75, 1.12, 'teal'],
  ])
    for (let i = 0; i < N; i++) {
      const p = (i / N) * TAU,
        q = ((i + 1) / N) * TAU,
        f = (r, t) => [Math.cos(t) * r, y, Math.sin(t) * r],
        o = (r, t, h) => [Math.cos(t) * r, h, Math.sin(t) * r];
      k.poly('s', [f(a, p), f(b, p), f(b, q), f(a, q)], c, [0, -9, 0]).poly(
        's',
        [o(a, p, y - 0.42), o(a, p, y), o(a, q, y), o(a, q, y - 0.42)],
        c,
        [Math.cos(p) * 9, y, Math.sin(p) * 9],
      );
    }
  k.cyl(0, 0, 0, 2.5, 0.05, 'sage', 2.5, 48).box(0, 0.05, 0, 0.4, 0.02, 1.5, 'sand', 0);
  for (let i = 0; i < 4; i++) {
    const a = (i * PI) / 2 + PI / 4;
    k.cyl(Math.cos(a) * 4.1, 0, Math.sin(a) * 4.1, 0.08, 4, 'steel', 0.06);
    k.at(
      Math.cos(a) * 4.1,
      3.9,
      Math.sin(a) * 4.1,
      (k) => k.box(0, 0, 0, 1.1, 0.62, 0.12, 'slate', 0.02).panel('g', 'glass', 0, 0.07, 0.06, 0.96, 0.48, 0),
      -PI / 2 - a,
    );
  }
}
function pandal(k) {
  k.box(0, 0, 0, 3.4, 0.2, 3, '#ffe2c0', 0.05);
  for (const i of [-1, 1])
    for (const j of [-1, 1]) k.box(i * 1.35, 0.2, j * 1.1, 0.24, 2.2, 0.24, '#ffd04a', 0.05);
  k.box(0, 0.2, -1.1, 2.8, 2.2, 0.12, '#e83f6f', 0.02).dec('pandal', 0, 0.2, -1.02, 2.7, 2.2, 0);
  for (const s of [-1, 1]) k.dec('pandal', s * 1.4, 0.2, 0, 2.2, 2.2, s > 0 ? 1 : 3);
  k.mesh3(
    geo('ar', () => new T.TorusGeometry(1, 0.14, 8, 18, PI)),
    '#ffd04a',
    0,
    1.5,
    1.16,
    0,
    0,
    0,
    1.15,
    0.95,
    1,
  );
  k.box(0, 2.38, 0, 3.3, 0.26, 2.9, '#ff9a45', 0.08);
  for (let i = 0; i < 3; i++)
    k.mesh3(
      geo('tent', () => new T.CylinderGeometry(0.55, 1, 1, 4)),
      ['#e83f6f', '#ffd04a', '#e83f6f'][i],
      0,
      2.95 + i * 0.62,
      0,
      0,
      PI / 4,
      0,
      2.1 - i * 0.62,
      0.62,
      1.8 - i * 0.52,
    );
  k.ball(0, 4.7, 0, 0.2, '#ffcf4a').cone(0, 4.8, 0, 0.08, 0.7, '#ffcf4a', 6);
  for (let i = 0; i < 12; i++)
    k.ball(-1.5 + i * 0.273, 2.3 - Math.sin((i / 11) * PI) * 0.24, 1.5, 0.06, '#fff', 1, 'g');
  k.dec('sign3', 0, 2.46, 1.47, 1.3, 0.6, 0);
}
function windPalace(k) {
  const lt = M,
    W = [8.6, 8.6, 6.9, 5.1, 3.2];
  k.box(0, 0, 0.1, 9.6, 0.4, 3.4, '#ffe6c8', 0.1);
  for (let i = 0; i < 3; i++) k.box(0, i * 0.13, 2 - i * 0.16, 2.6, 0.13, 0.5, M, 0.02, 'd');
  W.forEach((w, i) => {
    const y = 0.4 + i * 1.5,
      n = [7, 7, 5, 4, 1][i],
      c = 'pinkA';
    k.box(0, y, -0.2, w, 1.5, 1.9 - i * 0.12, c, 0.06).box(
      0,
      y + 1.36,
      -0.2,
      w + 0.26,
      0.14,
      2.15 - i * 0.12,
      lt,
      0.04,
    );
    for (let j = 0; j < n; j++) {
      if (!i && j == 3) continue;
      const x = (j - (n - 1) / 2) * 1.2,
        z = 0.7 - i * 0.06;
      k.cyl(x, y + 0.12, z, 0.5, 0.98, 'pinkB', 0.5, 8)
        .cyl(x, y + 0.02, z, 0.57, 0.12, lt, 0.57, 8)
        .cyl(x, y + 1.04, z, 0.58, 0.08, lt, 0.58, 8);
      for (const a of [-1, 0, 1])
        k.at(x, y + 0.2, z, (k) => win(k, a ? 'arch' : 'jali', 0, 0, 0.46, 0.34, 0.76, 0), (a * PI) / 4);
      k.mesh3(
        geo('dome', () => 0),
        i % 2 ? 'paper' : 'sand',
        x,
        y + 1.1,
        z,
        0,
        0,
        0,
        0.5,
        0.36,
        0.5,
      ).ball(x, y + 1.62, z, 0.06, '#ffcf4a');
    }
    if (i > 1) for (const s of [-1, 1]) k.dome(s * (w / 2 + 0.45), y, -0.1, 0.38, 'sand', 0.95);
    const b = Math.round(w / 1.2);
    for (let j = 0; j < b; j++)
      win(k, 'arch', (j - (b - 1) / 2) * 1.2, y + 0.3, -1.15 + i * 0.06, 0.6, 0.9, 2);
  });
  k.dome(0, 7.9, -0.1, 0.75, '#ffcf4a', 0.95);
  k.dec('door', 0, 0.4, 0.78, 1.1, 1.36, 0);
}
function fort(k) {
  const c = 'honey',
    d = 'honey';
  const W = (x, z, w, l) => {
    k.box(x, -3.6, z, w, 5, l, c, 0.06);
    const n = (Math.max(w, l) / 0.55) | 0;
    for (let i = 0; i < n; i++)
      k.box(
        w > l ? x - w / 2 + 0.3 + i * 0.55 : x,
        1.36,
        w > l ? z : z - l / 2 + 0.3 + i * 0.55,
        0.34,
        0.34,
        0.34,
        d,
        0.08,
        'd',
      );
  };
  W(0, 2.4, 8.4, 0.6);
  W(0, -2.4, 8.4, 0.6);
  W(4.1, 0, 0.6, 5);
  W(-4.1, 0, 0.6, 5);
  for (const i of [-1, 0, 1])
    for (const j of [-1, 1]) {
      if (!i && j < 0) continue;
      const x = i * 4.1 + (i ? 0 : -1.9),
        z = j * 2.4;
      k.cyl(x, -3.6, z, 0.9, 5.7, c, 0.76, 14).cyl(x, 2, z, 0.95, 0.24, '#fff3e2', 0.95, 14);
      i ? chhatri(k, x, 2.22, z, 0.6, '#ff8a7a') : 0;
    }
  k.box(-0.4, 0, -0.5, 5, 2.5, 2.4, '#ffe9bd', 0.06)
    .box(-0.4, 2.44, -0.5, 5.3, 0.16, 2.7, M, 0.03)
    .box(0.6, 2.5, -0.6, 2.6, 1.5, 1.8, '#fff0cc', 0.06)
    .box(0.6, 3.94, -0.6, 2.9, 0.14, 2.1, M, 0.03);
  for (let i = 0; i < 5; i++) win(k, 'arch', -2.4 + i, 0.7, 0.7, 0.62, 1.2, 0);
  for (let i = 0; i < 3; i++) win(k, 'jali', -0.2 + i * 0.8, 2.75, 0.3, 0.55, 0.95, 0);
  chhatri(k, 0.6, 4.06, -0.6, 0.72, '#ffcf4a');
  for (const x of [-2.4, -1.4]) chhatri(k, x, 2.58, -0.5, 0.44, '#ff8a7a');
  k.dec('fan', 1.3, -1.1, 2.72, 1.7, 2.3, 0);
  for (let i = 0; i < 4; i++) k.box(1.3, -1.2 - i * 0.35, 3 + i * 0.4, 1.8, 0.3, 0.5, '#fff0cc', 0.04);
}
function lakePalace(k) {
  k.box(0, -1.4, 0, 5, 2.6, 3.6, '#ffe7a8', 0.08)
    .box(0, 1.16, 0, 5.4, 0.16, 4, M, 0.04)
    .box(0, 1.3, 0, 3, 1.2, 2, '#fff0c4', 0.06)
    .box(0, 2.46, 0, 3.3, 0.14, 2.3, M, 0.03);
  for (const i of [-1, 1]) for (const j of [-1, 1]) chhatri(k, i * 2.1, 1.3, j * 1.4, 0.5, '#ff8a9a');
  chhatri(k, 0, 2.6, 0, 0.7, '#ffcf4a');
  for (let i = 0; i < 5; i++)
    for (const d of [0, 2]) win(k, 'arch', (i - 2) * 0.95, 0.05, d ? -1.8 : 1.8, 0.66, 0.95, d);
  for (let i = 0; i < 3; i++) win(k, 'jali', (i - 1) * 0.9, 1.4, 1, 0.6, 0.95, 0);
}
function sundial(k) {
  k.box(0, 0, 0, 4.4, 0.14, 4.4, '#ffe6c8', 0.04);
  k.poly(
    's',
    [
      [-0.3, 0.1, 1.8],
      [0.3, 0.1, 1.8],
      [0.3, 3.4, -1.6],
      [-0.3, 3.4, -1.6],
    ],
    '#ffc34f',
    [0, 0, -1.5],
  );
  for (const s of [-1, 1])
    k.poly(
      's',
      [
        [s * 0.3, 0.1, 1.8],
        [s * 0.3, 0.1, -1.6],
        [s * 0.3, 3.4, -1.6],
      ],
      '#ffd877',
      [0, 1, -0.5],
    );
  k.box(0, 0.1, -1.6, 0.6, 3.3, 0.12, '#ffcf66', 0.02);
  for (let i = 0; i < 12; i++) k.box(0, 0.14 + i * 0.265, 1.6 - i * 0.275, 0.4, 0.1, 0.2, '#fff', 0, 'd');
  for (const s of [-1, 1])
    k.mesh3(
      geo('qd', () => new T.TorusGeometry(1, 0.14, 6, 14, PI / 2)),
      '#fff3e2',
      s * 0.35,
      1.7,
      -0.2,
      0,
      0,
      s > 0 ? -PI / 2 : PI,
      1.5,
      1.5,
      2.4,
    );
  k.dome(0, 3.4, -1.6, 0.34, '#ff8a7a');
  k.cyl(1.5, 0.1, 1.5, 0.5, 0.25, '#ff9d94', 0.5, 14).cyl(-1.5, 0.1, 1.5, 0.5, 0.25, '#ff9d94', 0.5, 14);
}
function gateway(k) {
  const c = 'honey',
    d = 'sand',
    s = new T.Shape();
  s.moveTo(-3.6, 0);
  s.lineTo(3.6, 0);
  s.lineTo(3.6, 4.4);
  s.lineTo(-3.6, 4.4);
  s.closePath();
  const A = (x, w, h) => {
    const q = new T.Path();
    q.moveTo(x - w, 0);
    q.lineTo(x - w, h);
    q.quadraticCurveTo(x - w, h + w * 0.9, x, h + w * 1.2);
    q.quadraticCurveTo(x + w, h + w * 0.9, x + w, h);
    q.lineTo(x + w, 0);
    q.closePath();
    s.holes.push(q);
  };
  A(0, 1.1, 1.8);
  A(-2.45, 0.6, 1.3);
  A(2.45, 0.6, 1.3);
  k.box(0, -1.2, 0, 8.8, 1.5, 4.2, '#ffecc8', 0.1);
  for (let i = 0; i < 4; i++) k.box(0, -0.3 - i * 0.2, 2.3 + i * 0.32, 5, 0.3, 0.4, '#ffecc8', 0.03);
  k.at(0, 0.3, 0, (k) => {
    k.mesh3(
      geo(
        'gw',
        () =>
          new T.ExtrudeGeometry(s, {
            depth: 2.3,
            bevelEnabled: true,
            bevelSize: 0.05,
            bevelThickness: 0.05,
            bevelSegments: 1,
            curveSegments: 10,
          }),
      ),
      c,
      0,
      0,
      -1.15,
    );
    for (const y of [3.3, 4.35]) k.box(0, y, 0, 7.6, 0.16, 2.8, y > 4 ? M : d, 0.04);
    for (let i = 0; i < 9; i++)
      for (const q of [0, 2])
        win(k, 'jali', (i - 4) * 0.78 * (q ? -1 : 1), 3.55, q ? -1.16 : 1.16, 0.5, 0.66, q);
    k.box(0, 4.45, 0, 3.4, 0.7, 2.4, c, 0.08)
      .cyl(0, 5.1, 0, 1.25, 0.3, M, 1.2, 20)
      .dome(0, 5.35, 0, 1.15, 'honey', 1);
    for (const x of [-1.65, 1.65, -3.45, 3.45])
      for (const z of [-1.15, 1.15]) {
        k.cyl(x, 0, z, 0.34, 4.6, d, 0.3, 10).cyl(x, 4.5, z, 0.44, 0.14, M, 0.44, 10);
        for (let q = 0; q < 4; q++)
          k.cyl(
            x + Math.cos((q * PI) / 2) * 0.24,
            4.62,
            z + Math.sin((q * PI) / 2) * 0.24,
            0.04,
            0.5,
            M,
            0.04,
            5,
          );
        k.dome(x, 5.1, z, 0.34, 'honey', 1.1);
      }
  });
}
function terminus(k) {
  const c = 'honey',
    t = '#fff3dc',
    r = 'teal';
  k.box(0, 0, 0, 10, 2.6, 3, c, 0.06).box(0, 2.54, 0, 10.3, 0.16, 3.3, t, 0.03);
  for (let f = 0; f < 2; f++)
    for (let i = 0; i < 11; i++)
      if (Math.abs(i - 5) > 1)
        for (const d of [0, 2])
          win(
            k,
            f ? 'sash' : 'arch',
            (i - 5) * 0.9 * (d ? -1 : 1),
            0.2 + f * 1.25,
            d ? -1.5 : 1.5,
            0.62,
            f ? 0.8 : 1.05,
            d,
          );
  k.box(0, 0, 0.2, 2.9, 3.8, 3.4, c, 0.06).dec('fan', 0, 0.1, 1.92, 1.6, 2.1, 0);
  k.dec('clock', 0, 2.4, 1.92, 1.1, 1.1, 0);
  k.box(0, 3.74, 0.2, 3.2, 0.16, 3.7, t, 0.03).cyl(0, 3.9, 0.2, 1.25, 0.9, c, 1.2, 12);
  for (let i = 0; i < 8; i++) k.at(0, 4, 0.2, (k) => win(k, 'arch', 0, 0, 1.2, 0.5, 0.7, 0), (i * PI) / 4);
  k.dome(0, 4.8, 0.2, 1.35, r, 1.15).cone(0, 6.5, 0.2, 0.1, 0.9, '#ffcf4a', 6);
  for (const s of [-1, 1]) {
    k.prism(s * 3.2, 2.68, 0, 1.8, 1.3, 3.3, r, 0.4);
    for (const x of [1.65, 4.9])
      for (const z of [1.5, -1.3]) {
        k.cyl(s * x, 0, z, 0.46, 3.7, c, 0.42, 10)
          .cyl(s * x, 3.66, z, 0.56, 0.12, t, 0.56, 10)
          .cone(s * x, 3.76, z, 0.5, 1.3, r, 10)
          .ball(s * x, 5.1, z, 0.08, '#ffcf4a');
      }
  }
}
function lighthouse(k) {
  k.cyl(0, -1.6, 0, 1.5, 1.9, '#c9b4c8', 1.2, 9);
  for (let i = 0; i < 5; i++)
    k.cyl(0, 0.3 + i * 0.9, 0, 0.72 - i * 0.07, 0.9, i % 2 ? '#ffffff' : '#ff6b70', 0.65 - i * 0.07, 14);
  k.cyl(0, 4.8, 0, 0.62, 0.12, '#fff', 0.62, 14)
    .cyl(0, 4.92, 0, 0.3, 0.55, '#fff', 0.3, 10, 'g')
    .cyl(0, 5.47, 0, 0.46, 0.1, '#ff6b70', 0.46, 12)
    .dome(0, 5.55, 0, 0.4, '#ff6b70', 0.8);
  k.dec('door', 0, 0.3, 0.72, 0.5, 0.8, 0);
}
function church(k) {
  const y = 'butter',
    w = '#fffaf2',
    b = 'teal';
  k.box(0, -1, 0, 3.4, 3.6, 5, y, 0.06)
    .prism(0, 2.55, -0.1, 4.1, 2, 5.5, b)
    .box(0, -1, 3, 2.1, 5.4, 2.1, y, 0.06)
    .box(0, 4.3, 3, 2.5, 0.2, 2.5, w, 0.05);
  for (const z of [2.67, -2.87])
    k.poly(
      's',
      [
        [-1.86, 2.6, z],
        [1.86, 2.6, z],
        [0, 4.38, z],
      ],
      y,
      [0, 3, 0],
    );
  k.prism(0, 3.62, -0.1, 2.02, 1.02, 5.62, 'white');
  for (const i of [-1, 1]) for (const j of [-1, 1]) k.cone(i * 1, 4.45, 3 + j * 1, 0.24, 1.1, w, 4, PI / 4);
  k.cone(0, 4.5, 3, 1.3, 3.3, b, 4, PI / 4)
    .cone(0, 5.9, 3, 0.62, 1.75, w, 4, PI / 4)
    .box(0, 7.7, 3, 0.12, 0.7, 0.12, '#ffcf4a', 0)
    .box(0, 8.05, 3, 0.44, 0.12, 0.12, '#ffcf4a', 0);
  for (let d = 0; d < 4; d++)
    k.dec('clock', Math.sin((d * PI) / 2) * 1.05, 3.05, 3 + Math.cos((d * PI) / 2) * 1.05, 1.1, 1.1, d);
  win(k, 'fan', 0, 1.6, 4.05, 1, 1.35, 0, true);
  k.dec('door', 0, 0, 4.05, 1.05, 1.45, 0);
  for (const s of [1, 3])
    for (let i = 0; i < 4; i++) win(k, 'fan', s == 1 ? 1.7 : -1.7, 0.5, -1.8 + i * 1.05, 0.7, 1.6, s, true);
  for (let i = 0; i < 5; i++)
    for (const s of [-1, 1]) k.box(s * 1.78, -1, -2.3 + i * 1.05, 0.26, 3.1, 0.2, w, 0, 'd');
}
function lodge(k) {
  const c = 'stone',
    r = 'slate';
  k.box(0, -1.5, 0, 7, 4, 3.2, c, 0.06);
  for (let f = 0; f < 2; f++)
    for (let i = 0; i < 7; i++)
      for (const d of [0, 2])
        win(
          k,
          f ? 'sash' : 'arch',
          (i - 3) * 0.95 * (d ? -1 : 1),
          0.2 + f * 1.2,
          d ? -1.6 : 1.6,
          0.62,
          0.95,
          d,
        );
  k.prism(-1.9, 2.45, 0, 3, 1.6, 3.6, r, 0.5).prism(1.9, 2.45, 0, 3, 1.6, 3.6, r, 0.5);
  for (const x of [-3.5, 0, 3.5]) {
    k.cyl(x, -1.5, 1.5, 0.8, 5.4, c, 0.76, 12)
      .cyl(x, 3.85, 1.5, 0.92, 0.14, '#fff', 0.92, 12)
      .cone(x, 3.95, 1.5, 0.9, 1.5, r, 12)
      .cone(x, 4.7, 1.5, 0.46, 0.78, '#fff', 12);
    k.at(x, 0, 1.5, (k) => {
      win(k, 'sash', 0, 0.3, 0.76, 0.6, 0.8, 0);
      win(k, 'sash', 0, 1.8, 0.74, 0.6, 0.8, 0);
      win(k, 'round', 0, 3, 0.74, 0.5, 0.5, 0);
    });
  }
  k.dec('door', 0, 0.05, 2.33, 0.7, 1, 0);
}

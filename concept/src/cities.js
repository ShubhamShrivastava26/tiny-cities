/* ---------- shared scene pieces ---------- */
for (const [k, v] of Object.entries({
  road: '#b4aea8',
  pave: '#f0e7d8',
  line: '#fbf7ef',
  honey: '#e6c48f',
  butter: '#ecd08d',
  pinkA: '#dd9484',
  pinkB: '#ecbba9',
  snow: '#f4f6f9',
  snow2: '#e6ebf2',
  dune: '#eedcb8',
  turf: '#c3d3a0',
  turf2: '#aec48a',
  brass: '#cf9f4c',
  rock: '#c9b49a',
  rock2: '#b39f88',
  iron: '#8f99a6',
  ice: '#c4e0ee',
  firA: '#5d9079',
  firB: '#4c806b',
}))
  C3[k] = new T.Color(v);
const slab = (W, G, o) => {
  /* o: base outline, land pieces, water pieces, colours */ plate(G, o.base, -TH, 'slabB', TH - 1.52, 0.1);
  plate(
    G,
    o.base.map(([x, z]) => [x * 0.994, z * 0.994]),
    -1.54,
    'slabC',
    0.06,
  );
  for (const p of o.land) {
    plate(G, p, -1.5, 'slabA', 1.5, 0.07);
  }
  for (const p of o.water || []) {
    const s = new T.Shape(p.map((q) => new T.Vector2(q[0], -q[1]))),
      g = new T.ExtrudeGeometry(s, { depth: 0.98, bevelEnabled: false })
        .rotateX(-PI / 2)
        .translate(0, -1.5, 0),
      m = new T.Mesh(g, waterM);
    m.receiveShadow = true;
    m.renderOrder = 1;
    W.add(m);
  }
};
const block = (G, p, c = 'pave', h = 0.09) => plate(G, p, 0, c, h, 0.03);
const lampK = (k) =>
  k
    .cyl(0, 0, 0, 0.035, 1.45, 'slate', 0.026)
    .box(0, 1.43, 0.16, 0.05, 0.04, 0.4, 'slate', 0)
    .box(0, 1.39, 0.3, 0.09, 0.045, 0.2, 'paper', 0, 'b')
    .cyl(0, 0, 0, 0.075, 0.12, 'slate', 0.06);
const lamps = (S, L) => L.forEach(([x, z, a]) => S.obj(x, 0.09, z, a, 1, 0.9, 0, lampK));
const benches = (S, L) =>
  L.forEach(([x, z, a]) =>
    S.obj(x, 0.09, z, a, 0.8, 0.9, 0, (k) => {
      for (let i = 0; i < 3; i++) k.box(0, 0.22, -0.1 + i * 0.1, 0.95, 0.035, 0.075, 'wood', 0);
      for (let i = 0; i < 2; i++) k.box(0, 0.36 + i * 0.1, -0.18, 0.95, 0.07, 0.03, 'wood', 0);
      for (const s of [-1, 1]) k.box(s * 0.36, 0, 0, 0.05, 0.22, 0.3, 'slate', 0);
    }),
  );
const hedge = (S, L) =>
  L.forEach(([x, z, w, d]) =>
    S.obj(x, 0.09, z, 0, 1, 0.7, 0, (k) => k.box(0, 0, 0, w, 0.26, d, '#86a35f', 0.07)),
  );
const stallK = (c, t) => (k) => {
  k.box(0, 0, 0, 1.2, 0.5, 0.62, 'wood', 0.03);
  for (let i = 0; i < 6; i++)
    k.ball(
      -0.45 + (i % 3) * 0.45 + (i > 2 ? 0.1 : 0),
      0.54,
      i > 2 ? 0.12 : -0.12,
      0.11,
      t[i % t.length],
      0.8,
    );
  for (const s of [-1, 1]) k.cyl(s * 0.56, 0.45, -0.26, 0.025, 0.95, 'paper');
  awn(k, 0, 1.42, -0.3, 1.4, c, 0.86);
};
/* straight lanes run off the cut edge; equal spacing and offset phases mean crossing streams never meet */
const PER = 12,
  SPD = 1.5,
  stream = (go, W, ax, pos, dir, cross, tau, list, s = 0.8) =>
    list.forEach((n, i) => {
      const m = go((k) => (typeof n == 'function' ? n : toy[n])(k, i), null, 0, 0, s),
        ph = 18 + dir * cross - tau * PER + i * PER;
      m.rotation.y = ax == 'x' ? (dir * PI) / 2 : dir > 0 ? 0 : PI;
      W.userData.tr.push(m);
      W.userData.anim.push((t) => {
        const u = (((ph + t * SPD) % 36) + 36) % 36,
          q = (u - 18) * dir;
        ax == 'x' ? m.position.set(q, 0.012, pos) : m.position.set(pos, 0.012, q);
      });
    });
const roadX = (G, z, w, x0, x1) => {
    for (const s of [-1, 1])
      bar(G, x0, z + s * (w / 2 - 0.1), x1, z + s * (w / 2 - 0.1), 0.035, 0.01, 'line');
    bar(G, x0, z, x1, z, 0.045, 0.01, 'line', [0.62, 0.62]);
  },
  roadZ = (G, x, w, z0, z1) => {
    for (const s of [-1, 1])
      bar(G, x + s * (w / 2 - 0.1), z0, x + s * (w / 2 - 0.1), z1, 0.035, 0.01, 'line');
    bar(G, x, z0, x, z1, 0.045, 0.01, 'line', [0.62, 0.62]);
  };
const cities = {};

cities.kolkata = {
  name: 'Kolkata',
  line: 'Trams, yellow taxis and slow evenings by the Hooghly',
  col: {
    bg: '#f2e4cd',
    ti: '#c7a67a',
    a: '#ecd9bb',
    b: '#e2caa5',
    c: '#c9ab82',
    sh: '#9a7145',
    ao: '#8a6248',
    w: '#6fa9b3',
    sky: '#fff6e6',
  },
  facts: [
    [
      'The Hooghly runs beside the city',
      'The river is cut straight through the slab, so you see its depth at the edge',
    ],
    [
      'Howrah Bridge, with no piers in the river',
      'The steel truss carries the avenue across, with boats passing under it',
    ],
    ['Victoria Memorial in white marble', 'The centrepiece, set in clipped lawns and pools'],
    ['Trams that have run since the 1800s', 'A tram slides in from the edge, stops, and slides away'],
    ['Old houses with green shutters', 'Tidy rows with balconies, cornices and rooftop gardens'],
    ['Yellow Ambassador taxis', 'They lead the traffic on every street'],
  ],
  build({ S, G, W, put, go, trees }) {
    const H = HS,
      r0 = -6,
      r1 = 0.2;
    slab(W, G, {
      base: poly2(
        [
          [-H, -H],
          [H, -H],
          [H, H],
          [-H, H],
        ],
        1.1,
      ),
      land: [
        poly2(
          [
            [-H, -H],
            [r0, -H, 0.02],
            [r0, H, 0.02],
            [-H, H],
          ],
          1.1,
        ),
        poly2(
          [
            [r1, -H, 0.02],
            [H, -H],
            [H, H],
            [r1, H, 0.02],
          ],
          1.1,
        ),
      ],
      water: [box2(r0 - 0.02, -H, r1 + 0.02, H, 0.01)],
    });
    const za = -1.6,
      xs = 2,
      rw = 2.3,
      e = 0.12;
    plate(G, box2(-H + e, -H + e, r0 - e, H - e, 1), 0.004, 'road');
    plate(G, box2(r1 + e, -H + e, H - e, H - e, 1), 0.004, 'road');
    /* raised blocks */
    block(G, box2(-H + 0.35, -H + 0.35, r0 - 0.2, za - rw / 2, 0.7));
    block(G, box2(-H + 0.35, za + rw / 2, r0 - 0.2, H - 0.35, 0.7));
    block(G, box2(r1 + 0.2, -H + 0.35, xs - rw / 2, za - rw / 2, 0.12));
    block(G, box2(r1 + 0.2, za + rw / 2, xs - rw / 2, H - 0.35, 0.12));
    block(G, box2(xs + rw / 2, -H + 0.35, H - 0.35, za - rw / 2, 0.6));
    block(G, box2(xs + rw / 2, za + rw / 2, H - 0.35, H - 0.35, 0.6));
    roadX(G, za, rw, -H + e, r0 - e);
    roadX(G, za, rw, xs + rw / 2 + 0.6, H - e);
    roadZ(G, xs, rw, -H + e, za - rw / 2 - 0.6);
    roadZ(G, xs, rw, za + rw / 2 + 0.6, H - e);
    zebra(G, xs + rw / 2 + 0.55, za, 0, rw - 0.3);
    zebra(G, xs, za + rw / 2 + 0.55, 1, rw - 0.3);
    zebra(G, xs, za - rw / 2 - 0.55, 1, rw - 0.3);
    /* embankment rails */
    S.obj(0, 0, 0, 0, 1, 0.4, 0, (k) => {
      for (const x of [r0 - 0.32, r1 + 0.32])
        for (const [a, b] of [
          [-H + 0.6, za - rw / 2 - 0.5],
          [za + rw / 2 + 0.5, H - 0.6],
        ]) {
          k.box(x, 0.44, (a + b) / 2, 0.05, 0.05, b - a, 'paper', 0).box(
            x,
            0.28,
            (a + b) / 2,
            0.03,
            0.03,
            b - a,
            'paper',
            0,
          );
          const n = Math.round((b - a) / 0.8);
          for (let i = 0; i <= n; i++) k.box(x, 0.09, a + ((b - a) * i) / n, 0.07, 0.4, 0.07, 'paper', 0);
        }
    });
    put(
      'Howrah Bridge',
      (k) => {
        howrah5(k, r1 - r0 + 2.6);
      },
      (r0 + r1) / 2,
      0,
      za,
      0,
      1,
      3.3,
      5.4,
    );
    put('Howrah station', station, -10, 0.09, -7.6, 0, 0.96, 2.4, 6);
    put('Dakshineswar temple', dakshineswar, -9.5, 0.09, 6.6, 0, 0.92, 2.7, 8.4);
    put('Victoria Memorial', victoria, 8, 0.09, 4.5, 0, 0.84, 3.8, 8);
    /* gardens in front of the memorial */
    plate(G, box2(3.6, 7.3, 7.1, 12.2, 0.4), 0.092, 'turf');
    plate(G, box2(8.9, 7.3, 12.2, 12.2, 0.4), 0.092, 'turf');
    hedge(S, [
      [5.35, 12.35, 3.6, 0.26],
      [10.55, 12.35, 3.4, 0.26],
      [3.42, 9.8, 0.26, 4.6],
      [12.42, 9.8, 0.26, 4.6],
    ]);
    trees(
      'tall',
      [
        [7.25, 8.2],
        [7.25, 9.8],
        [7.25, 11.4],
        [8.75, 8.2],
        [8.75, 9.8],
        [8.75, 11.4],
      ],
      0.62,
    );
    trees(
      'round',
      [
        [4.2, 11.2],
        [5.9, 11.3],
        [10.2, 11.3],
        [11.7, 11.2],
        [4.2, 8.3],
        [11.7, 8.3],
      ],
      0.95,
    );
    /* town quarter */
    const w = ['paper', 'sand', 'wall', 'blush', 'paper', 'sand', 'wall'],
      r = ['coral', 'stone', 'brick', 'stone', 'coral', 'teal', 'stone'];
    let q = 0;
    const P = (x, z, ry, n, shop, ww = 1.95, d = 1.85) => {
      const i = q++;
      put(
        '',
        (k) => B.bengal(k, ww, d, n, w[i % 7], r[(i * 3) % 7], shop && HUES[(i * 2) % 4], i),
        x,
        0.09,
        z,
        ry,
        1,
        1.05,
        4,
      );
    };
    [
      [4.55, 3],
      [6.75, 2],
      [8.95, 3],
      [11.15, 2],
    ].forEach(([x, n], i) => P(x, -4.2, 0, n, i % 2 == 0));
    [
      [4.55, 2],
      [6.75, 3],
    ].forEach(([x, n]) => P(x, -6.9, PI, n, 0));
    P(4.45, -9.6, -PI / 2, 3, 1);
    P(4.45, -11.7, -PI / 2, 2, 0);
    put('Glass tower', (k) => glassTower(k, 2.7, 2.7, 11.4), 10.6, 0.09, -10.2, 0, 1, 1.5, 12);
    put('Glass tower', (k) => glassTower(k, 2.3, 2.3, 8), 7.5, 0.09, -10.7, 0, 1, 1.3, 9);
    trees(
      'round',
      [
        [9.2, -7.2],
        [10.8, -7.1],
        [12, -6.6],
        [8.3, -6.8],
      ],
      0.95,
    );
    trees(
      'round',
      [
        [-7.1, -3.7],
        [-7.1, -11.6],
        [-11.9, -12],
        [-7, 3.2],
        [-7, 10.4],
        [-12, 11.6],
        [-10.4, 12],
        [-8.7, 11.8],
        [-12.1, 1.6],
      ],
      1.02,
    );
    trees(
      'palm',
      [
        [-7.1, 1.2],
        [-7.1, 12],
        [0.62, -4.4],
        [0.62, 2.6],
        [0.62, 7.4],
        [0.62, 12],
      ],
      0.95,
    );
    trees(
      'bush',
      [
        [-12.2, 3],
        [-7.2, 4.6],
        [-12.1, 10],
        [12.2, -8],
        [5.9, -8.4],
      ],
      1,
    );
    lamps(S, [
      [3.5, 1.2, -PI / 2],
      [3.5, 5.4, -PI / 2],
      [3.5, 9, -PI / 2],
      [6.3, -2.95, 0],
      [10, -2.95, 0],
      [0.75, -8, PI / 2],
      [-8.8, -2.95, 0],
      [-11.4, -0.25, PI],
      [-8, -0.25, PI],
    ]);
    benches(S, [
      [0.72, 4.8, PI / 2],
      [0.72, 9.8, PI / 2],
      [-6.7, 7.6, PI / 2],
    ]);
    S.obj(r0 - 0.1, 0.02, 6.6, PI, 1, 0.5, 0, (k) => stairs(k, 5, 3.2, 0.2));
    put('', stallK('coral', ['ochre', 'coral']), -11.4, 0.09, 0.9, 0, 0.95, 0.7, 1.6);
    put('', stallK('teal', ['ochre', 'brick', 'sage']), -9.6, 0.09, 0.9, 0, 0.95, 0.7, 1.6);
    /* tram on its own green track */
    plate(G, box2(xs + rw / 2 + 0.3, -0.28, H - 0.35, 0.92, 0.2), 0.092, 'turf2');
    for (const s of [-0.27, 0.27])
      bar(G, xs + rw / 2 + 0.4, 0.32 + s, H - 0.35, 0.32 + s, 0.05, 0.1, 'slate');
    const tr = go(toy.tram, null, 0, 0, 0.8);
    tr.rotation.y = PI / 2;
    W.userData.anim.push((t) => tr.position.set(mix(6.4, 17, shuttle(t + 4, 26, 0.12)), 0.11, 0.32));
    stream(go, W, 'x', za - 0.55, 1, xs, 0, ['amby', 'bus', 'amby']);
    stream(go, W, 'x', za + 0.55, -1, xs, 0.16, ['amby', 'car', 'amby']);
    stream(go, W, 'z', xs - 0.55, -1, za, 0.5, ['amby', 'mini', 'amby']);
    stream(go, W, 'z', xs + 0.55, 1, za, 0.66, ['amby', 'amby', 'car']);
    [
      [-4.7, 1, 0.42, 'brick', 0],
      [-3, -1, 0.5, '', 9],
      [-1.3, 1, 0.42, 'teal', 20],
      [-4.4, 1, 0.42, 'wood', 19],
    ].forEach(([x, d, v, c, o], i) => {
      const m = go(c ? (k) => toy.nouka(k, c) : toy.ferry, null, 0, 0, c ? 0.82 : 0.72);
      m.rotation.y = d > 0 ? 0 : PI;
      W.userData.anim.push((t) => {
        const u = ((((o + t * v) % 34) + 34) % 34) - 17;
        m.position.set(x, (c ? -0.72 : -0.74) + 0.018 * Math.sin(t * 0.9 + i * 2), u * d);
        m.rotation.z = 0.022 * Math.sin(t * 0.7 + i);
      });
    });
  },
};
function howrah5(k, L) {
  const c = 'iron',
    Y = 0.02,
    h = L / 2,
    tw = h - 1.15,
    z0 = 1.34,
    top = (x) => {
      const a = Math.abs(x);
      return a < tw ? 4.7 - 2.05 * Math.sin((((tw - a) / tw) * PI) / 2) : 4.7 - ((a - tw) / (h - tw)) * 4.2;
    };
  k.box(0, Y - 0.24, 0, L, 0.24, 2.95, 'steel', 0.03).box(0, Y, 0, L, 0.012, 2.3, 'road', 0);
  for (let i = 0; i < Math.floor(L / 1.24); i++)
    k.box(-h + 0.7 + i * 1.24, Y + 0.012, 0, 0.62, 0.006, 0.045, 'line', 0);
  for (const s of [-1, 1]) {
    const z = s * z0,
      n = 18,
      X = (i) => -h + (L * i) / n;
    for (let i = 0; i < n; i++) {
      const a = X(i),
        b = X(i + 1),
        m = Math.max(top(a), 0.3),
        q = Math.max(top(b), 0.3);
      k.beam([a, m, z], [b, q, z], 0.15, c);
      k.beam([a, 0.22, z], [b, 0.22, z], 0.12, c);
      if (i) k.beam([a, 0.2, z], [a, m, z], 0.07, c);
      const up = i % 2 == 0;
      k.beam([a, up ? 0.2 : m, z], [b, up ? q : 0.2, z], 0.055, c);
    }
    for (const t of [-1, 1]) {
      for (const o of [-0.13, 0.13]) k.box(t * tw + o, -1.3, z, 0.09, 6.1, 0.26, c, 0);
      for (let i = 0; i < 9; i++) k.box(t * tw, -0.1 + i * 0.55, z, 0.3, 0.05, 0.2, c, 0);
      k.box(t * tw, 4.8, z, 0.5, 0.14, 0.42, c, 0.02);
    }
    k.box(0, 0.42, s * (z0 - 0.12), L, 0.035, 0.035, 'paper', 0);
  }
  for (let i = 1; i < 14; i++) {
    const x = -h + (L * i) / 14;
    if (top(x) > 1.9) {
      k.beam([x, top(x), -z0], [x, top(x), z0], 0.07, c);
    }
  }
  for (const t of [-1, 1]) {
    k.beam([t * tw, 3.1, -z0], [t * tw, 4.6, z0], 0.06, c)
      .beam([t * tw, 3.1, z0], [t * tw, 4.6, -z0], 0.06, c)
      .beam([t * tw, 3, -z0], [t * tw, 3, z0], 0.1, c)
      .beam([t * tw, 4.7, -z0], [t * tw, 4.7, z0], 0.12, c);
  }
}

const tier = (G, p, y, h, top) => {
  plate(G, p, y, 'slabA', h, 0.07);
  const cx = p.reduce((a, q) => a + q[0], 0) / p.length,
    cz = p.reduce((a, q) => a + q[1], 0) / p.length;
  plate(
    G,
    p.map(([x, z]) => {
      const l = Math.hypot(x - cx, z - cz);
      return [x - ((x - cx) / l) * 0.12, z - ((z - cz) / l) * 0.12];
    }),
    y + h + 0.004,
    top,
  );
};
const streamT = (go, W, tr, per, v, list, ph = 0, s = 0.8) =>
  list.forEach((n, i) => {
    const m = go((k) => (typeof n == 'function' ? n : toy[n])(k, i), null, 0, 0, s);
    m.rotation.order = 'YXZ';
    W.userData.tr.push(m);
    W.userData.anim.push((t) => {
      const L = per * list.length,
        u = (((ph + i * per + t * v) % L) + L) % L,
        p = tr.at(Math.min(u, tr.len));
      m.visible = u < tr.len;
      m.position.set(p[0], p[4] + 0.012, p[1]);
      m.rotation.y = Math.atan2(p[2], p[3]);
    });
  });

cities.jaipur = {
  name: 'Jaipur',
  line: 'Pink streets, a hill fort and a sky of kites',
  col: {
    bg: '#f3d9cd',
    ti: '#cf9482',
    a: '#ecc4b2',
    b: '#e0b09c',
    c: '#c48f7a',
    sh: '#96513f',
    ao: '#8f4f40',
    w: '#7fb0ae',
    sky: '#fff1ea',
  },
  facts: [
    ['The old city is painted pink', 'Even the slab and the backdrop take their colour from the walls'],
    [
      'It was planned as a neat grid in the 1700s',
      'The slab is a clean eight-sided plan with two crossing streets',
    ],
    ['A famous façade of tiny windows', 'The centrepiece, five tiers of arched bays above a formal garden'],
    [
      'A hill fort and a palace in a lake',
      'One corner rises as cut rock and the opposite one drops into water',
    ],
    ['Kite festival every January', 'Kites drift over the rooftops, with balloons beside the slab'],
    ['Elephants and camels', 'They circle the garden at their own pace'],
  ],
  get shape() {
    const H = HS,
      c = 4.4;
    return poly2(
      [
        [-H + c, -H],
        [H - c, -H],
        [H, -H + c],
        [H, H - c],
        [H - c, H],
        [-H + c, H],
        [-H, H - c],
        [-H, -H + c],
      ],
      0.9,
    );
  },
  build({ S, G, W, put, go, trees }) {
    const H = HS,
      c = 4.4,
      za = -3,
      xs = 2.2,
      rw = 2.3,
      e = 0.12,
      wx = 4.7,
      wz = -5,
      R2 = 0.05;
    const water = corners(
      [
        [wx, -H],
        [H - c, -H, 0.9],
        [H, -H + c, 0.9],
        [H, wz],
      ],
      R2,
    );
    slab(W, G, {
      base: this.shape,
      land: [
        corners(
          [
            [-H + c, -H, 0.9],
            [wx, -H],
            [wx, wz],
            [H, wz],
            [H, H - c, 0.9],
            [H - c, H, 0.9],
            [-H + c, H, 0.9],
            [-H, H - c, 0.9],
            [-H, -H + c, 0.9],
          ],
          R2,
        ),
      ],
      water: [water],
    });
    const ins = (p) => p.map(([x, z]) => [x * 0.991, z * 0.991]);
    plate(
      G,
      ins(
        corners(
          [
            [-H + c, -H, 0.9],
            [wx - 0.1, -H],
            [wx - 0.1, wz + 0.1],
            [H, wz + 0.1],
            [H, H - c, 0.9],
            [H - c, H, 0.9],
            [-H + c, H, 0.9],
            [-H, H - c, 0.9],
            [-H, -H + c, 0.9],
          ],
          R2,
        ),
      ),
      0.004,
      'road',
    );
    const L = H - 0.35,
      cc = c + 0.1,
      x0 = xs - rw / 2,
      x1 = xs + rw / 2,
      z0 = za - rw / 2,
      z1 = za + rw / 2;
    block(
      G,
      corners(
        [
          [-L, z1],
          [x0, z1],
          [x0, L],
          [-L + cc, L],
          [-L, L - cc],
        ],
        0.6,
      ),
    );
    block(
      G,
      corners(
        [
          [x1, z1],
          [L, z1],
          [L, L - cc],
          [L - cc, L],
          [x1, L],
        ],
        0.6,
      ),
    );
    block(G, box2(-2.2, -L, x0, z0, 0.15));
    block(G, box2(x1, -L, wx - 0.15, z0, 0.12));
    block(G, box2(wx - 0.2, wz + 0.2, L, z0, 0.12));
    roadX(G, za, rw, -H + e, x0 - 0.5);
    roadX(G, za, rw, x1 + 0.5, H - e);
    roadZ(G, xs, rw, -H + e, z0 - 0.5);
    roadZ(G, xs, rw, z1 + 0.5, H - e);
    zebra(G, x0 - 0.55, za, 0, rw - 0.3);
    zebra(G, x1 + 0.55, za, 0, rw - 0.3);
    zebra(G, xs, z1 + 0.55, 1, rw - 0.3);
    /* the hill: two terraces of cut rock */
    tier(
      G,
      corners(
        [
          [-H + c, -H, 0.9],
          [-2.4, -H],
          [-2.4, -4.5, 0.7],
          [-H, -4.5],
          [-H, -H + c, 0.9],
        ],
        0.05,
      ),
      0,
      1.35,
      'turf',
    );
    tier(
      G,
      corners(
        [
          [-H + c + 0.02, -H, 0.9],
          [-3.4, -H],
          [-3.4, -5.6, 0.7],
          [-H, -5.6],
          [-H, -H + c + 0.02, 0.9],
        ],
        0.05,
      ),
      1.35,
      1.35,
      'turf2',
    );
    put('Hill fort', (k) => fort(k), -7.9, 2.7, -9, 0, 0.86, 3.9, 6);
    put('Palace of winds', windPalace, -5.7, 0.09, 1.1, 0, 0.92, 3.8, 9);
    put(
      'Lake palace',
      (k) => {
        k.box(0, -1.5, 0, 5.6, 0.95, 4.2, 'honey', 0.04);
        lakePalace(k);
      },
      8.5,
      -0.28,
      -9,
      0,
      0.86,
      2.4,
      5,
    );
    put('Royal sundial', sundial, 8.6, 0.09, 8.2, (-PI / 4) * 0, 0.82, 1.9, 3.6);
    /* formal garden */
    for (const a of [-1, 1])
      for (const b of [-1, 1]) {
        plate(
          G,
          box2(
            -5.7 + a * 2.75 - 2.1,
            7.4 + b * 1.75 - 1.25,
            -5.7 + a * 2.75 + 2.1,
            7.4 + b * 1.75 + 1.25,
            0.3,
          ),
          0.092,
          'turf',
        );
      }
    S.obj(-5.7, 0.09, 7.4, 0, 1, 0.7, 0, (k) =>
      k
        .cyl(0, 0, 0, 1.05, 0.2, 'paper', 1.05, 48)
        .cyl(0, 0.17, 0, 0.92, 0.045, 'water', 0.92, 48)
        .cyl(0, 0.2, 0, 0.1, 0.5, 'paper', 0.08, 16)
        .cyl(0, 0.66, 0, 0.42, 0.06, 'paper', 0.48, 32)
        .cyl(0, 0.72, 0, 0.07, 0.26, 'paper', 0.05, 14)
        .cyl(0, 0.95, 0, 0.2, 0.05, 'paper', 0.24, 24),
    );
    for (const a of [-1, 1])
      hedge(S, [
        [-5.7 + a * 2.75, 10.45, 4.2, 0.22],
        [-5.7 + a * 4.95, 7.4, 0.22, 6],
      ]);
    trees(
      'tall',
      [-1, 1].flatMap((a) => [
        [-5.7 + a * 0.95, 5.4],
        [-5.7 + a * 0.95, 9.4],
        [-5.7 + a * 4.5, 4.7],
        [-5.7 + a * 4.5, 10],
      ]),
      0.62,
    );
    trees(
      'round',
      [-1, 1].flatMap((a) => [
        [-5.7 + a * 2.4, 5.8],
        [-5.7 + a * 3.4, 9.1],
      ]),
      0.85,
    );
    const w = ['pinkB', 'blush', 'pinkA', 'pinkB', 'blush'],
      r = ['paper', 'stone', 'paper', 'coral', 'stone'];
    let q = 0;
    const P = (x, z, ry, n, shop, ww = 1.95, d = 1.85) => {
      const i = q++;
      put(
        '',
        (k) => B.pink(k, ww, d, n, w[i % 5], r[(i * 2) % 5], shop && HUES[(i * 2) % 4], i),
        x,
        0.09,
        z,
        ry,
        1,
        1.05,
        4,
      );
    };
    [
      [-0.8, 3],
      [1.45, 2],
      [3.7, 3],
      [5.95, 2],
      [8.2, 2],
    ].forEach(([z, n], i) => P(4.6, z, -PI / 2, n, i % 2 == 0));
    [
      [7.2, 3],
      [9.45, 2],
      [11.6, 3],
    ].forEach(([x, n], i) => P(x, -0.75, PI, n, i == 1));
    [
      [7.1, 2],
      [9.3, 3],
      [11.5, 2],
    ].forEach(([x, n], i) => P(x, 2.1, 0, n, i != 1));
    [
      [-5.6, 2],
      [-7.8, 3],
      [-10, 2],
      [-12, 2],
    ].forEach(([z, n], i) => P(-0.5, z, PI / 2, n, i % 2, 1.95, 1.7));
    P(4.55, 10.6, -PI / 2, 2, 1);
    trees(
      'palm',
      [
        [3.95, -5.2],
        [3.95, -8.2],
        [3.95, -11.4],
        [6.2, -4.6],
        [9.8, -4.6],
        [12.1, -4.6],
      ],
      0.95,
    );
    trees(
      'round',
      [
        [-12.1, -0.9],
        [-12.1, 2.2],
        [-12.1, 5],
        [-11.9, 8],
        [0.2, -1.1],
        [0.3, 4.8],
        [0.3, 8],
        [0.2, 11.8],
        [-9, 12],
        [-2.6, 12],
        [11.9, 5.4],
        [11.6, 7.6],
      ],
      1,
    );
    trees(
      'blossom',
      [
        [6.6, 4.9],
        [8.4, 5],
        [10.2, 4.9],
        [6.3, 11.6],
        [6.5, 8.2],
      ],
      0.95,
    );
    trees(
      'bush',
      [
        [-11.8, -5.1, 1.36],
        [-9.2, -5.05, 1.36],
        [-6, -5.05, 1.36],
        [-3, -5.1, 1.36],
        [-2.9, -8.6, 1.36],
        [-12.2, -6.4, 2.71],
        [-3.9, -6.2, 2.71],
        [-3.9, -12, 2.71],
      ],
      1.1,
    );
    trees(
      'round',
      [
        [-4.1, -10.4, 2.71],
        [-12.1, -7.4, 2.71],
        [-11.7, -8.9, 2.71],
      ],
      0.8,
    );
    lamps(S, [
      [0.85, 1.5, PI / 2],
      [0.85, 6.6, PI / 2],
      [0.85, 10.2, PI / 2],
      [-10.6, -1.6, PI],
      [-5.7, -1.6, PI],
      [7.6, -4.4, 0],
      [10.9, -4.4, 0],
    ]);
    benches(S, [
      [-3.1, 11, PI],
      [-8.3, 11, PI],
      [7.6, 6, 0],
      [9.6, 6, 0],
    ]);
    stream(go, W, 'x', za - 0.55, 1, xs, 0, ['auto', 'car', 'auto']);
    stream(go, W, 'x', za + 0.55, -1, xs, 0.16, ['auto', 'mini', 'auto']);
    stream(go, W, 'z', xs - 0.55, -1, za, 0.5, ['auto', 'auto', 'car']);
    stream(go, W, 'z', xs + 0.55, 1, za, 0.66, ['car', 'auto', 'auto']);
    const walk = lane(
      [
        [-11.3, 3.75],
        [-0.4, 3.75],
        [-0.4, 11.2],
        [-11.3, 11.2],
      ].reverse(),
      1.5,
    );
    ['elephant', 'elephant', 'camel', 'camel'].forEach((n, i) => {
      const g = go(toy[n], walk, 30 - i * 2.4, 0.3, n == 'elephant' ? 0.78 : 0.74, 0.09);
      W.userData.anim.push((t) => {
        g.position.y += 0.028 * (1 - Math.cos(t * 2.6 + i * 1.4));
        g.rotation.z = 0.02 * Math.sin(t * 1.3 + i * 1.4);
      });
    });
    [
      [4.6, -0.8, 8.6],
      [9.45, -0.75, 10],
      [-0.5, -7.8, 9.6],
    ].forEach(([x, z, y], i) => {
      const g = go((k) => toy.kite(k, HUES[i]), null, 0, 0, 1.05),
        q = new T.BufferGeometry();
      q.setAttribute('position', new T.Float32BufferAttribute(new Float32Array(90), 3));
      const l = new T.Line(q, stringM);
      l.frustumCulled = false;
      W.add(l);
      W.userData.str = (W.userData.str || []).concat(l);
      W.userData.anim.push((t) => {
        const X = x + 1.5 + Math.sin(t * 0.42 + i * 2) * 1.1,
          Y = y + Math.sin(t * 0.61 + i) * 0.5,
          Z = z - 1 + Math.cos(t * 0.34 + i) * 0.8;
        g.position.set(X, Y, Z);
        g.rotation.set(-0.35, 0.6 + Math.sin(t * 0.33 + i) * 0.25, Math.sin(t * 0.5 + i) * 0.2);
        const a = q.attributes.position.array;
        for (let j = 0; j < 30; j++) {
          const u = j / 29;
          a[j * 3] = mix(X, x, u);
          a[j * 3 + 1] = mix(Y, 3, u) - Math.sin(u * PI) * 0.9;
          a[j * 3 + 2] = mix(Z, z, u);
        }
        q.attributes.position.needsUpdate = true;
      });
    });
    [
      [-14.8, 8.5, 8.6, ['coral', 'paper']],
      [14.6, 9.5, -2, ['ochre', 'paper']],
    ].forEach(([x, y, z, c], i) => {
      const g = go((k) => toy.balloon(k, c), null, 0, 0, 0.95);
      W.userData.free = (W.userData.free || []).concat(g);
      W.userData.anim.push((t) => {
        g.position.set(x + Math.sin(t * 0.13 + i * 2) * 0.6, y + Math.sin(t * 0.27 + i * 2) * 0.45, z);
        g.rotation.y = t * 0.05;
      });
    });
    const b = go((k) => toy.nouka(k, 'brick'), null, 0, 0, 0.7);
    W.userData.anim.push((t) => {
      const u = shuttle(t, 40);
      b.position.set(mix(5.9, 11.2, u), -0.72 + 0.016 * Math.sin(t), -5.95);
      b.rotation.y = PI / 2;
    });
  },
};
const stringM = new T.LineBasicMaterial({ color: '#7d6a62', transparent: true, opacity: 0.55 });

cities.mumbai = {
  name: 'Mumbai',
  line: 'Sea breeze, a curved bay and busy trains',
  col: {
    bg: '#cfe0e6',
    ti: '#83a9b8',
    a: '#c0d3da',
    b: '#adc4cd',
    c: '#8aa7b3',
    sh: '#3f6374',
    ao: '#4f6a78',
    w: '#62b3cc',
    sky: '#f3faff',
  },
  facts: [
    ['The city wraps around a wide bay', 'A quarter of the slab is clear sea, cut like glass at the edge'],
    ['A seafront drive that follows the bay', 'Traffic sweeps along the same perfect curve'],
    ['A stone arch on the harbour', 'The centrepiece, on its own pier facing the open corner'],
    ['A grand Victorian railway terminus', 'Domes and turrets on the square behind it'],
    [
      'Suburban trains carry millions',
      'Two locals pass each other on a raised line, straight through the slab',
    ],
    ['Art Deco seafront and glass towers', 'Low, rounded houses near the water, a skyline behind'],
  ],
  build({ S, G, W, put, go, trees }) {
    const H = HS,
      e = 0.12,
      A = (r, a0 = PI, a1 = PI * 1.5, n = 48) =>
        Array.from({ length: n + 1 }, (_, i) => {
          const a = a0 + ((a1 - a0) * i) / n;
          return [H + Math.cos(a) * r, H + Math.sin(a) * r];
        }),
      clipA = (r) => {
        const d = Math.acos(Math.min(1, 0 / r));
        return A(r);
      },
      RS = 12.6;
    const sea = [
      ...A(RS),
      [H, H - 1.1],
      ...corners(
        [
          [H, 0],
          [H, H, 1.1],
          [0, H],
        ],
        0.01,
      ).filter((p) => p[0] > H - 1.3 && p[1] > H - 1.3),
    ];
    const landP = [
      [H - RS, H],
      ...corners(
        [
          [0, H],
          [-H, H, 1.1],
          [-H, -H, 1.1],
          [H, -H, 1.1],
          [H, 0],
        ],
        0.01,
      ).filter((p) => !(p[0] > -0.5 && p[1] > 12.9) && !(p[0] > 12.9 && p[1] > -0.5)),
      [H, H - RS],
      ...A(RS).slice(1, -1).reverse(),
    ];
    slab(W, G, {
      base: poly2(
        [
          [-H, -H],
          [H, -H],
          [H, H],
          [-H, H],
        ],
        1.1,
      ),
      land: [landP],
      water: [sea],
    });
    const RR = 14.55,
      rw = 2.3;
    /* paving, then the curved drive */
    const region = (r, x0, z0) => [
      [Math.min(H, H) - r, H - e],
      [x0, H - e],
      [x0, z0],
      [H - e, z0],
      [H - e, H - r],
      ...A(r).slice(1, -1).reverse(),
    ];
    plate(G, region(RS + e, -H + e, -H + e), 0.004, 'road');
    const arcEnd = (r) => {
        const a = Math.asin(0.35 / r);
        return A(r, PI - a * 0, PI * 1.5);
      },
      outer = [
        [H - RR - rw / 2, H - 0.35],
        [-H + 0.35, H - 0.35, 0.7],
        [-H + 0.35, -H + 0.35, 0.7],
        [H - 0.35, -H + 0.35, 0.7],
        [H - 0.35, H - RR - rw / 2],
        ...A(RR + rw / 2)
          .slice(1, -1)
          .reverse(),
      ];
    block(G, outer.length ? [...corners(outer.slice(0, 5), 0.02), ...outer.slice(5)] : 0);
    const prom = [...A(RR - rw / 2), ...A(RS + 0.12).reverse()];
    block(G, prom, 'pave');
    const at = track(
      A(RR, PI, PI * 1.5, 60).map((p) => p),
      false,
    );
    const nb = (r, w, y, c, d) => {
      const t = track(A(r, PI, PI * 1.5, 60), false),
        n = 160;
      for (let i = 0; i < n; i++) {
        const s = (i / n) * t.len;
        if (d && s % (d * 2) > d) continue;
        const p = t.at(s),
          q = t.at(((i + 1) / n) * t.len),
          v = (o, k) => [o[0] - o[3] * k, y, o[1] + o[2] * k],
          P = [v(p, -w / 2), v(p, w / 2), v(q, w / 2), v(q, -w / 2)];
        for (const j of [0, 1, 2, 0, 2, 3]) G.vert('s', ...P[j], 0, 1, 0, c);
      }
    };
    nb(RR, 0.045, 0.012, 'line', 0.6);
    nb(RR - rw / 2 + 0.1, 0.035, 0.012, 'line');
    nb(RR + rw / 2 - 0.1, 0.035, 0.012, 'line');
    /* railing and lamps along the bay */
    S.obj(0, 0.09, 0, 0, 1, 0.5, 0, (k) => {
      const p = A(RS + 0.28, PI + 0.02, PI * 1.5 - 0.02, 44);
      for (let i = 0; i < p.length; i++) {
        k.box(p[i][0], 0, p[i][1], 0.07, 0.4, 0.07, 'paper', 0);
        if (i) {
          k.beam([p[i - 1][0], 0.37, p[i - 1][1]], [p[i][0], 0.37, p[i][1]], 0.05, 'paper').beam(
            [p[i - 1][0], 0.2, p[i - 1][1]],
            [p[i][0], 0.2, p[i][1]],
            0.028,
            'paper',
          );
        }
      }
    });
    const onA = (r, a) => [H + Math.cos(a) * r, H + Math.sin(a) * r];
    for (let i = 0; i < 9; i++) {
      const a = PI + (((i + 0.5) / 9) * PI) / 2,
        [x, z] = onA(RR - rw / 2 - 0.2, a);
      if (i != 4) lamps(S, [[x, z, PI / 2 - a + PI]]);
    }
    trees(
      'palm',
      Array.from({ length: 14 }, (_, i) => onA(RR + rw / 2 + 0.42, PI + (((i + 0.5) / 14) * PI) / 2)),
      0.95,
    );
    const g45 = onA(RS - 2.35, PI * 1.25);
    put(
      'Harbour gateway',
      (k) => {
        k.box(0, -1.5, 0.2, 8.4, 1.35, 5, 'stone', 0.05);
        k.box(0, -1.5, -2.8, 4.6, 1.55, 2.4, 'stone', 0.04);
        k.at(0, -0.15, 0.2, gateway);
      },
      g45[0],
      0.02,
      g45[1],
      PI / 4,
      0.8,
      3.4,
      6.4,
    );
    put('Grand terminus', terminus, -7, 0.09, -3.6, 0, 0.92, 4.3, 7);
    put(
      'Lighthouse',
      (k) => {
        k.cyl(0, -1.5, 0, 2.3, 1.5, 'stone', 1.7, 11);
        k.at(0, 0.1, 0, lighthouse);
      },
      10.7,
      -0.12,
      10.2,
      -PI / 4,
      0.62,
      1.2,
      4,
    );
    const w = ['paper', 'sand', 'blush', 'paper', 'wall'],
      r = ['coral', 'stone', 'teal', 'paper', 'coral'];
    let q = 0;
    const P = (x, z, ry, n, shop, ww = 1.95, d = 1.85) => {
      const i = q++;
      put(
        '',
        (k) => B.deco(k, ww, d, n, w[i % 5], r[(i * 2) % 5], shop && HUES[(i * 3) % 4], i),
        x,
        0.09,
        z,
        ry,
        1,
        1.05,
        4,
      );
    };
    [
      [-4.6, 11.4, 3],
      [-4.5, 9.1, 2],
      [-4, 6.8, 3],
      [-3.1, 4.5, 2],
    ].forEach(([x, z, n], i) => {
      P(x, z, PI / 2, n, i % 2 == 0);
      P(z, x, 0, [2, 3, 2, 3][i], i % 2);
    });
    [
      [-7.4, 11.4, 2],
      [-7.4, 9.1, 3],
      [-7.4, 6.8, 2],
    ].forEach(([x, z, n]) => P(x, z, -PI / 2, n, 1));
    const Tw = (x, z, w, h, i) =>
      put(
        'Glass tower',
        (k) => glassTower(k, w, w, h, { c: ['paper', 'white', 'paper'][i % 3] }),
        x,
        0.09,
        z,
        0,
        1,
        w / 2 + 0.2,
        h + 1,
      );
    Tw(11, -7.3, 2.4, 9.4, 0);
    Tw(7.9, -7.4, 2.2, 7, 1);
    Tw(4.9, -7.2, 2.4, 11.6, 2);
    Tw(1.9, -7.3, 2, 6.2, 0);
    /* raised railway, cut at both edges */
    S.obj(0, 0, -10.6, 0, 1, 0.3, 0, (k) => {
      k.box(0, 1.45, 0, 2 * H - 0.06, 0.26, 2.5, 'paper', 0.03);
      for (let i = -3; i <= 3; i++)
        k.box(i * 3.9, 0.05, 0, 0.55, 1.45, 1.5, 'stone', 0.05).box(
          i * 3.9,
          1.25,
          0,
          0.8,
          0.24,
          2.2,
          'stone',
          0.04,
        );
      for (const t of [-0.6, 0.6])
        for (const s of [-0.24, 0.24]) k.box(0, 1.71, t + s, 2 * H - 0.08, 0.04, 0.05, 'slate', 0);
      for (let i = 0; i < 52; i++)
        for (const t of [-0.6, 0.6]) k.box((i - 25.5) * 0.5, 1.705, t, 0.12, 0.02, 0.72, 'wood', 0);
      for (const s of [-1, 1]) k.box(0, 1.7, s * 1.2, 2 * H - 0.06, 0.16, 0.05, 'paper', 0);
    });
    [1, -1].forEach((d, j) => {
      const m = go(
        (k) => {
          for (let i = 0; i < 5; i++) k.at(0, 0, (i - 2) * 2.2, (k) => toy.coach(k, j ? 'teal' : 'plum'));
        },
        null,
        0,
        0,
        0.86,
      );
      m.rotation.y = (d * PI) / 2;
      W.userData.anim.push((t) => {
        const L = 52,
          u = ((t * 2.6 + j * 26) % L) - L / 2;
        m.position.set(u * d, 1.73, -10.6 - 0.6 * d);
      });
    });
    trees(
      'round',
      [
        [-12, -11.6],
        [-9, -12.2],
        [-5.4, -12.1],
        [-1.4, -12.1],
        [3.2, -12.2],
        [7, -12.1],
        [11.8, -12],
        [-12, -7.7],
        [-9.6, -7.6],
        [-1.4, -7],
        [-12, -0.2],
        [-12, 2.4],
        [-2.1, -3.4],
        [-12, 5],
      ],
      1,
    );
    trees(
      'round',
      [
        [-10.4, 5.4],
        [-10.6, 8],
        [-10.4, 10.8],
        [-12.1, 12],
      ],
      1.05,
    );
    trees(
      'tall',
      [
        [-9.9, 0.1],
        [-8.5, 0.1],
        [-5.5, 0.1],
        [-4.1, 0.1],
      ],
      0.62,
    );
    plate(G, box2(-11.4, 1.1, -4.8, 3.6, 0.4), 0.092, 'turf');
    hedge(S, [[-8.1, 3.8, 6.4, 0.22]]);
    benches(S, [
      [-6.4, 0.7, 0],
      [-9.6, 0.7, 0],
    ]);
    put('', stallK('coral', ['ochre', 'coral']), -9.8, 0.09, 12, PI, 0.95, 0.7, 1.6);
    const T1 = off2(A(RR - 0.55, PI, PI * 1.5), 8),
      T2 = off2(A(RR + 0.55, PI, PI * 1.5).reverse(), 8);
    streamT(go, W, T1, 8.2, SPD, ['taxi', 'taxi', 'bus', 'taxi', 'car'], 0);
    streamT(go, W, T2, 8.2, SPD, ['taxi', 'car', 'taxi', 'taxi', 'taxi'], 3);
    const o1 = track(
      corners(
        [
          [12.2, 1.7],
          [12.2, 6.4],
          [8.6, 8.6],
          [6.4, 12.2],
          [1.7, 12.2],
          [1.6, 10.2],
          [8.2, 8.2],
          [10.2, 1.6],
        ],
        1.1,
      ).flatMap((p) => [p]),
    );
    [
      ['ferry', 0],
      ['sail', 0.36],
      ['sail', 0.7],
    ].forEach(([n, f], i) => {
      const g = go((k) => toy[n](k, HUES[i]), o1, f * o1.len, 0.36, n == 'ferry' ? 0.66 : 0.74, -0.74);
      W.userData.anim.push((t) => {
        g.position.y += 0.018 * Math.sin(t * 0.8 + i);
        g.rotation.z = 0.028 * Math.sin(t * 0.7 + i);
      });
    });
  },
};
/* extend an open path straight past both cut edges */
const off2 = (p, ext) => {
  const a = p[0],
    b = p[1],
    y = p[p.length - 1],
    x = p[p.length - 2],
    u = (s, t) => {
      const l = Math.hypot(s[0] - t[0], s[1] - t[1]);
      return [(s[0] - t[0]) / l, (s[1] - t[1]) / l];
    },
    h = u(a, b),
    e = u(y, x),
    pre = [],
    post = [];
  for (let i = Math.round(ext / 0.8); i > 0; i--) pre.push([a[0] + h[0] * i * 0.8, a[1] + h[1] * i * 0.8]);
  for (let i = 1; i <= Math.round(ext / 0.8); i++) post.push([y[0] + e[0] * i * 0.8, y[1] + e[1] * i * 0.8]);
  return track([...pre, ...p, ...post], false);
};

cities.shimla = {
  name: 'Shimla',
  line: 'A toy train, tin roofs and fresh snow',
  col: {
    bg: '#dbe4ee',
    ti: '#97adc6',
    a: '#cbd7e4',
    b: '#b8c7d7',
    c: '#93a8bf',
    sh: '#4d6684',
    ao: '#62799a',
    w: '#a9cfe0',
    sky: '#f7fbff',
  },
  facts: [
    ['About 2,200 metres up in the Himalayas', 'The slab climbs in four clean steps to the back corner'],
    [
      'A narrow-gauge mountain railway',
      'A toy train rounds the first ledge and slides out through the cut edge',
    ],
    ['Steep slopes and pitched tin roofs', 'Rows of houses face the valley from every step'],
    ['A yellow church on the main ridge', 'The centrepiece, alone on the highest square'],
    ['A stone lodge from the 1880s', 'It sits at the foot of the hill, behind its lawn'],
    ['A ropeway up to the hilltop', 'Two cabins trade places, slowly'],
  ],
  get shape() {
    const H = HS,
      n = 4.1;
    return poly2(
      [
        [-H, -H],
        [H, -H],
        [H, H - n],
        [H - n, H - n, 0.7],
        [H - n, H],
        [-H, H],
      ],
      1,
    );
  },
  build({ S, G, W, put, go, trees }) {
    const H = HS,
      n = 4.1,
      h = 1.3,
      rd = 6.9,
      rw = 2.2,
      e = 0.12;
    slab(W, G, { base: this.shape, land: [this.shape] });
    plate(
      G,
      this.shape.map(([x, z]) => [x * 0.991, z * 0.991]),
      0.004,
      'road',
    );
    const E = [4.95, 1.55, -1.9, -5.4];
    E.forEach((v, i) =>
      tier(
        G,
        corners(
          [
            [-H, -H, i ? 1 : 1],
            [v, -H, 0.05],
            [v, v, 1.3],
            [-H, v, 0.05],
          ],
          0.05,
        ),
        i * h,
        h,
        i % 2 ? 'snow2' : 'snow',
      ),
    );
    const L = H - 0.35;
    block(
      G,
      corners(
        [
          [-L, rd + rw / 2],
          [rd - rw / 2, rd + rw / 2],
          [rd - rw / 2, L],
          [-L, L],
        ],
        0.6,
      ),
      'snow',
    );
    block(
      G,
      corners(
        [
          [rd + rw / 2, -L],
          [L, -L],
          [L, rd - rw / 2],
          [rd + rw / 2, rd - rw / 2],
        ],
        0.6,
      ),
      'snow',
    );
    block(G, box2(-L, E[0] - 0.05, rd - rw / 2, rd - rw / 2, 0.1), 'snow2', 0.07);
    block(G, box2(E[0] - 0.05, -L, rd - rw / 2, rd - rw / 2, 0.1), 'snow2', 0.07);
    roadX(G, rd, rw, -H + e, rd - rw / 2 - 0.5);
    roadX(G, rd, rw, rd + rw / 2 + 0.4, H - e);
    roadZ(G, rd, rw, -H + e, rd - rw / 2 - 0.5);
    roadZ(G, rd, rw, rd + rw / 2 + 0.4, H - e);
    zebra(G, rd - rw / 2 - 0.5, rd, 0, rw - 0.3);
    zebra(G, rd, rd - rw / 2 - 0.5, 1, rw - 0.3);
    put('Church on the ridge', (k) => k.at(0, 1, 0, church), -9.3, 4 * h, -9.3, PI / 4, 0.92, 2.4, 8);
    put('Hill lodge', (k) => k.at(0, 0.02, 0, lodge), -7.3, 0.09, 10.3, 0, 0.82, 3, 5);
    /* the railway round the first ledge */
    const m = 3.45,
      rc = 2.5,
      line = off2(
        [
          ...Array.from({ length: 14 }, (_, i) => [-H + (i * (m - rc + H)) / 14, m]),
          ...Array.from({ length: 15 }, (_, i) => {
            const a = PI / 2 - ((i / 14) * PI) / 2;
            return [m - rc + Math.cos(a) * rc, m - rc + Math.sin(a) * rc];
          }),
          ...Array.from({ length: 14 }, (_, i) => [m, m - rc - ((i + 1) * (m - rc + H)) / 14]),
        ],
        14,
      ),
      y1 = h + 0.01;
    for (let s = 0; s < line.len; s += 0.42) {
      const p = line.at(s);
      if (Math.max(Math.abs(p[0]), Math.abs(p[1])) < H - 0.15)
        G.at(p[0], y1, p[1], (k) => k.box(0, 0, 0, 0.95, 0.04, 0.17, 'wood', 0), Math.atan2(p[2], p[3]));
    }
    for (const o of [-0.3, 0.3]) {
      const N = 260;
      for (let i = 0; i < N; i++) {
        const p = line.at((i / N) * line.len),
          q = line.at(((i + 1) / N) * line.len);
        if (Math.max(Math.abs(p[0]), Math.abs(p[1]), Math.abs(q[0]), Math.abs(q[1])) < H - 0.05)
          G.beam(
            [p[0] - p[3] * o, y1 + 0.07, p[1] + p[2] * o],
            [q[0] - q[3] * o, y1 + 0.07, q[1] + q[2] * o],
            0.05,
            'slate',
          );
      }
    }
    for (let i = 0; i < 5; i++) {
      const g = go((k) => (i ? toy.coach(k, i % 2 ? 'ochre' : 'teal') : toy.engine(k)), null, 0, 0, 0.86);
      W.userData.anim.push((t) => {
        const s = ((t * 1.35) % (line.len + 4)) - i * 1.98 + (i ? -0.08 : 0),
          p = line.at(s);
        g.visible = s > 0 && s < line.len;
        g.position.set(p[0], y1 + 0.09, p[1]);
        g.rotation.y = Math.atan2(p[2], p[3]);
      });
    }
    for (let i = 0; i < 7; i++) {
      const g = go(
        (k) =>
          k
            .ball(0, 0, 0, 0.24, 'white')
            .ball(0.16, 0.1, 0.02, 0.17, 'white')
            .ball(-0.14, 0.06, 0.05, 0.15, 'white'),
        null,
        0,
        0,
        1,
      );
      g.traverse((o) => (o.castShadow = false));
      W.userData.anim.push((t) => {
        const u = (t * 0.3 + i / 7) % 1,
          s = (((((t - u / 0.3) * 1.35) % (line.len + 4)) + line.len + 4) % (line.len + 4)) + 0.55,
          p = line.at(s);
        g.visible = s > 1 && s < line.len;
        g.position.set(p[0] + u * 0.5, h + 1.55 + u * 1.9, p[1] - u * 0.3);
        g.scale.setScalar(
          Math.max(0.0001, Math.pow(Math.sin(Math.pow(u, 0.55) * PI), 1.3) * (0.45 + u * 0.8)),
        );
      });
    }
    const w = ['paper', 'sand', 'wall', 'blush', 'paper'],
      r = ['coral', 'teal', 'brick', 'ochre', 'plum', 'coral', 'stone'];
    let q = 0;
    const P = (x, z, y, ry, nf, shop, ww = 1.72, d = 1.65) => {
      const i = q++;
      put(
        '',
        (k) => B.hill(k, ww, d, nf, w[i % 5], r[(i * 3) % 7], shop && HUES[(i * 2) % 4], i),
        x,
        y,
        z,
        ry,
        1,
        1,
        3.6,
      );
    };
    [-11.8, -9.3, -6.8, -4.3, -1.8].forEach((v, i) => {
      P(v, -0.35, 2 * h, 0, 1 + (i % 2), 0);
      P(-0.35, v, 2 * h, PI / 2, 2 - (i % 2), 0);
    });
    [-11.6, -9.1, -6.6, -4.1].forEach((v, i) => {
      P(v, -3.75, 3 * h, 0, 1 + ((i + 1) % 2), 0);
      P(-3.75, v, 3 * h, PI / 2, 1 + (i % 2), 0);
    });
    [
      [10.2, 3.6, 2],
      [10.2, 1.2, 1],
      [10.2, -1.2, 2],
      [10.2, -3.6, 1],
    ].forEach(([x, z, nf], i) => P(x, z, 0.09, -PI / 2, nf, i % 2 == 0));
    P(1.4, 10.4, 0.09, PI, 2, 1);
    P(3.8, 10.4, 0.09, PI, 1, 1);
    const T_ = (L, s) =>
      L.forEach(([x, z, y = 0.09], i) =>
        S.obj(x, y, z, i, s * (0.88 + (0.24 * ((i * 7) % 5)) / 4), 0.45 + (26 - (x + z)) * 0.02, 0.5, (k) =>
          tree.pine(k, 1, 1),
        ),
      );
    T_(
      [
        [-12.1, 9.8],
        [-11.9, 12.1],
        [-2.6, 9.4],
        [-2.4, 11.9],
        [-0.4, 12.2],
        [2.6, 12.2],
        [5.1, 12.1],
        [8.6, 4.9],
        [12, 4.8],
        [12.1, 2.4],
        [12, -0.1],
        [12.2, -2.5],
        [12, -5],
        [8.7, -5.6],
        [8.6, -7.6],
        [12.1, -12],
        [9.2, -12.1],
      ],
      1.15,
    );
    T_(
      [
        [-12.2, -0.2, 2 * h],
        [-0.3, -12.4, 2 * h],
        [0.55, 0.5, 2 * h],
        [-3, -0.1, 2 * h],
        [-0.1, -3, 2 * h],
        [-2.7, -2.7, 3 * h],
        [-3.5, -12.4, 3 * h],
        [-12.4, -3.6, 3 * h],
        [-5.4, -2.8, 3 * h],
        [-12, -7.2, 4 * h],
        [-7, -12, 4 * h],
        [-11.9, -11.8, 4 * h],
        [-10.4, -12.1, 4 * h],
        [-12.2, -9.8, 4 * h],
        [-6.1, -9, 4 * h],
        [-9, -6.2, 4 * h],
      ],
      1,
    );
    T_(
      [
        [2.4, 2.2, h],
        [-12.2, 2.3, h],
        [2.3, -12.2, h],
        [-6, 2.2, h],
        [2.2, -6, h],
      ],
      0.72,
    );
    lamps(S, [
      [-4.6, 8.25, 0],
      [-10, 8.25, 0],
      [0, 8.25, 0],
      [8.25, 0, PI / 2],
      [8.25, -6, PI / 2],
      [-2, 5.55, PI],
      [-8, 5.55, PI],
    ]);
    benches(S, [
      [-9.6, 8.4, 0],
      [-5, 8.4, 0],
      [9, -8.9, PI / 2],
    ]);
    /* ice rink */
    S.obj(10.4, 0.09, -8.6, 0, 1, 0.6, 0, (k) => {
      k.cyl(0, 0, 0, 1.55, 0.12, 'white', 1.55, 56).cyl(0, 0.1, 0, 1.4, 0.03, 'ice', 1.4, 56);
    });
    const a = new T.Vector3(10.4, 3.1, -11),
      z = new T.Vector3(-8.6, 4 * h + 3, -11.6);
    S.obj(0, 0, 0, 0, 1, 0.5, 0, (k) => {
      for (const [v, y, c] of [
        [a, 0.09, 'coral'],
        [z, 4 * h, 'teal'],
      ]) {
        k.box(v.x, y, v.z, 1.5, 1.5, 1.4, 'paper', 0.03)
          .box(v.x, y + 1.5, v.z, 1.8, 0.11, 1.7, c, 0.02)
          .box(v.x, y + 1.6, v.z, 1.6, 0.08, 1.5, 'white', 0.03);
        k.beam([v.x, y + 1.6, v.z], [v.x, v.y + 0.1, v.z], 0.12, 'slate').box(
          v.x,
          v.y,
          v.z,
          0.12,
          0.1,
          1.3,
          'slate',
          0,
        );
        win(k, 'wide', v.x, y + 0.45, v.z + 0.7, 1, 0.7, 0, true);
      }
      for (const s of [-0.5, 0.5])
        k.beam([a.x, a.y + 0.05, a.z + s], [z.x, z.y + 0.05, z.z + s], 0.028, 'slate');
    });
    for (const s of [0, 1]) {
      const g = go((k) => toy.cabin(k, s ? 'teal' : 'coral'), null, 0, 0, 0.9);
      W.userData.anim.push((t) => {
        const u = shuttle(t, 46, 0.06),
          p = 0.06 + 0.88 * (s ? 1 - u : u);
        g.position.set(mix(a.x, z.x, p), mix(a.y, z.y, p), a.z + (z.z - a.z) * p + (s ? 0.5 : -0.5));
        g.rotation.z = 0.02 * Math.sin(t * 0.9 + s * 2);
      });
    }
    stream(go, W, 'x', rd - 0.55, 1, rd, 0, ['car', 'bus', 'car']);
    stream(go, W, 'x', rd + 0.55, -1, rd, 0.16, ['car', 'car', 'mini']);
    stream(go, W, 'z', rd - 0.55, -1, rd, 0.5, ['car', 'car', 'car']);
    stream(go, W, 'z', rd + 0.55, 1, rd, 0.66, ['mini', 'car', 'car']);
    const N = 120,
      sn = new T.InstancedMesh(
        new T.SphereGeometry(0.045, 8, 6),
        new T.MeshBasicMaterial({ color: '#ffffff' }),
        N,
      ),
      o = new T.Object3D(),
      D = Array.from({ length: N }, () => [rr(-12.5, 12.5), rr(0, 15), rr(-12.5, 12.5), rr(0.6, 1.25)]);
    sn.frustumCulled = false;
    W.add(sn);
    W.userData.anim.push((t) => {
      D.forEach((d, i) => {
        const y = (((d[1] - t * 0.5 * d[3]) % 15) + 15) % 15;
        o.position.set(d[0] + Math.sin(t * 0.32 + i) * 0.5, y, d[2]);
        o.scale.setScalar(d[3] * sm(0, 1.5, y) * (1 - sm(13, 15, y)) + 0.0001);
        o.updateMatrix();
        sn.setMatrixAt(i, o.matrix);
      });
      sn.instanceMatrix.needsUpdate = true;
    });
  },
};

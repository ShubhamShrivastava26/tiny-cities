const T = THREE,
  $ = (i) => document.getElementById(i),
  PI = Math.PI,
  TAU = PI * 2,
  still = matchMedia('(prefers-reduced-motion:reduce)').matches;
let seed = 7;
const R = () => (seed = (seed * 16807) % 2147483647) / 2147483647,
  rr = (a, b) => a + R() * (b - a),
  pick = (a) => a[(R() * a.length) | 0];
const clamp = (v, a, b) => Math.min(b, Math.max(a, v)),
  sm = (a, b, v) => {
    v = clamp((v - a) / (b - a), 0, 1);
    return v * v * (3 - 2 * v);
  },
  mix = (a, b, t) => a + (b - a) * t;

/* ---------- one small palette; every colour in the scene snaps to it ---------- */
const PAL = {
  paper: '#f7f1e6',
  wall: '#eadfce',
  stone: '#d2c7b6',
  sand: '#ead2a6',
  ochre: '#dfa543',
  coral: '#d2714f',
  brick: '#b85a45',
  rose: '#e2a593',
  blush: '#f0cfbe',
  plum: '#48627f',
  teal: '#4f9187',
  mint: '#a9cdbd',
  sage: '#93ab74',
  green: '#7aa65a',
  deep: '#5a8a4c',
  lawn: '#bfd197',
  glass: '#8db4c8',
  water: '#5ea6bd',
  steel: '#9aa4b0',
  slate: '#59616e',
  ink: '#2b2e37',
  wood: '#9c6d48',
  pink: '#f0b6c2',
  white: '#ffffff',
};
const C3 = {},
  snap = {},
  PV = Object.values(PAL).map((h) => [h, new T.Color(h).getRGB({}, T.SRGBColorSpace)]);
const col = (k) => {
  if (C3[k]) return C3[k];
  let h = PAL[k] || k;
  if (!PAL[k]) {
    const a = new T.Color(k).getRGB({}, T.SRGBColorSpace);
    let m = 9;
    for (const [q, b] of PV) {
      const d = (a.r - b.r) ** 2 * 0.9 + (a.g - b.g) ** 2 * 1.3 + (a.b - b.b) ** 2 * 0.8;
      if (d < m) {
        m = d;
        h = q;
      }
    }
  }
  return (C3[k] = new T.Color(h));
};
const HUES = ['coral', 'ochre', 'teal', 'plum', 'sage'];
/* ---------- materials: soft matte and glass, one studio light, occlusion sampled from the city's own height map ---------- */
const X1 = new T.Texture(),
  U = {
    uT: { value: 0 },
    uC: { value: 0 },
    uH: { value: new T.Vector4(99, 99, -9, 0) },
    h1: { value: X1 },
    h2: { value: X1 },
    h3: { value: X1 },
    aoC: { value: new T.Color('#6a5a55') },
    uInv: { value: new T.Matrix4() },
    cap: { value: new T.Color('#e8dccb') },
    uA: { value: 1 },
  };
const VA = 'attribute vec4 aP;attribute float aW;uniform float uT,uC;uniform vec4 uH;\n',
  VB = `
{vec3 r=transformed-aP.xyz;float b=clamp((uT-aP.w)/1.15,0.,1.);float s=1.-pow(1.-b,5.);s=max(s,.0001);float y=s;
if(distance(aP.xz,uH.xy)<.02){float p=uC-uH.z;if(p>0.&&p<2.4)y*=1.+.085*exp(-3.6*p)*sin(11.*p);}
r.y*=y;r.xz*=mix(.8,1.,s)*(s<.012?0.:1.)*(1.+(s-y)*.3);r.x+=sin(uC*.9+aP.x*.5+aP.z*.3)*aW*r.y*.012;transformed=aP.xyz+r;}`;
const FA = `varying vec3 vL,vK;uniform sampler2D h1,h2,h3;uniform vec3 aoC;uniform float uA;
float hq(sampler2D t,float r,float g){float h=texture2D(t,(vL.xz+vK.xz*r*.95)/36.+.5).r;return clamp((h-vL.y-.04)/(r*g),0.,1.);}
`;
const patch = (m, o = {}) => {
  m.onBeforeCompile = (s) => {
    Object.assign(s.uniforms, U);
    const dp = m.isMeshDepthMaterial;
    s.vertexShader =
      (o.pop ? VA : '') +
      (dp ? '' : 'varying vec3 vL,vK;uniform mat4 uInv;\n') +
      s.vertexShader.replace(
        '#include <begin_vertex>',
        '#include <begin_vertex>' +
          (o.pop ? VB : '') +
          (dp
            ? ''
            : '\nmat4 lm=uInv*modelMatrix;vL=(lm*vec4(transformed,1.)).xyz;vK=normalize(mat3(lm)*objectNormal);'),
      );
    if (dp) return;
    let f =
      FA + (o.cut ? 'uniform vec3 cap;\n' : '') + (o.water ? 'uniform float uC;\n' : '') + s.fragmentShader;
    f = f.replace(
      '#include <aomap_fragment>',
      `float oc=1.-(1.-hq(h1,.32,1.5)*.42)*(1.-hq(h2,1.,1.7)*.46)*(1.-hq(h3,2.7,1.9)*.42);oc*=uA;vec3 aoT=mix(vec3(1.),aoC,oc);reflectedLight.indirectDiffuse*=aoT;reflectedLight.indirectSpecular*=1.-oc*.8;reflectedLight.directDiffuse*=mix(vec3(1.),aoT,.5);`,
    );
    if (o.water)
      f = f.replace(
        '#include <normal_fragment_maps>',
        `if(vK.y>.5){vec2 q=vL.xz;float t=uC;vec2 d=vec2(cos(q.x*1.7+q.y*.6+t*.7)+.6*cos(q.x*3.1-q.y*2.3-t*.9)+.4*cos(q.y*5.3+t*1.1),cos(q.y*1.5-q.x*.8-t*.6)+.6*cos(q.y*3.4+q.x*1.9+t*.8)+.4*cos(q.x*4.9-t));normal=normalize(normal+(viewMatrix*vec4(d.x,0.,d.y,0.)).xyz*.022);}`,
      );
    if (o.cut)
      f = f.replace(
        '#include <tonemapping_fragment>',
        'if(!gl_FrontFacing)gl_FragColor.rgb=cap;\n#include <tonemapping_fragment>',
      );
    s.fragmentShader = f;
  };
  m.customProgramCacheKey = () => 'v5' + JSON.stringify(o) + m.type;
  return m;
};
const S_ = (o, p) => patch(new T.MeshStandardMaterial({ roughness: 0.72, metalness: 0, ...o }), p),
  cutP = [0, 1, 2, 3].map(() => new T.Plane());
const CUT = { side: T.DoubleSide, clippingPlanes: cutP, clipShadows: true },
  GL = { color: '#8db4c8', roughness: 0.12, metalness: 0.25 },
  LT = { color: '#8db4c8', roughness: 0.18, emissive: '#000' };
const flat = S_({ vertexColors: true, roughness: 0.86 }),
  solidS = S_({ vertexColors: true }, { pop: 1 }),
  solid = S_({ vertexColors: true, ...CUT }, { cut: 1 }),
  glassS = S_(GL, { pop: 1 }),
  glassM = S_({ ...GL, ...CUT }, { cut: 1 }),
  litS = S_(LT, { pop: 1 }),
  litM = S_({ ...LT, ...CUT }, { cut: 1 }),
  bulbS = S_({ color: PAL.paper, emissive: '#000' }, { pop: 1 }),
  bulbM = S_({ color: PAL.paper, emissive: '#000', ...CUT }, { cut: 1 }),
  plain = S_({ vertexColors: true }),
  depthS = patch(new T.MeshDepthMaterial({ depthPacking: T.RGBADepthPacking }), { pop: 1 });
const waterM = S_(
  { color: '#5ea6bd', roughness: 0.07, metalness: 0.05, transparent: true, opacity: 0.9 },
  { water: 1 },
);

const V = new T.Vector3(),
  N = new T.Vector3(),
  GC = {},
  geo = (k, f) => {
    let q = GC[k];
    if (!q) {
      let x = f();
      if (x.index) x = x.toNonIndexed();
      q = GC[k] = [x.attributes.position.array, x.attributes.normal.array];
    }
    return q;
  };
class Kit {
  constructor() {
    this.L = {};
    this.A = {};
    for (const l of 'swgb') {
      this.L[l] = [[], [], []];
      this.A[l] = [[], []];
    }
    this.m = new T.Matrix4();
    this.st = [];
    this.v = [0, 0, 0, 0];
    this.w = 0;
    this.y0 = 0;
  }
  at(x, y, z, f, ry = 0, s = 1, rx = 0, rz = 0) {
    this.st.push(this.m);
    this.m = this.m
      .clone()
      .multiply(
        new T.Matrix4().compose(
          new T.Vector3(x, y, z),
          new T.Quaternion().setFromEuler(new T.Euler(rx, ry, rz)),
          new T.Vector3(s, s, s),
        ),
      );
    f(this);
    this.m = this.st.pop();
    return this;
  }
  obj(x, y, z, ry, s, birth, sway, f) {
    this.v = [x, y, z, birth];
    this.w = sway;
    this.y0 = y;
    this.at(x, y, z, f, ry, s);
    return this;
  }
  vert(l, x, y, z, a, b, c, k) {
    if (l == 'd') l = 's';
    const L = this.L[l];
    V.set(x, y, z).applyMatrix4(this.m);
    N.set(a, b, c).transformDirection(this.m);
    L[0].push(V.x, V.y, V.z);
    L[1].push(N.x, N.y, N.z);
    const s = this.tint || 1,
      q = col(k);
    L[2].push(q.r * s, q.g * s, q.b * s);
    const A = this.A[l];
    A[0].push(...this.v);
    A[1].push(this.w);
  }
  poly(l, P, k, c, ns) {
    const [a, b, d] = P,
      u = [b[0] - a[0], b[1] - a[1], b[2] - a[2]],
      w = [d[0] - a[0], d[1] - a[1], d[2] - a[2]];
    let n = [u[1] * w[2] - u[2] * w[1], u[2] * w[0] - u[0] * w[2], u[0] * w[1] - u[1] * w[0]],
      o = [0, 0, 0];
    P.forEach((q) => q.forEach((e, i) => (o[i] += e / P.length)));
    let I = P.map((_, i) => i);
    if (n[0] * (o[0] - c[0]) + n[1] * (o[1] - c[1]) + n[2] * (o[2] - c[2]) < 0) {
      I.reverse();
      n = n.map((e) => -e);
    }
    for (let i = 1; i < I.length - 1; i++)
      for (const j of [I[0], I[i], I[i + 1]]) this.vert(l, ...P[j], ...(ns ? ns[j] : n), k);
    return this;
  }
  box(x, y, z, w, h, d, k, b = 0.05, l = 's') {
    const c = [x, y + h / 2, z],
      H = [w / 2, h / 2, d / 2],
      mn = Math.min(w, h, d);
    if (l == 'd') l = 's';
    b = mn < 0.22 ? 0 : Math.min(b, mn / 3);
    const P = (s, ax) => [0, 1, 2].map((i) => c[i] + s[i] * (H[i] - (i == ax ? 0 : b))),
      A = (s, ax) => [0, 1, 2].map((i) => (i == ax ? s[i] : 0));
    for (let a = 0; a < 3; a++) {
      const e = (a + 1) % 3,
        f = (a + 2) % 3;
      for (const s of [-1, 1]) {
        const q = [
          [-1, -1],
          [1, -1],
          [1, 1],
          [-1, 1],
        ].map(([i, j]) => {
          const v = [0, 0, 0];
          v[a] = s;
          v[e] = i;
          v[f] = j;
          return v;
        });
        this.poly(
          l,
          q.map((v) => P(v, a)),
          k,
          c,
        );
      }
      if (b)
        for (const s of [-1, 1])
          for (const t of [-1, 1]) {
            const q = [
              [-1, e],
              [1, e],
              [1, f],
              [-1, f],
            ].map(([i, ax]) => {
              const v = [0, 0, 0];
              v[a] = i;
              v[e] = s;
              v[f] = t;
              return [v, ax];
            });
            this.poly(
              l,
              q.map((r) => P(...r)),
              k,
              c,
              q.map((r) => A(...r)),
            );
          }
    }
    if (b)
      for (const i of [-1, 1])
        for (const j of [-1, 1])
          for (const m of [-1, 1]) {
            const v = [i, j, m];
            this.poly(
              l,
              [0, 1, 2].map((a) => P(v, a)),
              k,
              c,
              [0, 1, 2].map((a) => A(v, a)),
            );
          }
    return this;
  }
  mesh3(G, k, x = 0, y = 0, z = 0, rx = 0, ry = 0, rz = 0, sx = 1, sy = sx, sz = sx, l = 's') {
    const [p, n] = G;
    this.st.push(this.m);
    this.m = this.m
      .clone()
      .multiply(
        new T.Matrix4().compose(
          new T.Vector3(x, y, z),
          new T.Quaternion().setFromEuler(new T.Euler(rx, ry, rz)),
          new T.Vector3(sx, sy, sz),
        ),
      );
    for (let i = 0; i < p.length; i += 3)
      this.vert(l, p[i], p[i + 1], p[i + 2], n[i] / (sx * sx), n[i + 1] / (sy * sy), n[i + 2] / (sz * sz), k);
    this.m = this.st.pop();
    return this;
  }
  cyl(x, y, z, r, h, k, r2 = r, n, l = 's') {
    n = n < 8 && n > 3 ? 8 : n || (r > 0.6 ? 28 : r > 0.2 ? 18 : 10);
    const q = r2 / r;
    return this.mesh3(
      geo('c' + q.toFixed(2) + n, () => new T.CylinderGeometry(q, 1, 1, n)),
      k,
      x,
      y + h / 2,
      z,
      0,
      0,
      0,
      r,
      h,
      r,
      l,
    );
  }
  ball(x, y, z, r, k, sy = 1, l = 's') {
    if (r < 0.1 && l != 'g') return this;
    return this.mesh3(
      geo(
        'b' + (r > 0.35 ? 2 : r > 0.18 ? 1 : 0),
        () => new T.SphereGeometry(1, r > 0.35 ? 24 : r > 0.18 ? 16 : 8, r > 0.35 ? 16 : r > 0.18 ? 10 : 6),
      ),
      k,
      x,
      y,
      z,
      0,
      0,
      0,
      r,
      r * sy,
      r,
      l == 'g' ? 'b' : l,
    );
  }
  cone(x, y, z, r, h, k, n = 20, ry = 0) {
    return this.mesh3(
      geo('k' + n, () => new T.ConeGeometry(1, 1, n)),
      k,
      x,
      y + h / 2,
      z,
      0,
      ry,
      0,
      r,
      h,
      r,
    );
  }
  lathe(x, y, z, s, k, pts, n = 24) {
    return this.mesh3(
      geo(
        'l' + n + pts.join(),
        () =>
          new T.LatheGeometry(
            pts.map((p) => new T.Vector2(...p)),
            n,
          ),
      ),
      k,
      x,
      y,
      z,
      0,
      0,
      0,
      s,
    );
  }
  dome(x, y, z, r, k, s = 1) {
    const n = r > 0.6 ? 28 : 18;
    this.mesh3(
      geo(
        'dome' + n,
        () =>
          new T.LatheGeometry(
            [
              [1, 0],
              [1.05, 0.2],
              [1.03, 0.44],
              [0.9, 0.72],
              [0.66, 0.95],
              [0.38, 1.1],
              [0.14, 1.2],
              [0.04, 1.34],
              [0, 1.42],
            ].map((p) => new T.Vector2(...p)),
            n,
          ),
      ),
      k,
      x,
      y,
      z,
      0,
      0,
      0,
      r,
      r * s * 0.84,
      r,
    );
    return this;
  }
  beam(a, b, r, k) {
    const A = new T.Vector3(...a),
      B = new T.Vector3(...b),
      d = B.clone().sub(A),
      e = new T.Euler().setFromQuaternion(
        new T.Quaternion().setFromUnitVectors(new T.Vector3(0, 1, 0), d.clone().normalize()),
      );
    A.add(B).multiplyScalar(0.5);
    return this.mesh3(
      geo('bx', () => new T.BoxGeometry(1, 1, 1)),
      k,
      A.x,
      A.y,
      A.z,
      e.x,
      e.y,
      e.z,
      r,
      d.length(),
      r,
    );
  }
  prism(x, y, z, w, h, d, k, hip = 0) {
    const a = w / 2,
      b = d / 2,
      c = [x, y + h / 3, z],
      A = [x - a, y, z - b],
      B = [x + a, y, z - b],
      C = [x + a, y, z + b],
      D = [x - a, y, z + b],
      E = [x, y + h, z - b + hip],
      F = [x, y + h, z + b - hip];
    [
      [A, D, F, E],
      [B, C, F, E],
      [A, B, E],
      [D, C, F],
      [A, B, C, D],
    ].forEach((f) => this.poly('s', f, k, c));
    return this;
  }
  /* flat panels for windows and doors; dir 0:+z 1:+x 2:-z 3:-x */
  panel(l, k, x, y, z, w, h, dir, arch, o = 0.014) {
    const a = (dir * PI) / 2,
      cx = Math.cos(a),
      sx = -Math.sin(a),
      n = [Math.sin(a), 0, Math.cos(a)],
      P = [];
    const q = (u, v) => P.push([x + cx * u + n[0] * o, y + v, z + sx * u + n[2] * o]);
    q(-w / 2, 0);
    q(w / 2, 0);
    if (arch == 2) {
      P.length = 0;
      for (let i = 0; i < 24; i++)
        q((Math.cos((i / 24) * TAU) * w) / 2, h / 2 + (Math.sin((i / 24) * TAU) * h) / 2);
    } else if (arch) {
      const r = w / 2;
      for (let i = 0; i <= 10; i++) q(Math.cos((i / 10) * PI) * r, h - r + Math.sin((i / 10) * PI) * r);
    } else {
      q(w / 2, h);
      q(-w / 2, h);
    }
    return this.poly(l, P, k, [x - n[0], y + h / 2, z - n[2]]);
  }
  dec(name, x, y, z, w, h, dir = 0) {
    const off = name.endsWith('-'),
      n = off ? name.slice(0, -1) : name,
      g = off ? 'w' : 'g',
      a = (dir * PI) / 2,
      cx = Math.cos(a),
      sx = -Math.sin(a),
      nx = Math.sin(a),
      nz = Math.cos(a),
      S = (u, f) => f(x + cx * u, z + sx * u);
    const FR = (W, H, Y, ar, c = 'paper', mu = 1) => {
        const e = 0.075;
        this.panel('s', c, x, Y - e, z, W + e * 2, H + e * (ar == 2 ? 2 : 2), dir, ar, 0.012);
        this.panel(g, 'glass', x, Y, z, W, H, dir, ar, 0.02);
        if (mu) {
          this.panel('s', c, x, Y, z, 0.032, H, dir, 0, 0.026);
          this.panel('s', c, x, Y + H * (ar ? 0.5 : 0.52), z, W, 0.032, dir, 0, 0.026);
        }
        return this;
      },
      SL = (W, Y, c = 'paper') =>
        this.box(x + nx * 0.05, Y, z + nz * 0.05, dir % 2 ? 0.12 : W, 0.055, dir % 2 ? W : 0.12, c, 0);
    if (n == 'sash') {
      FR(w * 0.68, h * 0.7, y + h * 0.12, 0);
      return SL(w * 0.92, y + h * 0.02);
    }
    if (n == 'wide') {
      FR(w * 0.8, h * 0.7, y + h * 0.12, 0, 'paper', 0);
      for (const u of [-1, 1])
        S(u * w * 0.135, (X, Z) =>
          this.panel('s', 'paper', X, y + h * 0.12, Z, 0.03, h * 0.7, dir, 0, 0.026),
        );
      return this;
    }
    if (n == 'shop') return FR(w * 0.92, h * 0.8, y + h * 0.06, 0, 'slate', 0);
    if (n == 'green' || n == 'blue' || n == 'red') {
      const c = { green: 'teal', blue: 'plum', red: 'brick' }[n];
      FR(w * 0.4, h * 0.8, y + h * 0.1, 0);
      for (const u of [-1, 1])
        S(u * w * 0.36, (X, Z) => {
          this.box(
            X + nx * 0.02,
            y + h * 0.06,
            Z + nz * 0.02,
            dir % 2 ? 0.05 : w * 0.2,
            h * 0.88,
            dir % 2 ? w * 0.2 : 0.05,
            c,
            0,
          );
        });
      SL(w * 1.02, y + h * 0.0);
      return this.box(
        x + nx * 0.04,
        y + h * 0.98,
        z + nz * 0.04,
        dir % 2 ? 0.1 : w * 0.62,
        0.05,
        dir % 2 ? w * 0.62 : 0.1,
        'paper',
        0,
      );
    }
    if (n == 'fan' || n == 'arch' || n == 'jali')
      return FR(w * (n == 'fan' ? 0.72 : 0.6), h * 0.88, y + 0.06, 1, 'paper', w > 0.4);
    if (n == 'round') return FR(w * 0.72, h * 0.72, y + h * 0.06, 2, 'paper', 0);
    if (n.startsWith('door')) {
      const ar = n == 'door' ? 1 : 0;
      this.panel('s', 'paper', x, y, z, w * 0.74, h * 0.98, dir, ar, 0.012)
        .panel('s', n == 'doorG' ? 'teal' : 'wood', x, y, z, w * 0.58, h * 0.88, dir, ar, 0.022)
        .panel('s', 'ink', x, y, z, 0.02, h * 0.86, dir, 0, 0.028);
      return this;
    }
    if (n == 'rail')
      return this.box(
        x - nx * 0.03,
        y,
        z - nz * 0.03,
        dir % 2 ? 0.05 : w,
        h * 0.5,
        dir % 2 ? w : 0.05,
        'paper',
        0,
      );
    if (n == 'clock') {
      this.panel('g', 'paper', x, y, z, w, h, dir, 2, 0.02);
      S(0, (X, Z) => {
        this.panel('s', 'ink', X, y + h * 0.48, Z, w * 0.07, h * 0.34, dir, 0, 0.035);
      });
      return (
        S(w * 0.12, (X, Z) =>
          this.panel('s', 'ink', X, y + h * 0.47, Z, w * 0.27, h * 0.07, dir, 0, 0.035),
        ) || this
      );
    }
    if (n == 'tower') {
      const c = Math.max(2, Math.round(w / 0.5)),
        r = Math.max(2, Math.round(h / 0.62));
      for (let i = 0; i < r; i++)
        for (let j = 0; j < c; j++)
          S(((j - (c - 1) / 2) * w) / c, (X, Z) =>
            this.panel(
              (i * 3 + j * 5 + dir) % 7 < 4 ? 'g' : 'w',
              'glass',
              X,
              y + (h * (i + 0.22)) / r,
              Z,
              (w / c) * 0.62,
              (h / r) * 0.58,
              dir,
            ),
          );
      return this;
    }
    if (n.startsWith('sign'))
      return this.panel('s', HUES[(+n[4] || 0) % 5], x, y + h * 0.28, z, w * 0.9, h * 0.44, dir, 0, 0.05);
    if (n == 'stripe') return this.panel('s', 'ochre', x, y, z, w, h, dir);
    if (n == 'pandal') return this.panel('s', 'coral', x, y, z, w, h, dir);
    if (n == 'book') {
      for (let i = 0; i < 8; i++)
        S((((i % 4) - 1.5) * w) / 4, (X, Z) =>
          this.panel(
            's',
            HUES[(i * 3) % 5],
            X,
            y + ((i >> 2) * h) / 2 + 0.05,
            Z,
            (w / 4) * 0.72,
            h * 0.36,
            dir,
          ),
        );
      return this;
    }
    return this;
  }
  face() {
    return this;
  }
  build(stat) {
    const o = new T.Group(),
      mats =
        stat == 1
          ? { s: solidS, w: glassS, g: litS, b: bulbS }
          : stat == 2
            ? { s: flat, w: glassM, g: litM, b: bulbM }
            : stat == 3
              ? { s: plain, w: glassM, g: litM, b: bulbM }
              : { s: solid, w: glassM, g: litM, b: bulbM };
    for (const l of 'swgb') {
      const [p, n, c] = this.L[l];
      if (!p.length) continue;
      const q = new T.BufferGeometry(),
        at = (a, i) => new T.BufferAttribute(new Float32Array(a), i);
      q.setAttribute('position', at(p, 3));
      q.setAttribute('normal', at(n, 3));
      if (l == 's') q.setAttribute('color', at(c, 3));
      if (stat == 1) {
        q.setAttribute('aP', at(this.A[l][0], 4));
        q.setAttribute('aW', at(this.A[l][1], 1));
      }
      const m = new T.Mesh(q, mats[l]);
      m.castShadow = l == 's' || (l == 'w' && stat == 1);
      m.receiveShadow = true;
      if (stat == 1) {
        m.frustumCulled = false;
        m.customDepthMaterial = depthS;
      }
      o.add(m);
    }
    return o;
  }
}
C3.honey = new T.Color('#f0cb92');
C3.butter = new T.Color('#f6d98f');
C3.pinkA = new T.Color('#f2a596');
C3.pinkB = new T.Color('#f8cdbf');
geo(
  'dome',
  () =>
    new T.LatheGeometry(
      [
        [1, 0],
        [1.05, 0.2],
        [1.03, 0.44],
        [0.9, 0.72],
        [0.66, 0.95],
        [0.38, 1.1],
        [0.14, 1.2],
        [0, 1.3],
      ].map((p) => new T.Vector2(...p)),
      20,
    ),
);
const make = (f, st) => {
  const k = new Kit();
  k.y0 = -9;
  f(k);
  return k.build(st);
};

/* ---------- smooth paths: even spacing, blended headings ---------- */
function track(pts, closed = true) {
  const V3 = pts.map((p) => new T.Vector3(p[0], p[2] || 0, p[1])),
    c = new T.CatmullRomCurve3(V3, closed, 'centripetal'),
    n = 600;
  c.arcLengthDivisions = 1200;
  const len = c.getLength(),
    P = [];
  for (let i = 0; i <= n; i++) P.push(c.getPointAt(i / n));
  return {
    len,
    closed,
    P,
    at(s) {
      let u = closed ? (((s / len) % 1) + 1) % 1 : clamp(s / len, 0, 1);
      u *= n;
      const i = Math.min(n - 1, u | 0),
        t = u - i,
        a = P[i],
        b = P[i + 1],
        w = closed ? n : 0,
        q = (j) => (closed ? P[((j % n) + n) % n] : P[clamp(j, 0, n)]),
        d0 = q(i + 2)
          .clone()
          .sub(q(i - 2))
          .normalize(),
        d1 = q(i + 3)
          .clone()
          .sub(q(i - 1))
          .normalize(),
        d = d0.lerp(d1, t).normalize();
      return [mix(a.x, b.x, t), mix(a.z, b.z, t), d.x, d.z, mix(a.y, b.y, t), d.y];
    },
    dist(x, z) {
      let m = 99;
      for (let i = 0; i < P.length; i += 3) m = Math.min(m, Math.hypot(P[i].x - x, P[i].z - z));
      return m;
    },
  };
}
const corners = (p, r) => {
  const o = [];
  for (let i = 0; i < p.length; i++) {
    const a = p[(i + p.length - 1) % p.length],
      b = p[i],
      c = p[(i + 1) % p.length],
      u = (q) => {
        const l = Math.hypot(q[0] - b[0], q[1] - b[1]);
        return [(q[0] - b[0]) / l, (q[1] - b[1]) / l, l];
      },
      A = u(a),
      C = u(c),
      k = Math.min(b[2] ?? r, A[2] * 0.48, C[2] * 0.48),
      s = [b[0] + A[0] * k, b[1] + A[1] * k],
      e = [b[0] + C[0] * k, b[1] + C[1] * k];
    for (let j = 0; j <= 18; j++) {
      const t = j / 18,
        m = 1 - t;
      o.push([
        m * m * s[0] + 2 * m * t * b[0] + t * t * e[0],
        m * m * s[1] + 2 * m * t * b[1] + t * t * e[1],
      ]);
    }
  }
  return o;
};
const dense = (p, step = 0.8) => {
  const o = [];
  p.forEach((a, i) => {
    const b = p[(i + 1) % p.length],
      n = Math.max(1, Math.round(Math.hypot(a[0] - b[0], a[1] - b[1]) / step));
    for (let j = 0; j < n; j++) o.push([mix(a[0], b[0], j / n), mix(a[1], b[1], j / n)]);
  });
  return o;
};
const lane = (p, r) => track(dense(corners(p, r)));

/* ---------- plants: soft leafy canopies ---------- */
const canopy = (id, B) =>
  geo('can' + id, () => {
    const P = [],
      Q = [],
      ic = new T.IcosahedronGeometry(1, 3).attributes.position.array;
    for (const [bx, by, bz, r] of B)
      for (let i = 0; i < ic.length; i += 3) {
        const x = ic[i],
          y = ic[i + 1],
          z = ic[i + 2],
          f =
            1 +
            0.05 * Math.sin(x * 7 + by * 9) * Math.sin(y * 8 + bx * 7) +
            0.04 * Math.sin(z * 11 + bz * 5 + x * 6);
        P.push(bx + x * r * f, by + y * r * f, bz + z * r * f);
        const n = [
          x + 0.22 * Math.sin(y * 13 + bx * 20),
          y + 0.22 * Math.sin(z * 13 + by * 20),
          z + 0.22 * Math.sin(x * 13 + bz * 20),
        ];
        Q.push(...n);
      }
    const g = new T.BufferGeometry();
    g.setAttribute('position', new T.Float32BufferAttribute(P, 3));
    g.setAttribute('normal', new T.Float32BufferAttribute(Q, 3));
    return g;
  });
const LOW = [
    [0, 0.95, 0, 0.46],
    [0.36, 0.82, 0.14, 0.36],
    [-0.34, 0.86, 0.2, 0.36],
    [0.08, 0.84, -0.36, 0.35],
    [-0.1, 0.78, 0.4, 0.32],
  ],
  TOP = [
    [0.05, 1.3, 0.04, 0.4],
    [-0.24, 1.18, -0.12, 0.3],
    [0.28, 1.14, -0.1, 0.28],
  ];
const tree = {
  round(k, s = 1, a = 'deep', b = 'green') {
    k.cyl(0, 0, 0, 0.075 * s, 0.7 * s, 'wood', 0.055 * s);
    k.mesh3(canopy('L', LOW), a, 0, 0, 0, 0, 0, 0, s).mesh3(canopy('T', TOP), b, 0, 0, 0, 0, 0, 0, s);
  },
  blossom(k, s = 1) {
    tree.round(k, s, '#e79fb0', '#f3bfca');
  },
  tall(k, s = 1) {
    k.cyl(0, 0, 0, 0.05 * s, 0.3 * s, 'wood').mesh3(
      canopy('C', [
        [0, 0.55, 0, 0.3],
        [0, 0.9, 0, 0.31],
        [0, 1.25, 0, 0.27],
        [0, 1.55, 0, 0.2],
        [0, 1.78, 0, 0.12],
      ]),
      'deep',
      0,
      0,
      0,
      0,
      0,
      0,
      s,
    );
  },
  bush(k, s = 1) {
    k.mesh3(
      canopy('B', [
        [0, 0.16, 0, 0.26],
        [0.24, 0.12, 0.06, 0.2],
        [-0.22, 0.13, 0.08, 0.21],
      ]),
      'green',
      0,
      0,
      0,
      0,
      0,
      0,
      s,
    );
  },
  pine(k, s = 1, snow) {
    k.cyl(0, 0, 0, 0.07 * s, 0.3 * s, 'wood');
    [
      [0.56, 0.25, 0.7],
      [0.46, 0.62, 0.66],
      [0.35, 0.98, 0.6],
      [0.22, 1.32, 0.52],
    ].forEach(([r, y, h], i) => {
      const g = geo('fir', () => {
        const n = 18,
          c = new T.ConeGeometry(1, 1, n, 1, true),
          p = c.attributes.position;
        for (let j = 0; j < p.count; j++)
          if (p.getY(j) < 0) {
            const f = j % 2 ? 0.84 : 1.06;
            p.setXYZ(j, p.getX(j) * f, p.getY(j) - (j % 2 ? -0.05 : 0.04), p.getZ(j) * f);
          }
        c.computeVertexNormals();
        return c;
      });
      k.mesh3(g, i % 2 ? 'firA' : 'firB', 0, (y + h / 2) * s, 0, 0, i * 0.4, 0, r * s, h * s, r * s);
      if (snow)
        k.mesh3(g, 'white', 0, (y + h * 0.56) * s, 0, 0, i * 0.4, 0, r * 0.8 * s, h * 0.86 * s, r * 0.8 * s);
    });
  },
  palm(k, s = 1) {
    const q = [
      [0, 0],
      [0.05, 0.5],
      [0.13, 1],
      [0.25, 1.5],
      [0.42, 1.98],
    ];
    for (let i = 0; i < 4; i++)
      k.beam(
        [q[i][0] * s, q[i][1] * s, 0],
        [q[i + 1][0] * s, (q[i + 1][1] + 0.02) * s, 0],
        (0.12 - i * 0.015) * s,
        'wood',
      );
    for (let i = 0; i < 9; i++)
      k.at(
        0.42 * s,
        1.98 * s,
        0,
        (k) =>
          k.mesh3(
            geo('leaf5', () => {
              const g = new T.SphereGeometry(1, 14, 6),
                p = g.attributes.position;
              for (let j = 0; j < p.count; j++) {
                const u = (p.getX(j) + 1) / 2,
                  z = p.getZ(j);
                p.setXYZ(
                  j,
                  u * 0.98,
                  p.getY(j) * 0.03 + 0.26 * Math.sin(u * 2.3) - 0.5 * u * u - Math.abs(z) * 0.09,
                  z * 0.15 * (1 - 0.3 * u),
                );
              }
              g.computeVertexNormals();
              return g;
            }),
            i % 2 ? 'green' : 'deep',
            0,
            0,
            0,
            0,
            0,
            ((i % 3) - 1) * 0.14,
            s,
          ),
        (i / 9) * TAU,
      );
  },
};

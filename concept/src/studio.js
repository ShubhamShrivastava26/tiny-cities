/* ---------- studio ---------- */
const stage = $('stage'),
  ren = new T.WebGLRenderer({ antialias: true, alpha: true, powerPreference: 'high-performance' });
let PR = Math.min(devicePixelRatio, 2.5);
ren.setPixelRatio(PR);
ren.setClearColor(0, 0);
ren.shadowMap.enabled = true;
ren.shadowMap.type = T.VSMShadowMap;
ren.localClippingEnabled = true;
const el = ren.domElement;
stage.insertBefore(el, $('tag'));
el.setAttribute('role', 'img');
el.setAttribute(
  'aria-label',
  'A model city on a cut slab. Drag sideways to turn it, pinch to zoom, tap a landmark.',
);
el.tabIndex = 0;
T.ShaderChunk.tonemapping_pars_fragment = T.ShaderChunk.tonemapping_pars_fragment.replace(
  'vec3 CustomToneMapping( vec3 color ) { return color; }',
  'vec3 CustomToneMapping(vec3 c){c*=toneMappingExposure;float p=max(c.r,max(c.g,c.b));if(p<.7)return c;float d=1.-.7,n=1.-d*d/(p+d-.7);c*=n/p;return mix(c,vec3(n),.12*(1.-1./(.4*(p-n)+1.)));}',
);
ren.toneMapping = T.CustomToneMapping;
const scene = new T.Scene(),
  cam = new T.PerspectiveCamera(12, 1, 40, 420),
  sun = new T.DirectionalLight('#fff', 3),
  key = new T.HemisphereLight('#fff', '#fff', 0.5);
sun.position.set(-26, 33, 14);
sun.target.position.set(4, -1, 0);
sun.castShadow = true;
sun.shadow.mapSize.set(2048, 2048);
Object.assign(sun.shadow.camera, { left: -27, right: 27, top: 27, bottom: -25, near: 4, far: 100 });
sun.shadow.radius = 2.4;
sun.shadow.blurSamples = 14;
sun.shadow.bias = -0.0002;
sun.shadow.normalBias = 0.04;
scene.add(sun, sun.target, key);
const floorM = new T.ShadowMaterial({ opacity: 0.3, transparent: true }),
  floor = new T.Mesh(new T.PlaneGeometry(160, 160).rotateX(-PI / 2), floorM);
floor.position.y = -TH - 0.01;
floor.receiveShadow = true;
floor.renderOrder = -4;
scene.add(floor);
/* soft contact shadow, drawn from the slab's own outline */
const contact = (P) => {
  const c = document.createElement('canvas'),
    n = 512,
    k = n / 44;
  c.width = c.height = n;
  const g = c.getContext('2d');
  for (const [b, a] of [
    [14, 0.55],
    [44, 0.5],
    [90, 0.4],
  ]) {
    g.save();
    g.shadowColor = `rgba(255,255,255,${a})`;
    g.shadowBlur = b;
    g.shadowOffsetX = n * 2;
    g.beginPath();
    P.forEach(([x, z], i) => g[i ? 'lineTo' : 'moveTo']((x + 22) * k - n * 2, (z + 22) * k));
    g.closePath();
    g.fill();
    g.restore();
  }
  const m = new T.Mesh(
    new T.PlaneGeometry(44, 44).rotateX(-PI / 2),
    new T.MeshBasicMaterial({
      map: new T.CanvasTexture(c),
      transparent: true,
      depthWrite: false,
      toneMapped: false,
    }),
  );
  m.position.y = -TH - 0.005;
  m.renderOrder = -3;
  return m;
};

/* room light for reflections, one per time of day */
const pm = new T.PMREMGenerator(ren),
  room = (top, hor, low, box, p) => {
    const s = new T.Scene(),
      g = new T.SphereGeometry(20, 32, 24),
      a = [],
      q = new T.Color(),
      t = new T.Color(top),
      h = new T.Color(hor),
      l = new T.Color(low);
    for (let i = 0; i < g.attributes.position.count; i++) {
      const y = g.attributes.position.getY(i) / 20;
      y > 0 ? q.copy(h).lerp(t, Math.pow(y, 0.55)) : q.copy(h).lerp(l, Math.pow(-y, 0.4));
      a.push(q.r, q.g, q.b);
    }
    g.setAttribute('color', new T.Float32BufferAttribute(a, 3));
    s.add(new T.Mesh(g, new T.MeshBasicMaterial({ vertexColors: true, side: T.BackSide })));
    for (const [x, y, z, w, d, i] of box) {
      const m = new T.Mesh(
        new T.PlaneGeometry(w, d),
        new T.MeshBasicMaterial({ color: new T.Color(p).multiplyScalar(i), side: T.DoubleSide }),
      );
      m.position.set(x, y, z);
      m.lookAt(0, 0, 0);
      s.add(m);
    }
    return pm.fromScene(s, 0.02).texture;
  },
  envs = {};
const envOf = (c, t) =>
  envs[c.name + t] ||
  (envs[c.name + t] =
    t == 0
      ? room(
          '#ffffff',
          c.col.bg,
          c.col.a,
          [
            [-12, 9, 6, 9, 9, 3.2],
            [12, 6, 9, 5, 12, 1.6],
          ],
          '#ffffff',
        )
      : t == 1
        ? room('#c9b2d8', '#ffc8a0', '#d9a08c', [[-13, 5, 5, 10, 6, 3]], '#ffb27a')
        : room('#2a3566', '#46518c', '#1c2142', [[-10, 10, 4, 7, 7, 1.4]], '#9fb2ff'));

/* height map of the city, blurred three ways, drives the ambient occlusion */
const hm = (n) => new T.WebGLRenderTarget(n, n, { type: T.HalfFloatType, depthBuffer: true }),
  HT = hm(512),
  HB = [
    [hm(512), hm(512), 0.3],
    [hm(256), hm(256), 0.95],
    [hm(128), hm(128), 2.4],
  ],
  hcam = new T.OrthographicCamera(-18, 18, 18, -18, 1, 80);
hcam.position.set(0, 40, 0);
hcam.up.set(0, 0, -1);
hcam.lookAt(0, 0, 0);
const hMat = new T.ShaderMaterial({
    vertexShader:
      'varying float y;void main(){y=position.y;gl_Position=projectionMatrix*modelViewMatrix*vec4(position,1.);}',
    fragmentShader: 'varying float y;void main(){gl_FragColor=vec4(min(y,7.),0.,0.,1.);}',
  }),
  fq = new T.Mesh(
    new T.PlaneGeometry(2, 2),
    new T.ShaderMaterial({
      depthTest: false,
      depthWrite: false,
      uniforms: { t: { value: null }, d: { value: new T.Vector2() } },
      vertexShader: 'varying vec2 v;void main(){v=uv;gl_Position=vec4(position.xy,0.,1.);}',
      fragmentShader:
        'uniform sampler2D t;uniform vec2 d;varying vec2 v;void main(){float s=0.,w=0.;for(int i=-9;i<10;i++){float k=exp(-float(i*i)/26.);s+=k*texture2D(t,v+d*float(i)).r;w+=k;}gl_FragColor=vec4(s/w,0.,0.,1.);}',
    }),
  ),
  fs = new T.Scene();
fq.frustumCulled = false;
fs.add(fq);
const bake = (W) => {
  const tone = ren.toneMapping,
    cc = ren.getClearColor(new T.Color()),
    ca = ren.getClearAlpha();
  ren.toneMapping = T.NoToneMapping;
  ren.setClearColor(0, 1);
  const hid = W.children.filter((o) => !o.userData.still);
  hid.forEach((o) => (o.visible = false));
  const s = new T.Scene(),
    par = W.parent;
  s.add(W);
  W.rotation.y = 0;
  s.overrideMaterial = hMat;
  const au = ren.shadowMap.enabled;
  ren.shadowMap.enabled = false;
  ren.setRenderTarget(HT);
  ren.clear();
  ren.render(s, hcam);
  W.userData.h = [];
  for (const [a, b, sg] of HB) {
    const st = sg / 3.6 / 36,
      u = fq.material.uniforms,
      o = new T.WebGLRenderTarget(a.width, a.width, { type: T.HalfFloatType, depthBuffer: false });
    u.t.value = HT.texture;
    u.d.value.set(st, 0);
    ren.setRenderTarget(b);
    ren.render(fs, cam);
    u.t.value = b.texture;
    u.d.value.set(0, st);
    ren.setRenderTarget(o);
    ren.render(fs, cam);
    W.userData.h.push(o.texture);
  }
  ren.setRenderTarget(null);
  ren.shadowMap.enabled = au;
  ren.toneMapping = tone;
  ren.setClearColor(cc, ca);
  hid.forEach((o) => (o.visible = true));
  s.remove(W);
  par && par.add(W);
};

let world,
  items = [],
  cur,
  anim = [],
  clock = 0,
  uT = 0,
  uV = 1;
const cache = {};
function make_(id) {
  const c = cities[id],
    W = new T.Group(),
    S = new Kit(),
    G = new Kit();
  G.y0 = -99;
  C3.slabA = new T.Color(c.col.a);
  C3.slabB = new T.Color(c.col.b);
  C3.slabC = new T.Color(c.col.c);
  W.userData = { anim: [], items: [], tr: [], mv: [] };
  seed = id.length * 977 + id.charCodeAt(0);
  const item = (n, x, z, r, h, y = 0) => W.userData.items.push({ n, x, y, z, r, h }),
    del = (x, z) => 0.12 + (26 - (x + z)) * 0.02;
  const put = (n, f, x, y, z, ry, s, r, h) => {
      S.obj(x, y, z, ry, s, del(x, z), 0, f);
      item(n, x, z, r, h, y);
    },
    trees = (t, L, s = 1, ...a) =>
      L.forEach(([x, z, y = 0.09], i) => {
        const q = s * (0.9 + (0.22 * ((i * 7) % 5)) / 4);
        S.obj(x, y, z, i * 2.4, q, 0.45 + del(x, z), 1, (k) => tree[t](k, 1, ...a));
      }),
    go = (f, tr, s0, v, s = 1, y = 0) => {
      const g = new T.Group(),
        m = make(f);
      m.scale.setScalar(s);
      g.add(m);
      W.add(g);
      W.userData.mv.push(m);
      m.userData.s = s;
      if (tr)
        W.userData.anim.push((t) => {
          const p = tr.at(s0 + t * v),
            d = v < 0 ? -1 : 1;
          g.position.set(p[0], p[4] + y, p[1]);
          g.rotation.order = 'YXZ';
          g.rotation.y = Math.atan2(p[2] * d, p[3] * d);
          g.rotation.x = -Math.asin(clamp(p[5] * d, -1, 1));
        });
      return g;
    };
  c.build({ S, G, W, put, go, trees, item });
  for (const g of W.userData.free || [])
    g.traverse((o) => {
      if (o.isMesh) {
        o.material = plain;
      }
    });
  const g = G.build(2),
    s = S.build(1);
  g.userData.still = s.userData.still = true;
  W.add(g, s);
  W.userData.tris = ((S.L.s[0].length + G.L.s[0].length + S.L.w[0].length) / 9) | 0;
  const ct = contact(
    c.shape ||
      poly2(
        [
          [-HS, -HS],
          [HS, -HS],
          [HS, HS],
          [-HS, HS],
        ],
        1.1,
      ),
  );
  W.add(ct);
  W.userData.ct = ct;
  bake(W);
  return W;
}
function show(id) {
  cur = cities[id];
  if (world) scene.remove(world);
  world = cache[id] || (cache[id] = make_(id));
  scene.add(world);
  const h = world.userData.h;
  U.h1.value = h[0];
  U.h2.value = h[1];
  U.h3.value = h[2];
  U.aoC.value.set(cur.col.ao);
  U.cap.value.set(cur.col.a);
  items = world.userData.items;
  anim = world.userData.anim;
  uT = 0;
  uV = 1;
  yaw = yawT = yaw - 0.5;
  yawT = home;
  vel = 0;
  zt = 1;
  ftT = 0;
  U.uH.value.set(99, 99, -9, 0);
  theme();
  $('name').textContent = $('n2').textContent = cur.name;
  $('line').textContent = cur.line;
  $('facts').replaceChildren(
    ...cur.facts.map(([a, b]) => {
      const d = document.createElement('div'),
        x = document.createElement('dt'),
        y = document.createElement('dd');
      x.textContent = a;
      y.textContent = b;
      d.append(x, y);
      return d;
    }),
  );
}
let busy = 0,
  cv = 1,
  cvT = 1;
function swap(id) {
  if (cities[id] == cur || busy) return;
  busy = 1;
  uV = -3.4;
  uT = Math.min(uT, 2.1);
  setTimeout(
    () => {
      cvT = 0;
      $('name').style.opacity = $('line').style.opacity = 0;
    },
    still ? 0 : 260,
  );
  setTimeout(
    () => {
      show(id);
      zm = 1;
      fz = 0;
      cv = 0;
      light(1);
      step(0);
      ren.render(scene, cam);
      last = 0;
      requestAnimationFrame(() => {
        cvT = 1;
        $('name').style.opacity = 1;
        $('line').style.opacity = '';
        busy = 0;
      });
    },
    still ? 0 : 660,
  );
}
for (const i of ['name', 'line']) $(i).style.transition = 'opacity .35s ease';

/* ---------- light ---------- */
let time = 0,
  lit = 0;
const tc = new T.Color(),
  tb = new T.Color(),
  amber = new T.Color('#ffb84f'),
  lerpC = (c, h, k) => c.lerp(tc.set(h), k),
  mixH = (a, b, t) => '#' + tb.set(a).lerp(tc.set(b), t).getHexString();
const LC = () => {
  const c = cur.col;
  return [
    {
      s: '#fff0d9',
      si: 3.5,
      h: c.sky,
      g: c.a,
      hi: 0.3,
      ev: 0.6,
      sh: 0.34,
      shC: c.sh,
      ct: 0.3,
      e: 0,
      gl: '#8db4c8',
      w: c.w,
      ex: 1,
    },
    {
      s: '#ffb079',
      si: 2.7,
      h: '#ffd9c9',
      g: '#c89aa8',
      hi: 0.5,
      ev: 0.62,
      sh: 0.34,
      shC: '#7c4a52',
      ct: 0.32,
      e: 0.9,
      gl: '#a9a3b8',
      w: mixH(c.w, '#d99a92', 0.45),
      ex: 0.98,
    },
    {
      s: '#9db2ff',
      si: 0.95,
      h: '#7d8ce0',
      g: '#3a4070',
      hi: 0.5,
      ev: 0.75,
      sh: 0.5,
      shC: '#05070f',
      ct: 0.6,
      e: 1.35,
      gl: '#3f4d72',
      w: mixH(c.w, '#1f2f66', 0.62),
      ex: 1,
    },
  ][time];
};
function theme() {
  const c = cur.col,
    r = document.documentElement.style,
    v =
      time == 0
        ? [c.bg, c.ti, '#3b3128', '#ffffffa8', '#3b3128', '#fff']
        : time == 1
          ? [
              mixH(c.bg, '#e9a58d', 0.5),
              mixH(c.ti, '#a35f55', 0.5),
              '#4b2f2c',
              '#ffffff80',
              '#4b2f2c',
              '#fff',
            ]
          : [
              mixH('#1d2440', c.bg, 0.035),
              mixH('#4a5586', c.ti, 0.12),
              '#eef0fa',
              '#ffffff1f',
              '#eef0fa',
              '#20263f',
            ];
  ['--bg', '--ti', '--ink', '--card', '--on', '--ont'].forEach((n, i) => r.setProperty(n, v[i]));
  scene.environment = envOf(cur, time);
}
function light(k) {
  const l = LC(),
    L = (a, b) => a + (b - a) * k;
  lerpC(sun.color, l.s, k);
  lerpC(key.color, l.h, k);
  lerpC(key.groundColor, l.g, k);
  sun.intensity = L(sun.intensity, l.si);
  key.intensity = L(key.intensity, l.hi);
  floorM.opacity = L(floorM.opacity, l.sh);
  lerpC(floorM.color, l.shC, k);
  const ct = world.userData.ct.material;
  lerpC(ct.color, l.shC, k);
  ct.opacity = L(ct.opacity, l.ct);
  lit = L(lit, l.e);
  ren.toneMappingExposure = L(ren.toneMappingExposure, l.ex);
  for (const m of [flat, solid, solidS, plain, bulbM, bulbS]) m.envMapIntensity = l.ev;
  for (const m of [glassM, glassS, litM, litS]) {
    lerpC(m.color, l.gl, k);
    m.envMapIntensity = l.ev * 1.25;
  }
  for (const m of [litM, litS]) m.emissive.copy(amber).multiplyScalar(lit * 0.8);
  for (const m of [bulbM, bulbS]) m.emissive.copy(amber).multiplyScalar(lit * 1.2);
  lerpC(waterM.color, l.w, k);
  waterM.envMapIntensity = l.ev;
  lerpC(U.cap.value, time == 2 ? '#3b4468' : cur.col.a, k);
}

/* ---------- camera and touch ---------- */
const home = -PI / 4,
  Q = PI / 2;
let yaw = home,
  yawT = home,
  vel = 0,
  zm = 1,
  zt = 1,
  fz = 0,
  ftT = 0,
  tilt = 0.6,
  tiltT = 0,
  tv = 0,
  sp = 0,
  need = 60,
  last = 0,
  settle = 0,
  floatV = 0;
function size() {
  const w = stage.clientWidth,
    h = stage.clientHeight;
  ren.setSize(w, h, false);
  cam.aspect = w / h;
  const f = Math.tan((6 * PI) / 180),
    slim = cam.aspect < 0.8;
  need = Math.max((slim ? 39.5 : 44) / 2 / f / cam.aspect, (slim ? 40 : 36) / 2 / f);
  tilt = slim ? 0.62 : 0.56;
}
const ro = new ResizeObserver(() => {
  size();
  step(0);
  ren.render(scene, cam);
});
const pts = new Map(),
  ray = new T.Raycaster(),
  mv = new T.Vector2();
let moved = 0,
  pin = 0,
  tagT = 0,
  lastTap = 0,
  mt = 0;
const setZ = (z) => {
    zt = clamp(z, 0.92, 3.4);
    el.style.touchAction = zt > 1.08 ? 'none' : 'pan-y';
    if (zt < 1.08) ftT = 0;
  },
  hint = () => {
    $('hint').style.opacity = 0;
  };
el.addEventListener('pointerdown', (e) => {
  pts.set(e.pointerId, [e.clientX, e.clientY]);
  moved = pts.size == 1 ? 0 : 99;
  pin = 0;
  vel = 0;
  settle = 0;
  yawT = yaw;
  mt = performance.now();
});
addEventListener('pointermove', (e) => {
  const p = pts.get(e.pointerId);
  if (!p) return;
  const dx = e.clientX - p[0],
    dy = e.clientY - p[1];
  p[0] = e.clientX;
  p[1] = e.clientY;
  moved += Math.hypot(dx, dy);
  if (moved > 6) hint();
  if (pts.size > 1) {
    const [a, b] = [...pts.values()],
      d = Math.hypot(a[0] - b[0], a[1] - b[1]);
    if (pin) setZ((zt * d) / pin);
    pin = d;
    return;
  }
  const now = performance.now(),
    dt = Math.max(4, now - mt) / 1000;
  mt = now;
  const d = ((dx / stage.clientWidth) * (cam.aspect < 0.8 ? 2.7 : 4)) / Math.sqrt(zm);
  yawT += d;
  vel = mix(vel, d / dt, 0.35);
  if (zt > 1.08) ftT = clamp(ftT - ((dy / stage.clientHeight) * 44) / zm, -15, 15);
  else if (e.pointerType == 'mouse') tiltT = clamp(tiltT + dy * 0.0011, -0.16, 0.22);
});
/* let go and it glides on, then settles into the nearest clean corner view */
const up = (e) => {
  if (!pts.delete(e.pointerId)) return;
  tiltT = 0;
  if (performance.now() - mt > 80) vel = 0;
  vel = clamp(vel, -7, 7);
  if (!pts.size && zt < 1.35) {
    yawT = Math.round((yawT + vel * 0.42 - home) / Q) * Q + home;
    settle = 1;
  } else if (!pts.size) {
    yawT += vel * 0.3;
    settle = 1;
  }
  if (e.type == 'pointercancel' || moved > 7) return;
  const now = performance.now();
  if (now - lastTap < 290) {
    setZ(zt > 1.3 ? 1 : 2.1);
    lastTap = 0;
    return;
  }
  lastTap = now;
  const b = el.getBoundingClientRect();
  mv.set(((e.clientX - b.left) / b.width) * 2 - 1, 1 - ((e.clientY - b.top) / b.height) * 2);
  ray.setFromCamera(mv, cam);
  const r = ray.ray.clone().applyMatrix4(world.matrixWorld.clone().invert()),
    bx = new T.Box3(),
    h = new T.Vector3();
  let best = 1e9,
    it;
  for (const i of items) {
    bx.min.set(i.x - i.r, i.y, i.z - i.r);
    bx.max.set(i.x + i.r, i.y + i.h, i.z + i.r);
    if (r.intersectBox(bx, h)) {
      const d = h.distanceTo(r.origin);
      if (d < best) {
        best = d;
        it = i;
      }
    }
  }
  if (!it) return;
  U.uH.value.set(it.x, it.z, clock, 0);
  if (it.n) {
    const g = $('tag');
    g.textContent = it.n;
    g.style.transform = `translate(${clamp(e.clientX - b.left, 90, b.width - 90)}px,${Math.max(90, e.clientY - b.top - 54)}px) translateX(-50%)`;
    g.style.opacity = 1;
    clearTimeout(tagT);
    tagT = setTimeout(() => (g.style.opacity = 0), 1700);
  }
};
addEventListener('pointerup', up);
addEventListener('pointercancel', up);
el.addEventListener(
  'wheel',
  (e) => {
    if (e.ctrlKey || e.metaKey) {
      e.preventDefault();
      setZ(zt * Math.exp(-e.deltaY * 0.008));
    }
  },
  { passive: false },
);
el.addEventListener('keydown', (e) => {
  const d = { ArrowLeft: -1, ArrowRight: 1 }[e.key];
  if (d) {
    yawT += d * Q;
    settle = 1;
    hint();
    e.preventDefault();
  }
  if (e.key == '+' || e.key == '=') setZ(zt * 1.3);
  if (e.key == '-') setZ(zt / 1.3);
});
/* critically damped spring, exact for any frame time */
const spring = (x, v, to, w, dt) => {
  const f = x - to,
    g = (v + w * f) * dt,
    k = Math.exp(-w * dt);
  return [to + (f + g) * k, (v - w * g) * k];
};
let zv = 0,
  fv = 0,
  tvv = 0,
  cvv = 0;
const nrm = new T.Vector3(),
  UP = new T.Vector3(0, 1, 0),
  DIR = [
    [-1, 0],
    [1, 0],
    [0, -1],
    [0, 1],
  ];
function step(dt) {
  clock += dt;
  if (pts.size) {
    const o = yaw;
    yaw += (yawT - yaw) * (1 - Math.exp(-dt * 26));
    if (dt) sp = mix(sp, (yaw - o) / dt, 0.4);
  } else [yaw, sp] = spring(yaw, sp, yawT, settle ? 4.6 : 3.4, dt);
  [zm, zv] = spring(zm, zv, zt, 9, dt);
  [fz, fv] = spring(fz, fv, ftT, 10, dt);
  [tv, tvv] = spring(tv, tvv, tiltT, tiltT ? 14 : 6, dt);
  [cv, cvv] = spring(cv, cvv, cvT, cvT ? 6 : 13, dt);
  uT += dt * uV;
  U.uT.value = still ? 99 : uV > 0 ? uT : Math.max(0, uT);
  const mk = still ? 1 : sm(0.7, 1.7, uT);
  for (const m of world.userData.mv) m.scale.setScalar(Math.max(0.0001, mk * m.userData.s));
  U.uC.value = still ? 0 : clock;
  el.style.opacity = clamp(cv, 0, 1);
  const D = (need / zm) * (1 + 0.07 * (1 - clamp(cv, 0, 1))),
    a = tilt + tv,
    ty = mix(cam.aspect < 0.8 ? 0.6 : 0.9, 1.2, 1 - 1 / zm);
  cam.position.set(0, Math.sin(a) * D + ty, Math.cos(a) * D + fz);
  cam.lookAt(0, ty, fz);
  cam.near = Math.max(4, D - 60);
  cam.far = D + 90;
  cam.updateProjectionMatrix();
  world.rotation.y = yaw;
  world.updateMatrixWorld();
  U.uInv.value.copy(world.matrixWorld).invert();
  DIR.forEach(([x, z], i) => cutP[i].set(nrm.set(x, 0, z).applyAxisAngle(UP, yaw), HS - 0.02));
  light(dt ? 1 - Math.exp(-dt * 4.2) : 0);
  for (const f of anim) f(still ? 0 : clock);
}
let vis = true,
  fN = 0,
  fT = 0;
const io = new IntersectionObserver((e) => {
  vis = e[0].isIntersecting;
  last = 0;
});
io.observe(stage);
function tick(n) {
  requestAnimationFrame(tick);
  if (!vis) return;
  const dt = last ? Math.min(0.06, (n - last) / 1000) : 1 / 60;
  last = n;
  step(dt);
  ren.render(scene, cam);
  if (dt < 0.06) {
    fN++;
    fT += dt;
  }
  if (fN > 80) {
    if (fT / fN > 0.021) {
      if (PR > 1.5) {
        PR = Math.max(1.5, PR * 0.8);
        ren.setPixelRatio(PR);
        size();
      } else if (sun.shadow.mapSize.x > 1024) {
        sun.shadow.mapSize.set(1024, 1024);
        sun.shadow.radius = 2;
        sun.shadow.map.dispose();
        sun.shadow.mapPass.dispose();
        sun.shadow.map = sun.shadow.mapPass = null;
      } else if (PR > 1) {
        PR = Math.max(1, PR * 0.8);
        ren.setPixelRatio(PR);
        size();
      }
    }
    fN = fT = 0;
  }
}
{
  const g = $('cities'),
    i = g.querySelector('i'),
    mk = () => {
      const b = g.querySelector('[aria-pressed=true]');
      i.style.width = b.offsetWidth + 'px';
      i.style.transform = `translateX(${b.offsetLeft}px)`;
    };
  g.addEventListener('click', (e) => {
    const b = e.target.closest('button');
    if (!b || busy) return;
    for (const q of g.querySelectorAll('button')) q.setAttribute('aria-pressed', q == b);
    mk();
    swap(b.dataset.c);
  });
  mk();
  document.fonts?.ready.then(mk);
  addEventListener('resize', mk);
}
$('time').addEventListener('click', () => {
  time = (time + 1) % 3;
  const b = $('time');
  b.dataset.t = time;
  b.setAttribute('aria-label', 'Time of day: ' + ['day', 'dusk', 'night'][time]);
  theme();
  if (still) light(1);
});
if (!matchMedia('(pointer:coarse)').matches) $('hint').textContent = 'Drag to turn, double-click to zoom';
size();
show('kolkata');
light(1);
ro.observe(stage);
requestAnimationFrame(tick);

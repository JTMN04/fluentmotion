import * as THREE from 'three';
import { GLTFLoader } from 'three/addons/loaders/GLTFLoader.js';
import { VRMLoaderPlugin, VRMUtils } from '@pixiv/three-vrm';

const MODEL_URL = '/avatar/avatar.vrm';
const SIGNING_WIDTH = 1.0; // metres of horizontal space the hands need

function notify(name, payload) {
  const send = () => window.flutter_inappwebview.callHandler(name, payload);
  if (window.flutter_inappwebview && window.flutter_inappwebview.callHandler) {
    send();
  } else {
    window.addEventListener('flutterInAppWebViewPlatformReady', send, { once: true });
  }
}

const canvas = document.getElementById('stage');
const renderer = new THREE.WebGLRenderer({ canvas, antialias: true, alpha: true });
renderer.setPixelRatio(Math.min(window.devicePixelRatio, 2));
renderer.setClearColor(0x000000, 0);

const scene = new THREE.Scene();
const camera = new THREE.PerspectiveCamera(30, 1, 0.1, 20);

scene.add(new THREE.HemisphereLight(0xffffff, 0x8a7f72, 1.0));
const keyLight = new THREE.DirectionalLight(0xffffff, 2.0);
keyLight.position.set(1, 2, 2);
scene.add(keyLight);

let vrm = null;
let flip = 1;
let zoom = 1;

function frameUpperBody() {
  if (!vrm) return;
  const head = vrm.humanoid.getNormalizedBoneNode('head').getWorldPosition(new THREE.Vector3());
  const hips = vrm.humanoid.getNormalizedBoneNode('hips').getWorldPosition(new THREE.Vector3());

  const top = head.y + 0.28;
  const bottom = hips.y - 0.05;
  const centerY = (top + bottom) / 2;

  const halfFov = THREE.MathUtils.degToRad(camera.fov) / 2;
  const distForHeight = (top - bottom) / 2 / Math.tan(halfFov);
  const distForWidth = SIGNING_WIDTH / 2 / (Math.tan(halfFov) * camera.aspect);
  const distance = Math.max(distForHeight, distForWidth) * 1.05 * zoom;

  camera.position.set(0, centerY, distance);
  camera.lookAt(0, centerY, 0);
}

const RELAXED = {
  leftUpperArm: [0, 0, -66],
  rightUpperArm: [0, 0, 66],
};
const poseState = {};

function setBone(name, x, y, z) {
  if (!vrm) return;
  const node = vrm.humanoid.getNormalizedBoneNode(name);
  if (!node) return;
  const rad = THREE.MathUtils.degToRad;
  node.rotation.set(rad(x) * flip, rad(y), rad(z) * flip);
  poseState[name] = [x, y, z];
}

function setPose(pose) {
  Object.entries(pose).forEach(([name, angles]) =>
    setBone(name, angles[0], angles[1], angles[2])
  );
}

function resetPose() {
  Object.keys(poseState).forEach((name) => setBone(name, 0, 0, 0));
  Object.keys(poseState).forEach((name) => delete poseState[name]);
  setPose(RELAXED);
}

function setZoom(value) {
  zoom = value;
  frameUpperBody();
}

const ZERO = [0, 0, 0];
const mix = (a, b, k) => a + (b - a) * k;
let player = null;

function differs(a, b) {
  const bones = new Set([...Object.keys(a), ...Object.keys(b)]);
  for (const bone of bones) {
    const p = a[bone] || ZERO;
    const q = b[bone] || ZERO;
    if (Math.abs(p[0] - q[0]) + Math.abs(p[1] - q[1]) + Math.abs(p[2] - q[2]) > 1) {
      return true;
    }
  }
  return false;
}

function playSign(sign, speed = 1) {
  if (!sign || !sign.frames || sign.frames.length < 1) return;

  const frames = sign.frames.map((f) => ({
    ms: f.ms,
    pose: Object.assign({}, RELAXED, f.pose),
  }));
  if (frames.length === 1) {
    frames.push({ ms: frames[0].ms + 300, pose: frames[0].pose });
  }

  const startPose = Object.assign({}, RELAXED, poseState);
  const lead = differs(startPose, frames[0].pose) ? 220 : 0;
  if (lead > 0) {
    frames.forEach((f) => { f.ms += lead; });
    frames.unshift({ ms: 0, pose: startPose });
  }

  const bones = new Set();
  frames.forEach((f) => Object.keys(f.pose).forEach((b) => bones.add(b)));
  player = { frames, bones: [...bones], speed, start: performance.now() };
}

function updatePlayer(now) {
  if (!player) return;
  const { frames, bones } = player;
  const last = frames[frames.length - 1];
  const elapsed = (now - player.start) * player.speed;
  const time = Math.min(elapsed, last.ms);

  let i = 0;
  while (i < frames.length - 2 && time > frames[i + 1].ms) i++;
  const from = frames[i];
  const to = frames[i + 1];
  const span = Math.max(to.ms - from.ms, 1);
  const raw = Math.min(Math.max((time - from.ms) / span, 0), 1);
  const k = raw * raw * (3 - 2 * raw);

  bones.forEach((bone) => {
    const a = from.pose[bone] || ZERO;
    const b = to.pose[bone] || ZERO;
    setBone(bone, mix(a[0], b[0], k), mix(a[1], b[1], k), mix(a[2], b[2], k));
  });

  if (elapsed >= last.ms) {
    player = null;
    notify('signDone');
  }
}

window.fluent = { setBone, setPose, resetPose, setZoom, playSign };

function resize() {
  const w = canvas.clientWidth;
  const h = canvas.clientHeight;
  if (!w || !h) return;
  renderer.setSize(w, h, false);
  camera.aspect = w / h;
  camera.updateProjectionMatrix();
  frameUpperBody();
}
new ResizeObserver(resize).observe(canvas);

const loader = new GLTFLoader();
loader.register((parser) => new VRMLoaderPlugin(parser));
loader.load(
  MODEL_URL,
  (gltf) => {
    vrm = gltf.userData.vrm;
    VRMUtils.rotateVRM0(vrm);
    flip = vrm.meta && vrm.meta.metaVersion === '0' ? -1 : 1;
    console.log('VRM loaded, metaVersion ' + (vrm.meta && vrm.meta.metaVersion));
    scene.add(vrm.scene);
    resetPose();
    resize();
    notify('avatarReady');
  },
  undefined,
  (error) => {
    console.error(error);
    notify('avatarError', String((error && error.message) || error));
  }
);

const clock = new THREE.Clock();
function tick() {
  const dt = clock.getDelta();
  const t = clock.elapsedTime;
  if (vrm) {
    const spine = vrm.humanoid.getNormalizedBoneNode('spine');
    spine.rotation.x = Math.sin(t * 1.6) * 0.012;

    const phase = t % 4;
    const blink = phase > 3.8 ? Math.sin(((phase - 3.8) / 0.2) * Math.PI) : 0;
    if (vrm.expressionManager) vrm.expressionManager.setValue('blink', blink);

    updatePlayer(performance.now());

    vrm.update(dt);
  }
  renderer.render(scene, camera);
  requestAnimationFrame(tick);
}
tick();
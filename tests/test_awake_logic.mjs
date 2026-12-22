import assert from "node:assert/strict";
import fs from "node:fs";
import path from "node:path";
import vm from "node:vm";
import { fileURLToPath } from "node:url";

const __dirname = path.dirname(fileURLToPath(import.meta.url));
const logicPath = path.join(__dirname, "..", "contents", "ui", "AwakeLogic.js");
const source = fs.readFileSync(logicPath, "utf8").replace(/^\s*\.pragma\s+library\s*\r?\n/, "");

const ctx = { Date, Math, isFinite, String, Number };
vm.createContext(ctx);
vm.runInContext(source, ctx, { filename: "AwakeLogic.js" });

const plain = (v) => JSON.parse(JSON.stringify(v));

// 1. PRESETS
assert.equal(ctx.PRESETS.length, 6);
assert.deepEqual(
    plain(ctx.PRESETS.map((p) => p.minutes)),
    [0, 15, 30, 60, 120, 240]
);
assert.equal(ctx.PRESETS[0].label, "Indefinitely");
assert.equal(ctx.PRESETS[0].shortLabel, "∞");

// 2. formatRemainingCompact
assert.equal(ctx.formatRemainingCompact(0), "");
assert.equal(ctx.formatRemainingCompact(-5000), "");
assert.equal(ctx.formatRemainingCompact(NaN), "");
assert.equal(ctx.formatRemainingCompact(12000), "12s");
assert.equal(ctx.formatRemainingCompact(100), "1s");
assert.equal(ctx.formatRemainingCompact(60000), "1m");
assert.equal(ctx.formatRemainingCompact(15 * 60000), "15m");
assert.equal(ctx.formatRemainingCompact(59 * 60000 + 1000), "1h");
assert.equal(ctx.formatRemainingCompact(60 * 60000), "1h");
assert.equal(ctx.formatRemainingCompact(120 * 60000), "2h");
assert.equal(ctx.formatRemainingCompact(95 * 60000), "1h 35m");

// 3. formatRemainingLong
assert.equal(ctx.formatRemainingLong(0), "");
assert.equal(ctx.formatRemainingLong(-1000), "");
assert.equal(ctx.formatRemainingLong(45000), "< 1 min left");
assert.equal(ctx.formatRemainingLong(10 * 60000), "10 min left");
assert.equal(ctx.formatRemainingLong(60 * 60000), "1 hr left");
assert.equal(ctx.formatRemainingLong(120 * 60000), "2 hr left");
assert.equal(ctx.formatRemainingLong(135 * 60000), "2 hr 15 min left");

// 4. formatEndTime
assert.equal(ctx.formatEndTime(0), "");
assert.equal(ctx.formatEndTime(-1000), "");
const morning = new Date(2026, 0, 1, 9, 5, 0).getTime();
assert.equal(ctx.formatEndTime(morning), "Until 9:05 AM");
const midnight = new Date(2026, 0, 1, 0, 0, 0).getTime();
assert.equal(ctx.formatEndTime(midnight), "Until 12:00 AM");
const noon = new Date(2026, 0, 1, 12, 30, 0).getTime();
assert.equal(ctx.formatEndTime(noon), "Until 12:30 PM");
const evening = new Date(2026, 0, 1, 23, 45, 0).getTime();
assert.equal(ctx.formatEndTime(evening), "Until 11:45 PM");

// 5. buildStatusSubtitle
assert.equal(ctx.buildStatusSubtitle(false, 0, 1000), "Display & sleep allowed");
assert.equal(ctx.buildStatusSubtitle(true, 0, 1000), "Active · Indefinitely");
assert.equal(ctx.buildStatusSubtitle(true, 1000 + 30 * 60000, 1000), "Active · 30 min left");
assert.equal(ctx.buildStatusSubtitle(true, 500, 1000), "Active · Ending soon");

// 6. buildTooltip
assert.equal(ctx.buildTooltip(false, 0, 1000, 0), "Keep Awake — Off");
assert.equal(ctx.buildTooltip(false, 0, 1000, 1), "Keep Awake — Off (1 app active)");
assert.equal(ctx.buildTooltip(false, 0, 1000, 3), "Keep Awake — Off (3 apps active)");
assert.equal(ctx.buildTooltip(true, 0, 1000, 0), "Keep Awake — Active (Indefinitely)");
assert.equal(ctx.buildTooltip(true, 1000 + 90 * 60000, 1000, 0), "Keep Awake — Active (1 hr 30 min left)");

// 7. filterOtherInhibitions
assert.deepEqual(plain(ctx.filterOtherInhibitions(null, "Keep Awake")), []);
assert.deepEqual(plain(ctx.filterOtherInhibitions(undefined, "Keep Awake")), []);
const filtered = ctx.filterOtherInhibitions([
    { appName: "plasmashell", prettyName: "Plasma", reason: "Keep Awake", active: true, allowed: true },
    { appName: "plasmashell", prettyName: "Plasma", reason: "Keep Awake (30 min)", active: true, allowed: true },
    { appName: "ytm-rs", prettyName: "", reason: "Playing music", active: true, allowed: true },
    { appName: "vlc", prettyName: "VLC", reason: "Playing video", active: false, allowed: true },
    { appName: "chrome", prettyName: "Chrome", reason: "WebRTC", active: true, allowed: false },
    { appName: "   ", prettyName: "Empty", reason: "Ignored", active: true, allowed: true },
    { appName: "mpv", prettyName: "mpv Media Player", reason: "Video", active: true, allowed: true }
], "Keep Awake");

assert.deepEqual(plain(filtered), [
    { appName: "ytm-rs", displayName: "ytm-rs", reason: "Playing music" },
    { appName: "mpv", displayName: "mpv Media Player", reason: "Video" }
]);

console.log("All AwakeLogic tests passed.");

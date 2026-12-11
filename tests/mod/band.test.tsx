import { expect, mock, test } from "claude-code/testing";
import type { CommandRunInput, On, ProcessRunResult, SessionPromptCache, SessionRateLimit } from "claude-code";

// session.start no longer waits for git: let its background status refresh land.
type Timers = { setTimeout: (f: () => void, ms: number) => unknown };
const settled = () =>
  new Promise<void>((r) => (globalThis as unknown as Timers).setTimeout(() => r(), 20));

const HOUR = 3_600_000;
const NOW = Date.parse("2026-10-14T12:00:00Z");
const at = (ms: number) => new Date(NOW + ms).toISOString();

const LIMITS: SessionRateLimit[] = [
  { kind: "seven_day", percentUsed: 31, resetsAt: at(99 * HOUR) },
  { kind: "five_hour", percentUsed: 40, resetsAt: at(4 * HOUR) },
];

// A typed /command as the user enters it at the composer.
const typed = (command: string): CommandRunInput => ({
  command,
  args: "",
  origin: { kind: "composer" },
  presentation: { isFullscreen: false, columns: 160 },
});

// A finished git run, never truncated.
const ran = (exitCode: number, stdout: string, stderr = ""): ProcessRunResult => ({
  exitCode,
  stdout,
  stderr,
  isStdoutTruncated: false,
  isStderrTruncated: false,
});
// The 5-hour window is retired: a reading of it, fresh or saved, is never drawn or toasted.

const BAND = {
  plugin: "ck-tools",
  surface: "terminal",
  component: "AbovePrompt",
  props: {
    hasSurvey: false,
    isWorking: false,
    maxRows: 4,
    bodyColumns: 160,
    scroll: { offset: 0, bodyRows: 4 },
    view: {},
  },
} as const;

// A session at NOW with these limits, a store the test can read, and toasts collected.
function session(
  on: On,
  limits: SessionRateLimit[],
  saved: Record<string, unknown> = {},
  started: { startedAt: number; percent?: number; cache?: SessionPromptCache } = { startedAt: NOW },
) {
  const toasts: string[] = [];
  mock.clock(on, { now: NOW });
  on("store.get", (_$, e) => ({ value: saved[e.key] }));
  on("store.set", (_$, e) => {
    saved[e.key] = e.value;
    return { value: undefined };
  });
  on("session.usage", () => ({
    value: {
      startedAt: started.startedAt,
      context: { window: 200000, percent: started.percent },
      rateLimits: limits,
      promptCache: started.cache,
    },
  }));
  on("command.register", (_$, e) => ({ value: { command: e.name } }));
  on("ui.toast", (_$, e) => {
    toasts.push(e.text);
    return { value: undefined };
  });
  on("session.start", () => ({ cwd: "/p" }));
  on("ui.render", () => ({
    type: "Text",
    props: {},
    children: ["other band"],
  }));
  return { toasts, saved };
}

test("the band shows the weekly use, pace and reset, above the other bands; never 5h", async ($, on) => {
  session(on, LIMITS);
  await $.session.start({
    surface: "terminal",
    isInteractive: true,
    cwd: "/p",
  });
  const ui = await $.ui.mount(BAND as never);
  expect(await ui.find({ text: "7d" })).toBeDefined();
  expect(await ui.find({ text: "31%" })).toBeDefined();
  expect(await ui.find({ text: /resets 4d3h/ })).toBeDefined();
  expect(await ui.find({ text: "5h" })).toBeUndefined();
  expect(await ui.find({ text: "40%" })).toBeUndefined();
  expect(await ui.find({ text: "other band" })).toBeDefined();
});

test("nothing is drawn off a subscription, with no saved reading", async ($, on) => {
  session(on, []);
  await $.session.start({
    surface: "terminal",
    isInteractive: true,
    cwd: "/p",
  });
  const ui = await $.ui.mount(BAND as never);
  expect(await ui.find({ text: "other band" })).toBeDefined();
  expect(await ui.find({ text: "7d" })).toBeUndefined();
  const out = await $.command.run(typed("usage-pace"));
  expect(out.text).toContain("No plan-limit reading yet");
});

test("a new session draws the saved reading at once, with its age", async ($, on) => {
  const last = {
    at: NOW - 30 * 60_000,
    readings: [
      { kind: "five_hour", percentUsed: 77, resetsAt: at(3 * HOUR) },
      { kind: "seven_day", percentUsed: 12, resetsAt: at(100 * HOUR) },
    ],
  };
  session(on, [], { last });
  await $.session.start({
    surface: "terminal",
    isInteractive: true,
    cwd: "/p",
  });
  const ui = await $.ui.mount(BAND as never);
  expect(await ui.find({ text: "12%" })).toBeDefined();
  expect(await ui.find({ text: /as of 30m ago/ })).toBeDefined();
  expect(await ui.find({ text: "77%" })).toBeUndefined();
});

test("a measured reading is saved and toasts its thresholds once", async ($, on) => {
  const { toasts, saved } = session(on, []);
  on("session.measure", (_$, e) => ({ changed: e.changed }));
  await $.session.start({
    surface: "terminal",
    isInteractive: true,
    cwd: "/p",
  });
  const high = [{ kind: "seven_day", percentUsed: 81, resetsAt: at(140 * HOUR) }];
  const five = { kind: "five_hour", percentUsed: 99, resetsAt: at(1 * HOUR) };
  const measure = {
    context: { window: 200000 },
    rateLimits: [...high, five],
    changed: ["rateLimits"],
  } as never;
  await $.session.measure(measure);
  await $.session.measure(measure);
  expect(toasts).toEqual([
    "7d limit at 81% · resets 5d20h",
    "7d limit: at this pace it runs out in 6h34m, before it resets 5d20h",
  ]);
  expect((saved.last as { readings: unknown[] }).readings).toEqual(high);
});

test("/usage-band hides the band and remembers it; the other bands stay", async ($, on) => {
  const { saved } = session(on, LIMITS);
  await $.session.start({
    surface: "terminal",
    isInteractive: true,
    cwd: "/p",
  });
  const out = await $.command.run(typed("usage-band"));
  expect(out.text).toContain("hidden");
  expect(saved.hidden).toBe(true);
  const ui = await $.ui.mount(BAND as never);
  expect(await ui.find({ text: "7d" })).toBeUndefined();
  expect(await ui.find({ text: "other band" })).toBeDefined();
});

test("after /clear the saved reading comes back", async ($, on) => {
  const last = {
    at: NOW,
    readings: [{ kind: "seven_day", percentUsed: 55, resetsAt: at(48 * HOUR) }],
  };
  session(on, [], { last });
  on("classic.SessionStart", () => ({}));
  await $.classic.SessionStart({ source: "clear" } as never);
  const ui = await $.ui.mount(BAND as never);
  expect(await ui.find({ text: "55%" })).toBeDefined();
});

test("a narrow band puts the weekly limit under the status row", async ($, on) => {
  session(on, LIMITS);
  await $.session.start({
    surface: "terminal",
    isInteractive: true,
    cwd: "/p",
  });
  const ui = await $.ui.mount({
    ...BAND,
    props: { ...BAND.props, bodyColumns: 80 },
  } as never);
  expect(await ui.find({ text: "5h" })).toBeUndefined();
  expect(await ui.find({ text: "7d" })).toBeDefined();
  expect(await ui.find({ text: "other band" })).toBeDefined();
});

// A session on Opus, 12% of its context used, started 65 minutes ago; in a git repo or not.
function repo(on: On, isRepo = true) {
  session(on, LIMITS, {}, { startedAt: NOW - 65 * 60_000, percent: 12 });
  on("session.model", () => ({ value: "claude-opus-5-5" }));
  on("session.cwd", () => ({ value: "/p" }));
  on("process.run", (_$, e) => ({
    value: !isRepo
      ? ran(128, "", "fatal")
      : e.argv.includes("status")
        ? ran(0, "# branch.oid abc\n# branch.head main\n# branch.ab +1 -0\n? x\n")
        : ran(0, " 1 file changed, 4 insertions(+)\n"),
  }));
}

test("the status row shows branch, diff, model, context and session time", async ($, on) => {
  repo(on);
  await $.session.start({ surface: "terminal", isInteractive: true, cwd: "/p" });
  await settled();
  const ui = await $.ui.mount(BAND as never);
  expect(await ui.find({ text: "⎇ main" })).toBeDefined();
  expect(await ui.find({ text: "+4" })).toBeDefined();
  expect(await ui.find({ text: "−0" })).toBeDefined();
  expect(await ui.find({ text: "↑1" })).toBeDefined();
  expect(await ui.find({ text: "?1" })).toBeDefined();
  expect(await ui.find({ text: "◆ Opus 5.5" })).toBeDefined();
  expect(await ui.find({ text: "12%" })).toBeDefined();
  expect(await ui.find({ text: "◷ 1h05m" })).toBeDefined();
  expect(await ui.find({ text: "7d" })).toBeDefined();
  expect(await ui.find({ text: "other band" })).toBeDefined();
});

test("/usage-band hides the weekly limit only; the status row stays", async ($, on) => {
  repo(on);
  await $.session.start({ surface: "terminal", isInteractive: true, cwd: "/p" });
  await $.command.run(typed("usage-band"));
  const ui = await $.ui.mount(BAND as never);
  expect(await ui.find({ text: "7d" })).toBeUndefined();
  expect(await ui.find({ text: "◆ Opus 5.5" })).toBeDefined();
});

test("git runs with the repo's command-running config turned off", async ($, on) => {
  const calls: string[][] = [];
  session(on, LIMITS);
  on("session.model", () => ({ value: "opus" }));
  on("session.cwd", () => ({ value: "/p" }));
  on("process.run", (_$, e) => {
    // The disk check runs df beside git; only git's calls are checked here.
    if (e.argv[0] === "git") calls.push([...e.argv]);
    return { value: ran(0, "# branch.head main\n") };
  });
  await $.session.start({ surface: "terminal", isInteractive: true, cwd: "/p" });
  await settled();
  expect(calls.length).toBe(2);
  for (const argv of calls) {
    expect(argv).toContain("core.fsmonitor=false");
    expect(argv).toContain("core.hooksPath=/dev/null");
    expect(argv).toContain("--no-optional-locks");
  }
  expect(calls[1]).toContain("--no-ext-diff");
  expect(calls[1]).toContain("--no-textconv");
});

test("outside a git repo the row draws without the branch", async ($, on) => {
  repo(on, false);
  await $.session.start({ surface: "terminal", isInteractive: true, cwd: "/p" });
  await settled();
  const ui = await $.ui.mount(BAND as never);
  expect(await ui.find({ text: /⎇/ })).toBeUndefined();
  expect(await ui.find({ text: "◆ Opus 5.5" })).toBeDefined();
});

test("on desktop the bars are Svg pills and the separators dots; the terminal keeps its glyphs", async ($, on) => {
  session(on, LIMITS, {}, { startedAt: NOW, percent: 15 });
  await $.session.start({ surface: "desktop", isInteractive: true, cwd: "/p" });
  const desk = await $.ui.mount({ ...BAND, surface: "desktop" } as never);
  expect(await desk.find({ type: "Svg" })).toBeDefined();
  expect(await desk.find({ text: "31%" })).toBeDefined();
  expect(await desk.find({ text: /[█░▰▱│⎇]/ })).toBeUndefined();
  const term = await $.ui.mount(BAND as never);
  expect(await term.find({ type: "Svg" })).toBeUndefined();
  expect(await term.find({ text: /█/ })).toBeDefined();
});

test("the status row says when the prompt cache expires", async ($, on) => {
  const cache = { isWarm: true, ttl: "1h", expiresAt: NOW + 52 * 60_000 } as const;
  session(on, LIMITS, {}, { startedAt: NOW, percent: 15, cache });
  await $.session.start({ surface: "terminal", isInteractive: true, cwd: "/p" });
  await settled();
  const ui = await $.ui.mount(BAND as never);
  expect(await ui.find({ text: "cache 52m" })).toBeDefined();
});

// ---- disk space

const DF = (freeKb: number, totalKb = 488245288) =>
  `Filesystem 1024-blocks Used Available Capacity Mounted on\n/dev/disk1s1 ${totalKb} 1 ${freeKb} 88% /System/Volumes/Data\n`;
const GB = 1_048_576;

function diskSession(on: On, freeKb: number, saved: Record<string, unknown> = {}) {
  const out = session(on, LIMITS, saved);
  const dfCalls: string[][] = [];
  on("session.cwd", () => ({ value: "/p" }));
  on("process.run", (_$, e) => {
    if (e.argv[0] !== "df") return { value: ran(128, "", "fatal") };
    dfCalls.push([...e.argv]);
    return { value: ran(0, DF(freeKb)) };
  });
  return { ...out, dfCalls };
}

test("short disk space draws a segment and toasts once, pointing at disk-clean", async ($, on) => {
  const { toasts, saved, dfCalls } = diskSession(on, 8 * GB);
  await $.session.start({ surface: "terminal", isInteractive: true, cwd: "/p" });
  await settled();
  const ui = await $.ui.mount(BAND as never);
  expect(await ui.find({ text: /⛁ 8\.0 GB free · \/ck-tools:disk-clean/ })).toBeDefined();
  expect(toasts.filter((t) => t.startsWith("Disk"))).toEqual([
    "Disk space low: 8.0 GB free (2%) — /ck-tools:disk-clean shows what can go",
  ]);
  expect(dfCalls).toEqual([["df", "-Pk", "/p"]]);
  expect(saved[`diskAlerted:${encodeURIComponent("/System/Volumes/Data")}`]).toBe("low");
  // A second session inside the period reuses the saved reading: no df, no second toast.
  await $.session.start({ surface: "terminal", isInteractive: true, cwd: "/p" });
  await settled();
  expect(dfCalls.length).toBe(1);
  expect(toasts.filter((t) => t.startsWith("Disk")).length).toBe(1);
});

test("enough free space draws nothing; /disk-space checks now and reports", async ($, on) => {
  const { dfCalls } = diskSession(on, 200 * GB);
  await $.session.start({ surface: "terminal", isInteractive: true, cwd: "/p" });
  await settled();
  const ui = await $.ui.mount(BAND as never);
  expect(await ui.find({ text: /⛁/ })).toBeUndefined();
  const out = await $.command.run(typed("disk-space"));
  expect(out.text).toContain("200 GB free");
  expect(out.text).toContain("enough space");
  expect(out.text).toContain("checked every day");
  expect(dfCalls.length).toBe(2);
});

test("a saved reading past its period is checked again", async ($, on) => {
  const disk = { freeKb: 200 * GB, totalKb: 488245288, at: NOW - 25 * HOUR };
  const { dfCalls } = diskSession(on, 200 * GB, {
    [`disk:${encodeURIComponent("/System/Volumes/Data")}`]: disk,
    diskMounts: { "/p": "/System/Volumes/Data" },
  });
  await $.session.start({ surface: "terminal", isInteractive: true, cwd: "/p" });
  await settled();
  expect(dfCalls.length).toBe(1);
});

test("each volume keeps its own reading: a session on another disk never overwrites it", async ($, on) => {
  const other = { freeKb: 5 * GB, totalKb: 488245288, at: NOW - HOUR };
  const key = `disk:${encodeURIComponent("/Volumes/X")}`;
  const { saved, dfCalls } = diskSession(on, 200 * GB, { [key]: other, diskMounts: { "/x": "/Volumes/X" } });
  await $.session.start({ surface: "terminal", isInteractive: true, cwd: "/p" });
  await settled();
  expect(dfCalls.length).toBe(1);
  expect(saved[key]).toEqual(other);
  expect(saved[`disk:${encodeURIComponent("/System/Volumes/Data")}`]).toBeDefined();
  expect((saved.diskMounts as Record<string, string>)["/p"]).toBe("/System/Volumes/Data");
});

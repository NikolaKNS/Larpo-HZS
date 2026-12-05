import assert from "node:assert/strict";
import { describe, it } from "node:test";
import {
  bearingDegrees,
  formatDuration,
  formatPace,
  haversineMeters,
  levelForXp,
  paceSecPerKm,
  pathDistanceMeters,
  pointAlong,
  speedMps,
} from "../../shared/metrics.ts";
import { belgradeWeek, hasThreeDayStreak } from "../src/gamification.ts";

describe("distance and pace", () => {
  it("measures about 111.2 km per degree of latitude", () => {
    const meters = haversineMeters({ lat: 0, lng: 0 }, { lat: 1, lng: 0 });
    assert.ok(meters > 110_500 && meters < 111_500);
  });

  it("sums a path and ignores a single point", () => {
    const points = [
      { lat: 44.8, lng: 20.4 },
      { lat: 44.801, lng: 20.4 },
      { lat: 44.802, lng: 20.4 },
    ];
    const total = pathDistanceMeters(points);
    assert.ok(Math.abs(total - haversineMeters(points[0], points[1]) - haversineMeters(points[1], points[2])) < 0.01);
    assert.equal(pathDistanceMeters([points[0]]), 0);
  });

  it("computes pace in seconds per kilometre and speed in m/s", () => {
    assert.equal(paceSecPerKm(5000, 1500), 300);
    assert.equal(paceSecPerKm(0, 100), null);
    assert.equal(paceSecPerKm(1000, -1), null);
    assert.equal(speedMps(1000, 250), 4);
    assert.equal(speedMps(1000, 0), null);
  });

  it("formats pace and duration", () => {
    assert.equal(formatPace(300), "5:00");
    assert.equal(formatPace(323), "5:23");
    assert.equal(formatPace(null), "—");
    assert.equal(formatDuration(75), "1:15");
    assert.equal(formatDuration(3661), "1:01:01");
  });

  it("places a point along a straight northbound line", () => {
    const start = { lat: 44.8, lng: 20.46 };
    const end = { lat: 44.81, lng: 20.46 };
    const full = haversineMeters(start, end);
    const mid = pointAlong([start, end], full / 2);
    assert.ok(Math.abs(mid.lat - 44.805) < 0.0002);
    assert.ok(Math.abs(mid.lng - 20.46) < 0.00001);
    assert.ok(bearingDegrees(start, end) < 5 || bearingDegrees(start, end) > 355);
  });

  it("levels up every 200 XP", () => {
    assert.equal(levelForXp(0), 1);
    assert.equal(levelForXp(199), 1);
    assert.equal(levelForXp(200), 2);
    assert.equal(levelForXp(550), 3);
  });

  it("detects a three-day streak and the Belgrade week", () => {
    assert.equal(hasThreeDayStreak(["2026-12-03", "2026-12-04", "2026-12-05"]), true);
    assert.equal(hasThreeDayStreak(["2026-12-03", "2026-12-05", "2026-12-06"]), false);
    const week = belgradeWeek(new Date("2026-12-05T18:00:00Z"));
    assert.equal(week.start, "2026-11-30");
    assert.equal(week.end, "2026-12-06");
  });
});

// Picks the scene theme from the real time of day.
// Location: change LOCATION below (latitude, longitude in degrees, west is negative), or pass ?lat=35.68&lon=139.69 in the URL.
// Timezone: the browser's local zone by default (OBS on your PC = your zone). Add ?tz=America/Toronto to force one.
// Fixed hours instead of real sunrise: set FIXED to { sunrise: 6 * 60 + 30, sunset: 19 * 60 } (minutes after midnight).
(function () {
  const LOCATION = { lat: 43.65, lon: -79.38 };
  const FIXED = null;
  const SUNRISE_BEFORE = 45, SUNRISE_AFTER = 30;
  const SUNSET_BEFORE = 30, SUNSET_AFTER = 45;

  // Wall clock parts of `date` in the given zone (or local when tz is empty).
  function parts(date, tz) {
    if (!tz) {
      return { y: date.getFullYear(), m: date.getMonth() + 1, d: date.getDate(), h: date.getHours(), mi: date.getMinutes(), s: date.getSeconds() };
    }
    const f = new Intl.DateTimeFormat("en-US", { timeZone: tz, hour12: false, year: "numeric", month: "2-digit", day: "2-digit", hour: "2-digit", minute: "2-digit", second: "2-digit" });
    const o = {};
    for (const p of f.formatToParts(date)) o[p.type] = p.value;
    return { y: +o.year, m: +o.month, d: +o.day, h: (+o.hour) % 24, mi: +o.minute, s: +o.second };
  }

  function offsetMinutes(date, tz) {
    if (!tz) return -date.getTimezoneOffset();
    const p = parts(date, tz);
    const asUtc = Date.UTC(p.y, p.m - 1, p.d, p.h, p.mi, p.s);
    return Math.round((asUtc - date.getTime()) / 60000);
  }

  function dayOfYear(y, m, d) {
    const start = Date.UTC(y, 0, 1);
    return Math.floor((Date.UTC(y, m - 1, d) - start) / 86400000) + 1;
  }

  // NOAA solar calculation, returns sunrise and sunset in minutes after midnight UTC, NaN when the sun never rises or sets.
  function solarUtc(y, m, d, lat, lon) {
    const rad = Math.PI / 180;
    const doy = dayOfYear(y, m, d);
    const g = (2 * Math.PI / 365) * (doy - 1);
    const eqtime = 229.18 * (0.000075 + 0.001868 * Math.cos(g) - 0.032077 * Math.sin(g) - 0.014615 * Math.cos(2 * g) - 0.040849 * Math.sin(2 * g));
    const decl = 0.006918 - 0.399912 * Math.cos(g) + 0.070257 * Math.sin(g) - 0.006758 * Math.cos(2 * g) + 0.000907 * Math.sin(2 * g) - 0.002697 * Math.cos(3 * g) + 0.00148 * Math.sin(3 * g);
    const cosHa = Math.cos(90.833 * rad) / (Math.cos(lat * rad) * Math.cos(decl)) - Math.tan(lat * rad) * Math.tan(decl);
    if (cosHa > 1 || cosHa < -1) return { sunrise: NaN, sunset: NaN };
    const ha = Math.acos(cosHa) / rad;
    return { sunrise: 720 - 4 * (lon + ha) - eqtime, sunset: 720 - 4 * (lon - ha) - eqtime };
  }

  function compute(now, tz, loc) {
    const p = parts(now, tz);
    const nowMin = p.h * 60 + p.mi + p.s / 60;
    const where = (loc && isFinite(loc.lat) && isFinite(loc.lon)) ? loc : LOCATION;
    let sunrise, sunset;
    if (FIXED) {
      sunrise = FIXED.sunrise;
      sunset = FIXED.sunset;
    } else {
      const s = solarUtc(p.y, p.m, p.d, where.lat, where.lon);
      const off = offsetMinutes(now, tz);
      sunrise = s.sunrise + off;
      sunset = s.sunset + off;
      if (isNaN(sunrise) || isNaN(sunset)) { sunrise = 6 * 60; sunset = 18 * 60; }
    }
    let theme;
    if (nowMin >= sunrise - SUNRISE_BEFORE && nowMin <= sunrise + SUNRISE_AFTER) theme = "sunrise";
    else if (nowMin >= sunset - SUNSET_BEFORE && nowMin <= sunset + SUNSET_AFTER) theme = "sunset";
    else if (nowMin > sunrise && nowMin < sunset) theme = "day";
    else theme = "night";
    const sunU = theme === "night" ? null : Math.max(0, Math.min(1, (nowMin - sunrise) / (sunset - sunrise)));
    return { theme, sunU, sunrise, sunset, local: p, nowMin, where };
  }

  function hhmm(min) {
    const m = ((Math.round(min) % 1440) + 1440) % 1440;
    return String(Math.floor(m / 60)).padStart(2, "0") + ":" + String(m % 60).padStart(2, "0");
  }

  window.DayCycle = { LOCATION, compute, parts, hhmm };
})();

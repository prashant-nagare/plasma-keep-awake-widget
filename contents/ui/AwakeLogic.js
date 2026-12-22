.pragma library

var PRESETS = [
    { minutes: 0, label: "Indefinitely", shortLabel: "∞" },
    { minutes: 15, label: "15 min", shortLabel: "15m" },
    { minutes: 30, label: "30 min", shortLabel: "30m" },
    { minutes: 60, label: "1 hour", shortLabel: "1h" },
    { minutes: 120, label: "2 hours", shortLabel: "2h" },
    { minutes: 240, label: "4 hours", shortLabel: "4h" }
];

function formatRemainingCompact(remainingMs) {
    if (typeof remainingMs !== "number" || !isFinite(remainingMs) || remainingMs <= 0) {
        return "";
    }
    if (remainingMs < 60000) {
        return Math.max(1, Math.ceil(remainingMs / 1000)) + "s";
    }
    var totalMinutes = Math.ceil(remainingMs / 60000);
    if (totalMinutes < 60) {
        return totalMinutes + "m";
    }
    var hours = Math.floor(totalMinutes / 60);
    var mins = totalMinutes % 60;
    return mins === 0 ? (hours + "h") : (hours + "h " + mins + "m");
}

function formatRemainingLong(remainingMs) {
    if (typeof remainingMs !== "number" || !isFinite(remainingMs) || remainingMs <= 0) {
        return "";
    }
    if (remainingMs < 60000) {
        return "< 1 min left";
    }
    var totalMinutes = Math.ceil(remainingMs / 60000);
    if (totalMinutes < 60) {
        return totalMinutes + " min left";
    }
    var hours = Math.floor(totalMinutes / 60);
    var mins = totalMinutes % 60;
    return mins === 0 ? (hours + " hr left") : (hours + " hr " + mins + " min left");
}

function formatEndTime(endEpochMs) {
    if (typeof endEpochMs !== "number" || !isFinite(endEpochMs) || endEpochMs <= 0) {
        return "";
    }
    var d = new Date(endEpochMs);
    var h = d.getHours();
    var m = d.getMinutes();
    var period = h >= 12 ? "PM" : "AM";
    var hour12 = h % 12;
    if (hour12 === 0) {
        hour12 = 12;
    }
    var minStr = m < 10 ? ("0" + m) : String(m);
    return "Until " + hour12 + ":" + minStr + " " + period;
}

function buildStatusSubtitle(active, endTimeMs, nowMs) {
    if (!active) {
        return "Display & sleep allowed";
    }
    if (typeof endTimeMs !== "number" || endTimeMs <= 0) {
        return "Active · Indefinitely";
    }
    var rem = formatRemainingLong(endTimeMs - nowMs);
    return rem.length > 0 ? ("Active · " + rem) : "Active · Ending soon";
}

function buildTooltip(active, endTimeMs, nowMs, otherCount) {
    var count = typeof otherCount === "number" && otherCount > 0 ? Math.floor(otherCount) : 0;
    if (!active) {
        if (count > 0) {
            return "Keep Awake — Off (" + count + (count === 1 ? " app active)" : " apps active)");
        }
        return "Keep Awake — Off";
    }
    if (typeof endTimeMs !== "number" || endTimeMs <= 0) {
        return "Keep Awake — Active (Indefinitely)";
    }
    var rem = formatRemainingLong(endTimeMs - nowMs);
    return rem.length > 0 ? ("Keep Awake — Active (" + rem + ")") : "Keep Awake — Active";
}

function filterOtherInhibitions(requestedList, ownReasonPrefix) {
    var result = [];
    if (!requestedList || typeof requestedList.length !== "number") {
        return result;
    }
    var prefix = typeof ownReasonPrefix === "string" && ownReasonPrefix.length > 0
        ? ownReasonPrefix
        : "Keep Awake";
    for (var i = 0; i < requestedList.length; i++) {
        var entry = requestedList[i];
        if (!entry) {
            continue;
        }
        if (entry.active === false || entry.allowed === false) {
            continue;
        }
        var appName = entry.appName ? String(entry.appName).trim() : "";
        if (appName.length === 0) {
            continue;
        }
        var reason = entry.reason ? String(entry.reason).trim() : "";
        if (reason.indexOf(prefix) === 0) {
            continue;
        }
        var pretty = entry.prettyName ? String(entry.prettyName).trim() : "";
        result.push({
            appName: appName,
            displayName: pretty.length > 0 ? pretty : appName,
            reason: reason
        });
    }
    return result;
}

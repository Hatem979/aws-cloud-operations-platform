"use strict";

async function getJson(path) {
  const response = await fetch(path, { headers: { Accept: "application/json" } });
  return response.json();
}

function setStatus(labelId, indicatorId, value, healthy) {
  document.getElementById(labelId).textContent = value;
  document.getElementById(indicatorId).className = `indicator ${healthy ? "ok" : "bad"}`;
}

function setMetric(name, value, freeText) {
  const safeValue = Number.isFinite(value) ? Math.max(0, Math.min(100, value)) : null;
  document.getElementById(`${name}-value`).textContent = safeValue === null ? "Unavailable" : `${safeValue.toFixed(1)}%`;
  document.getElementById(`${name}-bar`).style.width = `${safeValue || 0}%`;
  const freeElement = document.getElementById(`${name}-free`);
  if (freeElement) freeElement.textContent = freeText || "";
}

async function refreshDashboard() {
  try {
    const health = await getJson("/health");
    setStatus("app-status", "app-indicator", health.status, health.status === "healthy");
  } catch (_) {
    setStatus("app-status", "app-indicator", "Unavailable", false);
  }
  try {
    const database = await getJson("/api/database");
    setStatus("db-status", "db-indicator", database.status, database.status === "connected");
    document.getElementById("db-latency").textContent = database.response_time_ms === undefined ? "Connectivity check" : `${database.response_time_ms} ms response time`;
  } catch (_) {
    setStatus("db-status", "db-indicator", "Unavailable", false);
  }
  try {
    const [instance, system] = await Promise.all([getJson("/api/instance"), getJson("/api/system")]);
    document.getElementById("instance-state").textContent = instance.status;
    for (const [key, elementId] of [["instance_id", "instance-id"], ["availability_zone", "availability-zone"], ["private_ip", "private-ip"], ["instance_type", "instance-type"]]) {
      document.getElementById(elementId).textContent = instance[key] || "Unavailable";
    }
    setMetric("cpu", system.cpu_percent);
    setMetric("memory", system.memory_percent, system.memory_available_bytes === undefined ? "" : `${(system.memory_available_bytes / 1073741824).toFixed(2)} GiB available`);
    setMetric("disk", system.disk_percent, system.disk_free_bytes === undefined ? "" : `${(system.disk_free_bytes / 1073741824).toFixed(2)} GiB free`);
  } catch (_) {
    document.getElementById("instance-state").textContent = "Partially unavailable";
  }
}

refreshDashboard();
window.setInterval(refreshDashboard, 15000);

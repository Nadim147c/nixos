"""Idempotent wiring of the *arr stack through the apps' own APIs."""

import json
import os
import sys
import time
import urllib.request
from pathlib import Path

CONFIG = json.loads(Path(sys.argv[1]).read_text())


def key(app):
    return os.environ[f"{app.upper()}__AUTH__APIKEY"].strip()


def api(app, path, body=None, method=None):
    version = "v1" if app == "prowlarr" else "v3"
    request = urllib.request.Request(
        f"{CONFIG[app]['url']}/api/{version}/{path}",
        data=None if body is None else json.dumps(body).encode(),
        headers={"X-Api-Key": key(app), "Content-Type": "application/json"},
        method=method,
    )
    try:
        with urllib.request.urlopen(request, timeout=60) as response:
            return json.loads(response.read() or "null")
    except urllib.error.HTTPError as error:
        raise RuntimeError(
            f"{app} {path}: {error.code} {error.read().decode()}"
        ) from error


def wait_for(app):
    for _ in range(90):
        try:
            return api(app, "system/status")
        except (OSError, RuntimeError):
            time.sleep(2)
    sys.exit(f"{app} did not come up")


def upsert(app, resource, name, implementation, settings, **extra):
    """Create or update a provider (download client, application) by name."""
    existing = next((x for x in api(app, resource) if x["name"] == name), None)
    item = existing or next(
        x
        for x in api(app, f"{resource}/schema")
        if x["implementation"] == implementation
    )
    item.update(name=name, **extra)
    for field in item["fields"]:
        if field["name"] in settings:
            field["value"] = settings[field["name"]]
    if existing:
        api(app, f"{resource}/{existing['id']}", item, "PUT")
    else:
        api(app, resource, item)
    print(f"{app}: {name} configured")


for app in ("sonarr", "radarr", "prowlarr"):
    wait_for(app)

flaresolverr_url = CONFIG.get("flaresolverrUrl")
if flaresolverr_url:
    proxy_extra = {}
    if CONFIG.get("flaresolverrTimeout") is not None:
        proxy_settings = {
            "host": flaresolverr_url,
            "requestTimeout": CONFIG["flaresolverrTimeout"],
        }
    else:
        proxy_settings = {"host": flaresolverr_url}
    upsert(
        "prowlarr",
        "indexerproxy",
        "FlareSolverr",
        "FlareSolverr",
        proxy_settings,
        **proxy_extra,
    )

for app, category_field, category in (
    ("sonarr", "tvCategory", "tv-sonarr"),
    ("radarr", "movieCategory", "radarr"),
):
    folder = CONFIG[app]["rootFolder"]
    if folder not in [x["path"].rstrip("/") for x in api(app, "rootfolder")]:
        api(app, "rootfolder", {"path": folder})

    # no credentials: qBittorrent skips auth for localhost (LocalHostAuth = false)
    upsert(
        app,
        "downloadclient",
        "qBittorrent",
        "QBittorrent",
        {
            "host": "127.0.0.1",
            "port": CONFIG["qbittorrentPort"],
            category_field: category,
        },
        enable=True,
    )

    upsert(
        "prowlarr",
        "applications",
        app.title(),
        app.title(),
        {
            "prowlarrUrl": CONFIG["prowlarr"]["url"],
            "baseUrl": CONFIG[app]["url"],
            "apiKey": key(app),
        },
        syncLevel="fullSync",
    )

failed = []
if CONFIG["indexers"]:
    present = {x["definitionName"] for x in api("prowlarr", "indexer")}
    schemas = {x["definitionName"]: x for x in api("prowlarr", "indexer/schema")}
    for name in CONFIG["indexers"]:
        if name in present:
            continue
        try:
            api(
                "prowlarr",
                "indexer",
                {**schemas[name], "enable": True, "appProfileId": 1},
            )
            print(f"prowlarr: indexer {name} added")
        except (KeyError, RuntimeError) as error:
            failed.append(f"{name}: {error}")

if failed:
    sys.exit("indexers failed:\n" + "\n".join(failed))

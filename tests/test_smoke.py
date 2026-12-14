"""Offline smoke tests for service-contextforge.

Runs without Docker, a hub, or (for the static checks) any third-party
package:  python3 -m pytest tests/test_smoke.py -q

The Flask endpoint tests are skipped automatically when flask is not
installed (contextforge-server.py imports it).
"""

import importlib.util
import importlib.machinery
import json
import re
from pathlib import Path

import pytest

ROOT = Path(__file__).resolve().parent.parent

JSON_FILES = [
    "service.definition.json",
    "service.json",
    "service.policy.json",
    "deployment.policy.json",
    "node.policy.json",
    "pattern.json",
]


def test_root_json_files_parse():
    for name in JSON_FILES:
        json.loads((ROOT / name).read_text())


def test_server_source_compiles():
    source = (ROOT / "contextforge-server.py").read_text()
    compile(source, "contextforge-server.py", "exec")


def test_makefile_has_no_duplicate_targets():
    targets = re.findall(r"^([A-Za-z0-9_.-]+):(?![=])", (ROOT / "Makefile").read_text(), re.M)
    dupes = sorted({t for t in targets if targets.count(t) > 1})
    assert not dupes, f"duplicate Makefile targets: {dupes}"


def test_service_definition_port_and_secrets():
    definition = json.loads((ROOT / "service.definition.json").read_text())
    inputs = {i["name"]: i["defaultValue"] for i in definition["userInput"]}
    assert inputs["PORT"] == "4444"
    service = next(iter(definition["deployment"]["services"].values()))
    host_port, container_port = service["ports"][0]["HostPort"].split("/")[0].split(":")
    assert host_port == container_port == inputs["PORT"]
    assert set(definition["secrets"]) == {
        "BASIC_AUTH_PASSWORD",
        "JWT_SECRET_KEY",
        "AUTH_ENCRYPTION_SECRET",
    }


@pytest.fixture(scope="module")
def client():
    pytest.importorskip("flask")
    loader = importlib.machinery.SourceFileLoader(
        "contextforge_server", str(ROOT / "contextforge-server.py")
    )
    spec = importlib.util.spec_from_loader("contextforge_server", loader)
    module = importlib.util.module_from_spec(spec)
    loader.exec_module(module)
    module.app.config["TESTING"] = True
    return module.app.test_client()


def test_index_endpoint(client):
    resp = client.get("/")
    assert resp.status_code == 200
    assert resp.get_json()["service"] == "ContextForge MCP Server"


def test_health_endpoint(client):
    resp = client.get("/health")
    assert resp.status_code == 200
    assert resp.get_json()["status"] == "healthy"


def test_tools_endpoint(client):
    resp = client.get("/api/v1/tools")
    assert resp.status_code == 200
    names = {tool["name"] for tool in resp.get_json()["tools"]}
    assert {"context_manager", "data_connector"} == names


def test_context_post_echoes_data(client):
    resp = client.post("/api/v1/context", json={"key": "value"})
    assert resp.status_code == 200
    assert resp.get_json()["data"] == {"key": "value"}

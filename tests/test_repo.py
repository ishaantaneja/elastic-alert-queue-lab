"""Offline checks for elastic-alert-queue-lab. Standard library plus PyYAML if present."""
import csv
import email
import email.policy
import json
import pathlib
import re
import unittest
import xml.dom.minidom

ROOT = pathlib.Path(__file__).resolve().parents[1]
RULES = ROOT / "detections" / "lab-rules.ndjson"
TEXT_SUFFIXES = {".md", ".yml", ".yaml", ".json", ".ndjson", ".ps1", ".xml", ".csv", ".eml", ".py", ".example", ""}

EXPECTED_RULES = {
    "T1110.001": ("threshold", "TA0006", "T1110"),
    "T1059.001": ("query", "TA0002", "T1059"),
    "T1547.001": ("query", "TA0003", "T1547"),
    "T1053.005": ("query", "TA0003", "T1053"),
    "T1087.001": ("query", "TA0007", "T1087"),
}

EXPECTED_ATOMICS = {
    "T1110.001": ("1", "09480053-2f98-4854-be6e-71ae5f672224"),
    "T1059.001": ("15", "86a43bad-12e3-4e85-b97c-4d5cf25b95c3"),
    "T1547.001": ("1", "e55be3fd-3521-4610-9d1a-e210e42dcf05"),
    "T1053.005": ("2", "42f53695-ad4a-4546-abb6-7d837f644a71"),
    "T1087.001": ("8", "80887bec-5a9b-4efc-a81d-f83eb2eb32ab"),
}


def repo_files():
    for p in ROOT.rglob("*"):
        if p.is_file() and ".git" not in p.parts and "__pycache__" not in p.parts:
            yield p


def load_rules():
    return [json.loads(line) for line in RULES.read_text().splitlines() if line.strip()]


class TestText(unittest.TestCase):
    def test_no_long_dashes(self):
        for p in repo_files():
            if p.suffix in TEXT_SUFFIXES:
                text = p.read_text(encoding="utf-8")
                self.assertNotIn("\u2014", text, p)
                self.assertNotIn("\u2013", text, p)

    def test_no_secret_looking_values(self):
        pattern = re.compile(r"(AKIA[0-9A-Z]{16}|gh[pousr]_[A-Za-z0-9]{30,}|-----BEGIN [A-Z ]*PRIVATE KEY-----|AAEAAWVsYXN0aWMv)")
        for p in repo_files():
            if p.suffix in TEXT_SUFFIXES and p != pathlib.Path(__file__).resolve():
                self.assertIsNone(pattern.search(p.read_text(encoding="utf-8")), p)

    def test_env_example_has_only_placeholders(self):
        env = (ROOT / "elastic" / ".env.example").read_text()
        for line in env.splitlines():
            if "=" in line and not line.startswith("#"):
                key, value = line.split("=", 1)
                if any(w in key for w in ("PASSWORD", "KEY", "TOKEN")):
                    self.assertTrue(value.startswith(("change-me", "paste-")), key)

    def test_env_is_gitignored(self):
        self.assertIn(".env", (ROOT / ".gitignore").read_text().splitlines())


class TestRules(unittest.TestCase):
    def test_five_rules_valid_shape(self):
        rules = load_rules()
        self.assertEqual(len(rules), 5)
        ids = set()
        for r in rules:
            for key in ("rule_id", "name", "description", "type", "language", "query", "index",
                        "risk_score", "severity", "threat", "from", "interval"):
                self.assertIn(key, r, r.get("name"))
            self.assertEqual(r["language"], "kuery")
            self.assertIn(r["severity"], {"low", "medium", "high", "critical"})
            self.assertTrue(0 <= r["risk_score"] <= 100)
            self.assertFalse(r["enabled"])
            ids.add(r["rule_id"])
        self.assertEqual(len(ids), 5)

    def test_attack_mapping(self):
        found = {}
        for r in load_rules():
            t = r["threat"][0]
            self.assertEqual(t["framework"], "MITRE ATT&CK")
            sub = t["technique"][0]["subtechnique"][0]["id"]
            found[sub] = (r["type"], t["tactic"]["id"], t["technique"][0]["id"])
        self.assertEqual(found, EXPECTED_RULES)

    def test_threshold_rule(self):
        r = [x for x in load_rules() if x["type"] == "threshold"][0]
        self.assertEqual(r["threshold"]["value"], 5)
        self.assertEqual(r["threshold"]["field"], ["host.name", "user.name"])

    def test_queries_balanced(self):
        for r in load_rules():
            q = r["query"]
            self.assertEqual(q.count("("), q.count(")"), r["name"])
            self.assertEqual(q.count('"') % 2, 0, r["name"])


class TestScenarios(unittest.TestCase):
    def test_scenarios_match_atomics_and_rules(self):
        table = (ROOT / "scenarios" / "README.md").read_text()
        run = (ROOT / "RUN.md").read_text()
        for tech, (num, guid) in EXPECTED_ATOMICS.items():
            self.assertIn(guid, table)
            self.assertIn(f"Invoke-AtomicTest {tech} -TestNumbers {num}", table)
            self.assertIn(f"Invoke-AtomicTest {tech} -TestNumbers {num}", run)
            files = list((ROOT / "scenarios").glob(f"*{tech}*.md"))
            self.assertEqual(len(files), 1, tech)
            body = files[0].read_text()
            for section in ("## Expected telemetry", "## Expected alert", "## Cleanup"):
                self.assertIn(section, body, files[0])
            self.assertIn(guid, body)


class TestConfigs(unittest.TestCase):
    def test_sysmon_xml(self):
        doc = xml.dom.minidom.parse(str(ROOT / "endpoint" / "sysmon-lab.xml"))
        self.assertEqual(doc.documentElement.tagName, "Sysmon")

    def test_compose_pinned_and_three_services(self):
        text = (ROOT / "elastic" / "docker-compose.yml").read_text()
        images = re.findall(r"image:\s*(\S+)", text)
        self.assertEqual(len(images), 3)
        for img in images:
            self.assertTrue(img.startswith("docker.elastic.co/"), img)
            self.assertTrue(img.endswith(":8.19.26"), img)
        try:
            import yaml
        except ImportError:
            self.skipTest("PyYAML not installed")
        data = yaml.safe_load(text)
        self.assertEqual(set(data["services"]), {"elasticsearch", "kibana", "fleet-server"})
        yaml.safe_load((ROOT / "elastic" / "kibana.yml").read_text())


class TestTemplates(unittest.TestCase):
    def test_field_csv_blank_values(self):
        with open(ROOT / "servicenow" / "security-ticket-fields.csv", newline="") as f:
            rows = list(csv.DictReader(f))
        self.assertGreater(len(rows), 10)
        for row in rows:
            self.assertEqual(row["value"], "", row["field_name"])

    def test_sla_labelled_sample(self):
        self.assertIn("SAMPLE", (ROOT / "servicenow" / "sla-sample.md").read_text())

    def test_playbook_sections(self):
        for name in ("brute-force", "encoded-powershell", "persistence", "phishing-report"):
            body = (ROOT / "playbooks" / f"{name}.md").read_text()
            for section in ("## Triage questions", "## Evidence to capture", "## Severity guide",
                            "## Close as false positive when", "## Escalate to L2 when"):
                self.assertIn(section, body, name)


class TestPhishingSamples(unittest.TestCase):
    def test_samples_are_labelled_and_reserved(self):
        files = sorted((ROOT / "phishing" / "samples").glob("*.eml"))
        self.assertEqual(len(files), 3)
        for p in files:
            raw = p.read_text()
            msg = email.message_from_string(raw, policy=email.policy.default)
            self.assertIn("SYNTHETIC", msg["X-Lab-Sample"])
            self.assertTrue(msg["Subject"].startswith("[LAB SAMPLE]"))
            self.assertNotIn("http://", raw)
            self.assertNotIn("https://", raw)
            for domain in re.findall(r"@([A-Za-z0-9.-]+)", raw):
                self.assertRegex(domain.lower(), r"(^|\.)example\.(com|net)$", p.name)
            for ip in re.findall(r"\b\d{1,3}\.\d{1,3}\.\d{1,3}\.\d{1,3}\b", raw):
                self.assertTrue(ip.startswith(("192.0.2.", "198.51.100.", "203.0.113.")), ip)


if __name__ == "__main__":
    unittest.main()

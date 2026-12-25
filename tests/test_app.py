import unittest

from src.vulnerable_app import app


class AppSecurityTests(unittest.TestCase):
    def setUp(self):
        self.client = app.test_client()

    def test_health(self):
        self.assertEqual(self.client.get("/health").json["mode"], "local-simulation")

    def test_user_lookup(self):
        self.assertEqual(self.client.get("/user?username=demo").json["username"], "demo")

    def test_sql_injection_is_not_a_query(self):
        res = self.client.get("/user", query_string={"username": "' OR 1=1 --"})
        self.assertEqual(res.status_code, 404)

    def test_loopback_simulation(self):
        self.assertEqual(self.client.get("/ping").json["mode"], "simulated")

    def test_ping_rejects_non_loopback_and_shell_input(self):
        for host in ("example.test", "localhost; echo fixture"):
            with self.subTest(host=host):
                self.assertEqual(self.client.get("/ping", query_string={"host": host}).status_code, 400)

    def test_greeting_is_not_evaluated_or_markup(self):
        res = self.client.get("/greet", query_string={"name": "{{ 6*7 }}<b>demo</b>"})
        self.assertIn(b"{{ 6*7 }}", res.data)
        self.assertIn(b"&lt;b&gt;", res.data)
        self.assertNotIn(b"<b>", res.data)

    def test_yaml_accepts_scalar_config(self):
        self.assertEqual(self.client.get("/load_config", query_string={"config": "mode: demo"}).json,
                         {"mode": "demo"})

    def test_yaml_rejects_objects_aliases_and_nested_values(self):
        for config in ("!!python/object:example.Test {}", "a: &a [*a]", "list: [one, two]"):
            with self.subTest(config=config):
                self.assertEqual(self.client.get("/load_config", query_string={"config": config}).status_code, 400)

    def test_file_allowlist(self):
        self.assertEqual(self.client.get("/read_file").status_code, 200)
        for file in ("../default.txt", "/etc/passwd"):
            self.assertEqual(self.client.get("/read_file", query_string={"file": file}).status_code, 404)


if __name__ == "__main__":
    unittest.main()

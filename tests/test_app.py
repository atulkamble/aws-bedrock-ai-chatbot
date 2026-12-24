"""Offline tests: mock Bedrock; never incur AWS charges."""
import unittest
from unittest.mock import patch
from app import app, normalize_messages

class AppTests(unittest.TestCase):
    def setUp(self):
        self.client = app.test_client()
    def test_health(self):
        self.assertEqual(self.client.get("/health").json["status"], "ok")
    def test_home(self):
        self.assertEqual(self.client.get("/").status_code, 200)
    def test_invalid_input(self):
        self.assertEqual(self.client.post("/chat", json={"messages":[]}).status_code, 400)
        self.assertEqual(self.client.post("/chat", json={"messages":[{"role":"assistant","text":"hi"}]}).status_code, 400)
    def test_validation(self):
        with self.assertRaises(ValueError):
            normalize_messages([{"role":"user","text":" " }])
    @patch("app.bedrock.converse")
    def test_chat_success(self, mock_converse):
        mock_converse.return_value = {
            "output":{"message":{"content":[{"text":"A virtual network in AWS."}]}},
            "usage":{"totalTokens":12}, "stopReason":"end_turn"
        }
        r = self.client.post("/chat", json={"messages":[{"role":"user","text":"What is VPC?"}]})
        self.assertEqual(r.status_code, 200)
        self.assertIn("virtual network", r.json["response"])
        self.assertEqual(mock_converse.call_args.kwargs["inferenceConfig"]["maxTokens"], 512)

if __name__ == "__main__":
    unittest.main()

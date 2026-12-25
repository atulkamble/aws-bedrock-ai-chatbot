"""Offline tests: mock Bedrock; never incur AWS charges."""
import unittest
from unittest.mock import patch
from botocore.exceptions import ClientError

# Mock client creation before importing the application, avoiding credential lookup.
with patch("boto3.client"):
    from app import app, normalize_messages, MAX_OUTPUT_TOKENS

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
        self.assertEqual(mock_converse.call_args.kwargs["inferenceConfig"]["maxTokens"], MAX_OUTPUT_TOKENS)

    def test_oversized_request(self):
        r = self.client.post("/chat", data="x" * (128 * 1024 + 1), content_type="application/json")
        self.assertEqual(r.status_code, 413)

    @patch("app.bedrock.converse")
    def test_aws_failure(self, mock_converse):
        mock_converse.side_effect = ClientError({"Error": {"Code": "AccessDeniedException", "Message": "denied"}}, "Converse")
        r = self.client.post("/chat", json={"messages": [{"role": "user", "text": "Hello"}]})
        self.assertEqual(r.status_code, 502)
        self.assertNotIn("denied", r.json["error"])

if __name__ == "__main__":
    unittest.main()

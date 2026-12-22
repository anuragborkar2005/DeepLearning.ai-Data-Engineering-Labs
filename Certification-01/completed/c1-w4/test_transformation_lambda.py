import base64
import json
import os
import sys
import unittest
from unittest.mock import MagicMock, patch

sys.path.insert(
    0,
    os.path.join(
        os.path.dirname(__file__),
        "terraform",
        "assets",
        "transformation_lambda",
    ),
)

os.environ.setdefault("URL_LAMBDA_INFERENCE", "https://example.invalid")
os.environ.setdefault("ITEM_LIMIT", "3")

sys.modules.setdefault("urllib3", MagicMock())

import main as lambda_main  # noqa: E402


class TestTransformationLambda(unittest.TestCase):
    @patch("main.urllib3.PoolManager")
    def test_lambda_handler_serializes_base64_str(self, mock_pool_cls):
        mock_http = MagicMock()
        mock_pool_cls.return_value = mock_http

        def fake_request(method, url, **kwargs):
            resp = MagicMock()
            if "user_embeddings" in url:
                resp.data = json.dumps([[0.1, 0.2]]).encode("utf-8")
            elif "items_from_user" in url:
                resp.data = json.dumps([{"product_code": "S10_1678"}]).encode("utf-8")
            else:
                resp.data = json.dumps([{"product_code": "S12_1099"}]).encode("utf-8")
            return resp

        mock_http.request.side_effect = fake_request

        sample_payload = {
            "city": "NYC",
            "country": "USA",
            "credit_limit": 50000,
            "browse_history": [{"product_code": "S10_1678"}],
        }
        event = {
            "records": [
                {
                    "recordId": "rec-1",
                    "data": base64.b64encode(
                        json.dumps(sample_payload).encode("utf-8")
                    ).decode("utf-8"),
                }
            ]
        }

        result = lambda_main.lambda_handler(event, None)
        # Verify JSON serialization succeeds (would fail if data were bytes)
        serialized = json.dumps(result)
        self.assertIn("rec-1", serialized)
        decoded = json.loads(
            base64.b64decode(result["records"][0]["data"]).decode("utf-8")
        )
        self.assertIn("recommended_items", decoded)
        self.assertEqual(decoded["similar_items"]["product_code"], "S10_1678")


if __name__ == "__main__":
    unittest.main()

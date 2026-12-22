import os
import sys
import unittest
from unittest.mock import MagicMock

sys.path.insert(0, os.path.join(os.path.dirname(__file__), "src"))
mock_requests = MagicMock()
sys.modules.setdefault("requests", mock_requests)

import endpoint  # noqa: E402


class TestOpenLibraryEndpoints(unittest.TestCase):
    def test_get_authors_paginates_works(self):
        details_resp = MagicMock()
        details_resp.json.return_value = {"name": "Test Author", "key": "/authors/OL1A"}

        works_page1 = MagicMock()
        works_page1.json.return_value = {"entries": [{"title": "Book 1"}, {"title": "Book 2"}]}

        works_page2 = MagicMock()
        works_page2.json.return_value = {"entries": []}

        endpoint.requests.get.side_effect = [details_resp, works_page1, works_page2]

        result = endpoint.get_authors(
            base_url="https://openlibrary.org",
            author_key="/authors/OL1A",
            offset=0,
            limit=2,
        )

        self.assertEqual(result["details"]["name"], "Test Author")
        self.assertEqual(len(result["works"]), 2)
        self.assertEqual(
            endpoint.requests.get.call_args_list[0].kwargs["url"],
            "https://openlibrary.org/authors/OL1A.json",
        )
        self.assertEqual(
            endpoint.requests.get.call_args_list[1].kwargs["url"],
            "https://openlibrary.org/authors/OL1A/works.json?offset=0&limit=2",
        )


if __name__ == "__main__":
    unittest.main()

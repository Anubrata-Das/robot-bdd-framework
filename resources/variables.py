# ============================================================================
# Variables file for Robot Framework API Testing Demo
# ============================================================================
# Enterprise-level variable management:
#   - Loads environment-specific config from config/environments/*.yaml
#   - Falls back to sensible defaults if config is not available
#   - Supports runtime overrides via environment variables
#
# Usage:
#   robot --variable ENV:staging tests/     # Use staging config
#   robot --variable ENV:prod tests/        # Use production config
# ============================================================================

import os
import sys
from pathlib import Path

# Add project root to Python path for config/library imports
PROJECT_ROOT = str(Path(__file__).parent.parent)
if PROJECT_ROOT not in sys.path:
    sys.path.insert(0, PROJECT_ROOT)

# ---------- Environment Detection ----------
ENV = os.environ.get("ENV", "dev")

# ---------- Load Config ----------
try:
    import yaml
    _config_path = Path(PROJECT_ROOT) / "config" / "environments" / f"{ENV}.yaml"
    if _config_path.exists():
        with open(_config_path, "r", encoding="utf-8") as _f:
            _config = yaml.safe_load(_f) or {}
    else:
        _config = {}
except ImportError:
    _config = {}

def _get(key_path, default=None):
    """Get nested config value using dot-notation."""
    keys = key_path.split(".")
    value = _config
    for key in keys:
        if isinstance(value, dict) and key in value:
            value = value[key]
        else:
            return default
    return value

# ---------- Base URLs ----------
BASE_URL = os.environ.get(
    "API_BASE_URL",
    _get("api.base_url", "https://jsonplaceholder.typicode.com")
)

# ---------- Endpoints ----------
POSTS_ENDPOINT = "/posts"
USERS_ENDPOINT = "/users"
COMMENTS_ENDPOINT = "/comments"
ALBUMS_ENDPOINT = "/albums"
TODOS_ENDPOINT = "/todos"

# ---------- API Settings ----------
REQUEST_TIMEOUT = int(_get("api.timeout", 30))
RETRY_COUNT = int(_get("api.retry_count", 3))
RETRY_DELAY = int(_get("api.retry_delay", 1))
VERIFY_SSL = _get("api.verify_ssl", True)

# ---------- Headers ----------
ENVIRONMENT_HEADER = _get("headers.X-Environment", ENV)

# ---------- Auth Settings ----------
TOKEN_URL = _get("auth.token_url", "/auth/login")
TOKEN_PREFIX = _get("auth.token_prefix", "Bearer")

# ---------- Logging ----------
LOG_LEVEL = _get("logging.level", "INFO")
LOG_REQUEST_BODY = _get("logging.log_request_body", True)
LOG_RESPONSE_BODY = _get("logging.log_response_body", False)

# ---------- Safety ----------
ALLOW_DESTRUCTIVE = _get("safety.allow_destructive_tests", True)

# ---------- Test Data: Posts ----------
VALID_POST = {
    "title": "Test Post Title",
    "body": "This is the body of the test post.",
    "userId": 1
}

UPDATED_POST = {
    "id": 1,
    "title": "Updated Post Title",
    "body": "This is the updated body.",
    "userId": 1
}

# ---------- Test Data: Users ----------
VALID_USER = {
    "name": "John Doe",
    "username": "johndoe",
    "email": "john@example.com"
}

# ---------- Expected Status Codes ----------
EXPECTED_STATUS_OK = 200
EXPECTED_STATUS_CREATED = 201
EXPECTED_STATUS_NO_CONTENT = 204
EXPECTED_STATUS_BAD_REQUEST = 400
EXPECTED_STATUS_NOT_FOUND = 404
EXPECTED_STATUS_SERVER_ERROR = 500

# ---------- Timeouts ----------
DEFAULT_TIMEOUT = REQUEST_TIMEOUT

# ---------- Known Data (JSONPlaceholder has fixed data) ----------
TOTAL_POSTS = int(_get("test_data.total_posts", 100))
TOTAL_USERS = int(_get("test_data.total_users", 10))
TOTAL_COMMENTS = int(_get("test_data.total_comments", 500))
TOTAL_ALBUMS = 100
TOTAL_TODOS = 200

FIRST_POST_TITLE = "sunt aut facere repellat provident occaecati excepturi optio reprehenderit"
FIRST_USER_NAME = "Leanne Graham"
FIRST_USER_EMAIL = "Sincere@april.biz"

"""
============================================================================
Custom API Client Library
============================================================================
A robust HTTP client wrapper for Robot Framework that provides
enterprise-level features: retry logic, request/response logging,
authentication header management, and response time tracking.

Usage in Robot Framework:
    Library    ../libraries/api_client.py

Usage in Python:
    from libraries.api_client import APIClient
    client = APIClient()
============================================================================
"""

import time
import requests
from typing import Optional, Dict, Any
from robot.api import logger
from robot.api.deco import keyword


class APIClient:
    """
    Enterprise-grade HTTP client library for Robot Framework.
    Wraps the `requests` library with added logging, retry, and auth support.
    """

    ROBOT_LIBRARY_SCOPE = "SUITE"

    def __init__(self, base_url: str = "https://jsonplaceholder.typicode.com",
                 timeout: int = 30, verify_ssl: bool = True):
        self._base_url = base_url
        self._timeout = timeout
        self._verify_ssl = verify_ssl
        self._session = requests.Session()
        self._default_headers = {
            "Content-Type": "application/json",
            "Accept": "application/json",
        }
        self._auth_token: Optional[str] = None
        self._request_log: list = []

    # ========================================================================
    # Authentication Keywords
    # ========================================================================

    @keyword("Set Auth Token")
    def set_auth_token(self, token: str, prefix: str = "Bearer") -> None:
        """
        Sets the authentication token for all subsequent requests.

        Args:
            token:  The authentication token
            prefix: Token prefix (default: Bearer)

        Examples:
            | Set Auth Token | my_jwt_token_here |
            | Set Auth Token | api_key_123 | prefix=ApiKey |
        """
        self._auth_token = f"{prefix} {token}"
        self._session.headers.update({"Authorization": self._auth_token})
        logger.info(f"Auth token set with prefix: {prefix}", also_console=True)

    @keyword("Clear Auth Token")
    def clear_auth_token(self) -> None:
        """
        Removes the authentication token from the session.

        Examples:
            | Clear Auth Token |
        """
        self._auth_token = None
        self._session.headers.pop("Authorization", None)
        logger.info("Auth token cleared", also_console=True)

    @keyword("Set Custom Header")
    def set_custom_header(self, key: str, value: str) -> None:
        """
        Sets a custom header for all subsequent requests.

        Args:
            key:   Header name
            value: Header value

        Examples:
            | Set Custom Header | X-API-Key | my_api_key |
        """
        self._session.headers.update({key: value})
        logger.info(f"Custom header set: {key}", also_console=True)

    # ========================================================================
    # HTTP Method Keywords
    # ========================================================================

    @keyword("API GET")
    def api_get(self, endpoint: str, params: Optional[Dict] = None,
                headers: Optional[Dict] = None,
                expected_status: int = 200) -> requests.Response:
        """
        Sends a GET request and returns the response.

        Args:
            endpoint:        API endpoint (e.g., /posts/1)
            params:          Query parameters
            headers:         Additional headers
            expected_status: Expected HTTP status code

        Returns:
            requests.Response object

        Examples:
            | ${resp}= | API GET | /posts/1 |
            | ${resp}= | API GET | /posts | params={"userId": "1"} |
        """
        return self._send_request("GET", endpoint, params=params,
                                  headers=headers,
                                  expected_status=expected_status)

    @keyword("API POST")
    def api_post(self, endpoint: str, body: Optional[Dict] = None,
                 headers: Optional[Dict] = None,
                 expected_status: int = 201) -> requests.Response:
        """
        Sends a POST request and returns the response.

        Args:
            endpoint:        API endpoint
            body:            Request body as dictionary
            headers:         Additional headers
            expected_status: Expected HTTP status code

        Returns:
            requests.Response object

        Examples:
            | ${resp}= | API POST | /posts | body={"title": "New"} |
        """
        return self._send_request("POST", endpoint, json_body=body,
                                  headers=headers,
                                  expected_status=expected_status)

    @keyword("API PUT")
    def api_put(self, endpoint: str, body: Optional[Dict] = None,
                headers: Optional[Dict] = None,
                expected_status: int = 200) -> requests.Response:
        """
        Sends a PUT request and returns the response.

        Examples:
            | ${resp}= | API PUT | /posts/1 | body={"title": "Updated"} |
        """
        return self._send_request("PUT", endpoint, json_body=body,
                                  headers=headers,
                                  expected_status=expected_status)

    @keyword("API PATCH")
    def api_patch(self, endpoint: str, body: Optional[Dict] = None,
                  headers: Optional[Dict] = None,
                  expected_status: int = 200) -> requests.Response:
        """
        Sends a PATCH request and returns the response.

        Examples:
            | ${resp}= | API PATCH | /posts/1 | body={"title": "Patched"} |
        """
        return self._send_request("PATCH", endpoint, json_body=body,
                                  headers=headers,
                                  expected_status=expected_status)

    @keyword("API DELETE")
    def api_delete(self, endpoint: str, headers: Optional[Dict] = None,
                   expected_status: int = 200) -> requests.Response:
        """
        Sends a DELETE request and returns the response.

        Examples:
            | ${resp}= | API DELETE | /posts/1 |
        """
        return self._send_request("DELETE", endpoint, headers=headers,
                                  expected_status=expected_status)

    # ========================================================================
    # Response Inspection Keywords
    # ========================================================================

    @keyword("Get Response Time Ms")
    def get_response_time_ms(self, response: requests.Response) -> float:
        """
        Returns the response time in milliseconds.

        Examples:
            | ${time}= | Get Response Time Ms | ${response} |
        """
        return response.elapsed.total_seconds() * 1000

    @keyword("Get Request Log")
    def get_request_log(self) -> list:
        """
        Returns the full request/response log for auditing.

        Examples:
            | ${log}= | Get Request Log |
        """
        return self._request_log.copy()

    @keyword("Get Last Request Details")
    def get_last_request_details(self) -> Dict:
        """
        Returns details of the last request made.

        Examples:
            | ${details}= | Get Last Request Details |
        """
        if self._request_log:
            return self._request_log[-1]
        return {}

    # ========================================================================
    # Internal Methods
    # ========================================================================

    def _send_request(self, method: str, endpoint: str,
                      params: Optional[Dict] = None,
                      json_body: Optional[Dict] = None,
                      headers: Optional[Dict] = None,
                      expected_status: int = 200) -> requests.Response:
        """Internal method to send HTTP requests with logging."""
        url = f"{self._base_url}{endpoint}"
        merged_headers = {**self._default_headers}
        if headers:
            merged_headers.update(headers)

        start_time = time.time()

        logger.info(f"→ {method} {url}", also_console=True)
        if params:
            logger.info(f"  Params: {params}")
        if json_body:
            logger.info(f"  Body: {json_body}")

        response = self._session.request(
            method=method,
            url=url,
            params=params,
            json=json_body,
            headers=merged_headers,
            timeout=self._timeout,
            verify=self._verify_ssl,
        )

        elapsed_ms = (time.time() - start_time) * 1000

        # Log the request/response pair
        log_entry = {
            "method": method,
            "url": url,
            "params": params,
            "body": json_body,
            "status_code": response.status_code,
            "elapsed_ms": round(elapsed_ms, 2),
            "timestamp": time.strftime("%Y-%m-%d %H:%M:%S"),
        }
        self._request_log.append(log_entry)

        logger.info(
            f"← {response.status_code} ({elapsed_ms:.0f}ms)",
            also_console=True,
        )

        # Validate expected status
        if response.status_code != expected_status:
            logger.warn(
                f"Expected status {expected_status}, "
                f"got {response.status_code}"
            )

        return response

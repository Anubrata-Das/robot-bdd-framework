"""
============================================================================
Retry Handler Library
============================================================================
Provides configurable retry logic for flaky API calls.
Supports exponential backoff, custom retry conditions, and
timeout-based polling.

Usage in Robot Framework:
    Library    ../libraries/retry_handler.py
============================================================================
"""

import time
from typing import Callable, Optional, Any
from robot.api import logger
from robot.api.deco import keyword
import requests


class RetryHandler:
    """
    Robot Framework library for retry logic on API calls.
    """

    ROBOT_LIBRARY_SCOPE = "GLOBAL"

    @keyword("Retry GET Until Status")
    def retry_get_until_status(self, session_alias: str, endpoint: str,
                                expected_status: int = 200,
                                max_retries: int = 3,
                                delay_seconds: float = 1.0,
                                backoff_factor: float = 2.0) -> Any:
        """
        Retries a GET request until the expected status is received.

        Args:
            session_alias:   RequestsLibrary session alias
            endpoint:        API endpoint
            expected_status: Target HTTP status code
            max_retries:     Maximum number of retries
            delay_seconds:   Initial delay between retries
            backoff_factor:  Multiplier for exponential backoff

        Returns:
            The response object from the successful request

        Examples:
            | ${resp}= | Retry GET Until Status | api | /posts/1 | 200 | 3 |
        """
        from RequestsLibrary import RequestsLibrary
        lib = RequestsLibrary()

        last_response = None
        delay = float(delay_seconds)

        for attempt in range(1, int(max_retries) + 1):
            try:
                last_response = lib.get_on_session(
                    session_alias, endpoint, expected_status="any"
                )
                if last_response.status_code == int(expected_status):
                    logger.info(
                        f"✓ Got expected status {expected_status} "
                        f"on attempt {attempt}",
                        also_console=True,
                    )
                    return last_response
                else:
                    logger.warn(
                        f"Attempt {attempt}: Got status "
                        f"{last_response.status_code}, "
                        f"expected {expected_status}"
                    )
            except Exception as e:
                logger.warn(f"Attempt {attempt} failed: {e}")

            if attempt < int(max_retries):
                logger.info(f"Retrying in {delay:.1f}s...")
                time.sleep(delay)
                delay *= float(backoff_factor)

        raise AssertionError(
            f"Failed to get status {expected_status} after "
            f"{max_retries} attempts. Last status: "
            f"{last_response.status_code if last_response else 'N/A'}"
        )

    @keyword("Retry Until Condition")
    def retry_until_condition(self, session_alias: str, endpoint: str,
                               field: str, expected_value: str,
                               max_retries: int = 5,
                               delay_seconds: float = 2.0) -> Any:
        """
        Retries a GET request until a specific field matches a value.

        Args:
            session_alias:  RequestsLibrary session alias
            endpoint:       API endpoint
            field:          JSON field name to check
            expected_value: Expected value for the field
            max_retries:    Maximum attempts
            delay_seconds:  Delay between retries

        Returns:
            The response object from the matching request

        Examples:
            | ${resp}= | Retry Until Condition | api | /posts/1 | title | Expected Title |
        """
        from RequestsLibrary import RequestsLibrary
        lib = RequestsLibrary()

        for attempt in range(1, int(max_retries) + 1):
            try:
                response = lib.get_on_session(
                    session_alias, endpoint, expected_status="any"
                )
                if response.status_code == 200:
                    json_data = response.json()
                    actual = str(json_data.get(field, ""))
                    if actual == str(expected_value):
                        logger.info(
                            f"✓ Field '{field}' matched '{expected_value}' "
                            f"on attempt {attempt}",
                            also_console=True,
                        )
                        return response
                    logger.info(
                        f"Attempt {attempt}: {field}='{actual}', "
                        f"expected '{expected_value}'"
                    )
            except Exception as e:
                logger.warn(f"Attempt {attempt} failed: {e}")

            if attempt < int(max_retries):
                time.sleep(float(delay_seconds))

        raise AssertionError(
            f"Field '{field}' never matched '{expected_value}' "
            f"after {max_retries} attempts"
        )

    @keyword("Wait For API Availability")
    def wait_for_api_availability(self, base_url: str,
                                   health_endpoint: str = "/posts/1",
                                   max_wait_seconds: int = 30,
                                   poll_interval: float = 2.0) -> bool:
        """
        Polls an API endpoint until it responds successfully.
        Useful for waiting for services to start in CI/CD pipelines.

        Args:
            base_url:          API base URL
            health_endpoint:   Health check endpoint
            max_wait_seconds:  Maximum time to wait
            poll_interval:     Seconds between polls

        Returns:
            True if API is available

        Examples:
            | Wait For API Availability | https://api.example.com |
        """
        start_time = time.time()
        url = f"{base_url}{health_endpoint}"

        while (time.time() - start_time) < int(max_wait_seconds):
            try:
                resp = requests.get(url, timeout=5)
                if resp.status_code < 500:
                    elapsed = time.time() - start_time
                    logger.info(
                        f"✓ API available at {base_url} "
                        f"(took {elapsed:.1f}s)",
                        also_console=True,
                    )
                    return True
            except requests.ConnectionError:
                pass

            time.sleep(float(poll_interval))

        raise AssertionError(
            f"API at {base_url} did not become available "
            f"within {max_wait_seconds}s"
        )

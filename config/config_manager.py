"""
============================================================================
Configuration Manager
============================================================================
Enterprise-level config management for Robot Framework API tests.
Loads environment-specific YAML configurations and provides a unified
interface for accessing settings across the entire test suite.

Usage in Robot Framework:
    Library    ../config/config_manager.py    env=dev

Usage in Python:
    from config.config_manager import ConfigManager
    config = ConfigManager(env="dev")
    base_url = config.get("api.base_url")
============================================================================
"""

import os
import yaml
from pathlib import Path
from typing import Any, Optional
from robot.api import logger


class ConfigManager:
    """
    Centralized configuration manager that loads environment-specific
    YAML configs and exposes them as Robot Framework keywords.

    This class acts as both a Python utility and a Robot Framework library.
    """

    ROBOT_LIBRARY_SCOPE = "GLOBAL"
    ROBOT_LIBRARY_DOC_FORMAT = "TEXT"

    def __init__(self, env: str = "dev"):
        """
        Initialize the ConfigManager with the specified environment.

        Args:
            env: Environment name (dev, staging, prod, local).
                 Can also be set via the ENV environment variable.
        """
        self._env = os.environ.get("ENV", env).lower()
        self._config = {}
        self._config_dir = Path(__file__).parent / "environments"
        self._load_config()

    def _load_config(self) -> None:
        """Load the YAML config file for the current environment."""
        config_file = self._config_dir / f"{self._env}.yaml"

        if not config_file.exists():
            available = [f.stem for f in self._config_dir.glob("*.yaml")]
            raise FileNotFoundError(
                f"Config file not found for environment '{self._env}'. "
                f"Available environments: {available}"
            )

        with open(config_file, "r", encoding="utf-8") as f:
            self._config = yaml.safe_load(f) or {}

        logger.info(
            f"Loaded configuration for environment: {self._env}",
            also_console=True,
        )

    # ========================================================================
    # Core Config Access (Python & Robot Framework Keywords)
    # ========================================================================

    def get(self, key_path: str, default: Any = None) -> Any:
        """
        Get a configuration value using dot-notation path.

        Args:
            key_path: Dot-separated path (e.g., 'api.base_url')
            default:  Fallback value if key not found

        Returns:
            The configuration value, or the default.

        Examples:
            | ${url}=    | Get   | api.base_url |
            | ${timeout}= | Get  | api.timeout  | 30 |
        """
        keys = key_path.split(".")
        value = self._config
        for key in keys:
            if isinstance(value, dict) and key in value:
                value = value[key]
            else:
                return default
        return value

    def get_config(self, key_path: str, default: Any = None) -> Any:
        """
        Robot Framework keyword alias for `get`.

        Examples:
            | ${base_url}= | Get Config | api.base_url |
        """
        return self.get(key_path, default)

    def get_environment(self) -> str:
        """
        Returns the current environment name.

        Examples:
            | ${env}= | Get Environment |
        """
        return self._env

    def get_base_url(self) -> str:
        """
        Returns the API base URL for the current environment.

        Examples:
            | ${url}= | Get Base Url |
        """
        return self.get("api.base_url", "https://jsonplaceholder.typicode.com")

    def get_timeout(self) -> int:
        """
        Returns the request timeout for the current environment.

        Examples:
            | ${timeout}= | Get Timeout |
        """
        return self.get("api.timeout", 30)

    def get_headers(self) -> dict:
        """
        Returns the default request headers for the current environment.

        Examples:
            | ${headers}= | Get Headers |
        """
        return self.get("headers", {
            "Content-Type": "application/json",
            "Accept": "application/json",
        })

    def get_retry_count(self) -> int:
        """
        Returns the retry count for the current environment.

        Examples:
            | ${retries}= | Get Retry Count |
        """
        return self.get("api.retry_count", 3)

    def is_debug_mode(self) -> bool:
        """
        Returns whether debug mode is enabled.

        Examples:
            | ${debug}= | Is Debug Mode |
        """
        return self.get("debug", False)

    def is_destructive_allowed(self) -> bool:
        """
        Returns whether destructive tests (POST, PUT, DELETE) are allowed.

        Examples:
            | ${allowed}= | Is Destructive Allowed |
        """
        return self.get("safety.allow_destructive_tests", True)

    def get_log_level(self) -> str:
        """
        Returns the logging level for the current environment.

        Examples:
            | ${level}= | Get Log Level |
        """
        return self.get("logging.level", "INFO")

    def get_all_config(self) -> dict:
        """
        Returns the entire configuration dictionary.

        Examples:
            | ${config}= | Get All Config |
        """
        return self._config.copy()

    def log_config_summary(self) -> None:
        """
        Logs a summary of the current configuration to the console.

        Examples:
            | Log Config Summary |
        """
        summary = (
            f"\n{'=' * 60}\n"
            f"  CONFIGURATION SUMMARY\n"
            f"{'=' * 60}\n"
            f"  Environment : {self._env}\n"
            f"  Base URL    : {self.get_base_url()}\n"
            f"  Timeout     : {self.get_timeout()}s\n"
            f"  Retries     : {self.get_retry_count()}\n"
            f"  Debug Mode  : {self.is_debug_mode()}\n"
            f"  Log Level   : {self.get_log_level()}\n"
            f"  Destructive : {self.is_destructive_allowed()}\n"
            f"{'=' * 60}"
        )
        logger.info(summary, also_console=True)

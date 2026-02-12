"""
Utility functions for validating and inspecting HTTP responses
returned by the Browser library's HTTP and network keywords.

These helpers can be used as a Robot Framework Python library
or imported directly in custom keywords.
"""

import json
import logging
from typing import Any

from robot.api.deco import keyword

logger = logging.getLogger(__name__)


class ResponseValidator:
    """Robot Framework library for advanced HTTP response validation.

    Provides keywords for deep inspection of API responses including
    JSON schema-like checks, header validation, and body content matching.

    Example usage in Robot Framework:
        Library    resources/python/response_validator.py
    """

    ROBOT_LIBRARY_SCOPE = "GLOBAL"

    @keyword("Response Headers Should Contain")
    def response_headers_should_contain(
        self, response: dict, header_name: str, expected_value: str | None = None
    ) -> str:
        """Asserts that the response contains a specific header.

        Args:
            response: The HTTP response dictionary from Browser library.
            header_name: The header name to check (case-insensitive).
            expected_value: Optional expected value for the header.

        Returns:
            The actual header value.

        Raises:
            AssertionError: If the header is missing or value doesn't match.
        """
        headers = response.get("headers", {})
        lower_headers = {k.lower(): v for k, v in headers.items()}
        header_key = header_name.lower()

        if header_key not in lower_headers:
            raise AssertionError(
                f"Response does not contain header '{header_name}'. "
                f"Available headers: {list(headers.keys())}"
            )

        actual_value = lower_headers[header_key]
        if expected_value is not None and actual_value != expected_value:
            raise AssertionError(
                f"Header '{header_name}' expected '{expected_value}' "
                f"but got '{actual_value}'"
            )

        logger.info(f"Header '{header_name}' = '{actual_value}'")
        return actual_value

    @keyword("Response Body Should Match Structure")
    def response_body_should_match_structure(
        self, response: dict, expected_keys: list[str]
    ) -> None:
        """Asserts that the JSON response body contains all expected top-level keys.

        Args:
            response: The HTTP response dictionary from Browser library.
            expected_keys: List of key names that must be present in the body.

        Raises:
            AssertionError: If any expected key is missing from the response body.
        """
        body = response.get("body", {})
        if isinstance(body, str):
            try:
                body = json.loads(body)
            except json.JSONDecodeError as exc:
                raise AssertionError(
                    f"Response body is not valid JSON: {body[:200]}"
                ) from exc

        missing_keys = [key for key in expected_keys if key not in body]
        if missing_keys:
            raise AssertionError(
                f"Response body is missing keys: {missing_keys}. "
                f"Available keys: {list(body.keys())}"
            )

        logger.info(f"Response body contains all expected keys: {expected_keys}")

    @keyword("Extract Response Field")
    def extract_response_field(
        self, response: dict, field_path: str
    ) -> Any:
        """Extracts a nested value from the response body using dot notation.

        Args:
            response: The HTTP response dictionary from Browser library.
            field_path: Dot-separated path to the field (e.g., "data.user.name").

        Returns:
            The value at the specified path.

        Raises:
            AssertionError: If the path doesn't exist in the response body.
        """
        body = response.get("body", {})
        if isinstance(body, str):
            try:
                body = json.loads(body)
            except json.JSONDecodeError as exc:
                raise AssertionError(
                    f"Response body is not valid JSON: {body[:200]}"
                ) from exc

        parts = field_path.split(".")
        current = body
        for part in parts:
            if isinstance(current, dict) and part in current:
                current = current[part]
            elif isinstance(current, list):
                try:
                    index = int(part)
                    current = current[index]
                except (ValueError, IndexError) as exc:
                    raise AssertionError(
                        f"Cannot access index '{part}' in list at path '{field_path}'"
                    ) from exc
            else:
                raise AssertionError(
                    f"Field path '{field_path}' not found in response body. "
                    f"Failed at '{part}'"
                )

        logger.info(f"Extracted '{field_path}' = {current}")
        return current

    @keyword("Response Should Be JSON")
    def response_should_be_json(self, response: dict) -> dict:
        """Asserts that the response body is valid JSON and returns the parsed result.

        Args:
            response: The HTTP response dictionary from Browser library.

        Returns:
            The parsed JSON body as a dictionary.

        Raises:
            AssertionError: If the body is not valid JSON.
        """
        body = response.get("body", "")
        if isinstance(body, dict):
            return body

        if isinstance(body, list):
            return body

        try:
            parsed = json.loads(body)
            logger.info("Response body is valid JSON")
            return parsed
        except (json.JSONDecodeError, TypeError) as exc:
            raise AssertionError(
                f"Response body is not valid JSON: {str(body)[:200]}"
            ) from exc

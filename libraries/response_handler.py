"""
============================================================================
Response Handler Library
============================================================================
Utilities for parsing, extracting, and transforming API response data.
Provides JSONPath-like extraction, comparison, and aggregation helpers.

Usage in Robot Framework:
    Library    ../libraries/response_handler.py
============================================================================
"""

import json
from typing import Any, Dict, List, Optional
from robot.api import logger
from robot.api.deco import keyword


class ResponseHandler:
    """
    Robot Framework library for advanced response processing.
    """

    ROBOT_LIBRARY_SCOPE = "GLOBAL"

    # ========================================================================
    # Extraction Keywords
    # ========================================================================

    @keyword("Extract Field From Response")
    def extract_field(self, response_json: Any, field_path: str) -> Any:
        """
        Extracts a value from nested JSON using dot-notation path.

        Args:
            response_json: Parsed JSON (dict)
            field_path:    Dot-separated path (e.g., 'address.city')

        Returns:
            The extracted value

        Examples:
            | ${city}= | Extract Field From Response | ${json} | address.city |
            | ${lat}=  | Extract Field From Response | ${json} | address.geo.lat |
        """
        keys = field_path.split(".")
        value = response_json
        for key in keys:
            if isinstance(value, dict) and key in value:
                value = value[key]
            elif isinstance(value, list) and key.isdigit():
                value = value[int(key)]
            else:
                raise AssertionError(
                    f"Path '{field_path}' not found at key '{key}'"
                )
        return value

    @keyword("Extract Fields From List")
    def extract_fields_from_list(self, json_list: List[Dict],
                                  field: str) -> List:
        """
        Extracts a single field from every item in a list of objects.

        Args:
            json_list: List of JSON objects
            field:     Field name to extract

        Returns:
            List of extracted values

        Examples:
            | ${titles}= | Extract Fields From List | ${posts} | title |
            | ${ids}=    | Extract Fields From List | ${users} | id |
        """
        return [item.get(field) for item in json_list if field in item]

    @keyword("Extract Unique Values")
    def extract_unique_values(self, json_list: List[Dict],
                               field: str) -> List:
        """
        Extracts unique values for a field from a list of objects.

        Examples:
            | ${user_ids}= | Extract Unique Values | ${posts} | userId |
        """
        values = self.extract_fields_from_list(json_list, field)
        unique = list(set(values))
        logger.info(
            f"Extracted {len(unique)} unique values for '{field}'",
            also_console=True,
        )
        return sorted(unique, key=str)

    # ========================================================================
    # Comparison Keywords
    # ========================================================================

    @keyword("Compare Responses")
    def compare_responses(self, response1: Dict, response2: Dict,
                          fields: Optional[List[str]] = None) -> Dict:
        """
        Compares two JSON responses and returns the differences.

        Args:
            response1: First JSON response
            response2: Second JSON response
            fields:    Optional list of fields to compare (all if None)

        Returns:
            Dict with 'matching', 'different', and 'missing' keys

        Examples:
            | ${diff}= | Compare Responses | ${before} | ${after} |
        """
        if fields is None:
            fields = list(set(list(response1.keys()) + list(response2.keys())))

        result = {"matching": [], "different": [], "missing": []}

        for field in fields:
            if field not in response1 or field not in response2:
                result["missing"].append(field)
            elif response1[field] == response2[field]:
                result["matching"].append(field)
            else:
                result["different"].append({
                    "field": field,
                    "before": response1.get(field),
                    "after": response2.get(field),
                })

        logger.info(
            f"Comparison: {len(result['matching'])} matching, "
            f"{len(result['different'])} different, "
            f"{len(result['missing'])} missing",
            also_console=True,
        )
        return result

    # ========================================================================
    # Filtering Keywords
    # ========================================================================

    @keyword("Filter List By Field")
    def filter_list_by_field(self, json_list: List[Dict],
                              field: str, value: Any) -> List[Dict]:
        """
        Filters a list of objects by a field value.

        Args:
            json_list: List to filter
            field:     Field name to match
            value:     Value to match against

        Returns:
            Filtered list

        Examples:
            | ${user1_posts}= | Filter List By Field | ${posts} | userId | 1 |
        """
        # Handle type coercion for Robot Framework string conversion
        filtered = []
        for item in json_list:
            if str(item.get(field)) == str(value):
                filtered.append(item)

        logger.info(
            f"Filtered {len(filtered)} items where {field}={value}",
            also_console=True,
        )
        return filtered

    @keyword("Sort List By Field")
    def sort_list_by_field(self, json_list: List[Dict],
                            field: str, reverse: bool = False) -> List[Dict]:
        """
        Sorts a list of objects by a field value.

        Examples:
            | ${sorted}= | Sort List By Field | ${posts} | id |
            | ${sorted}= | Sort List By Field | ${posts} | id | reverse=True |
        """
        return sorted(json_list, key=lambda x: x.get(field, ""),
                       reverse=reverse)

    # ========================================================================
    # Aggregation Keywords
    # ========================================================================

    @keyword("Count Items Matching")
    def count_items_matching(self, json_list: List[Dict],
                              field: str, value: Any) -> int:
        """
        Counts items in a list where a field matches a value.

        Examples:
            | ${count}= | Count Items Matching | ${todos} | completed | True |
        """
        count = len(self.filter_list_by_field(json_list, field, value))
        return count

    @keyword("Pretty Print JSON")
    def pretty_print_json(self, json_data: Any) -> str:
        """
        Returns a pretty-printed JSON string for logging.

        Examples:
            | ${pretty}= | Pretty Print JSON | ${response.json()} |
            | Log | ${pretty} |
        """
        return json.dumps(json_data, indent=2, ensure_ascii=False)

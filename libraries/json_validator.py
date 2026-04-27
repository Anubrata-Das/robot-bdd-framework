"""
============================================================================
JSON Schema Validator Library
============================================================================
Validates API responses against JSON schemas. Supports loading schemas
from files and inline definitions. Uses the `jsonschema` library.

Usage in Robot Framework:
    Library    ../libraries/json_validator.py

Usage in Python:
    from libraries.json_validator import JSONSchemaValidator
    validator = JSONSchemaValidator()
    validator.validate_against_schema(response_json, "post")
============================================================================
"""

import json
from pathlib import Path
from typing import Dict, Any, List, Optional
from robot.api import logger
from robot.api.deco import keyword

try:
    import jsonschema
    from jsonschema import validate, ValidationError, Draft7Validator
    HAS_JSONSCHEMA = True
except ImportError:
    HAS_JSONSCHEMA = False


class JSONSchemaValidator:
    """
    Robot Framework library for JSON schema validation.
    Loads schemas from the data/schemas/ directory.
    """

    ROBOT_LIBRARY_SCOPE = "GLOBAL"

    def __init__(self, schema_dir: Optional[str] = None):
        self._schema_dir = Path(schema_dir) if schema_dir else (
            Path(__file__).parent.parent / "data" / "schemas"
        )
        self._schemas: Dict[str, dict] = {}
        self._load_schemas()

    def _load_schemas(self) -> None:
        """Load all JSON schema files from the schema directory."""
        if not self._schema_dir.exists():
            logger.warn(
                f"Schema directory not found: {self._schema_dir}. "
                f"Schema validation will use inline schemas only."
            )
            return

        for schema_file in self._schema_dir.glob("*.json"):
            try:
                with open(schema_file, "r", encoding="utf-8") as f:
                    schema_name = schema_file.stem.replace("_schema", "")
                    self._schemas[schema_name] = json.load(f)
                    logger.info(f"Loaded schema: {schema_name}")
            except json.JSONDecodeError as e:
                logger.warn(f"Failed to load schema {schema_file}: {e}")

    # ========================================================================
    # Validation Keywords
    # ========================================================================

    @keyword("Validate Against Schema")
    def validate_against_schema(self, json_data: Any,
                                schema_name: str) -> bool:
        """
        Validates JSON data against a named schema.

        Args:
            json_data:   The JSON data to validate (dict or list)
            schema_name: Name of the schema (e.g., 'post', 'user')

        Returns:
            True if validation passes

        Raises:
            AssertionError if the schema is not found or validation fails

        Examples:
            | Validate Against Schema | ${response.json()} | post |
            | Validate Against Schema | ${user_data} | user |
        """
        if not HAS_JSONSCHEMA:
            raise ImportError(
                "jsonschema package is required. "
                "Install with: pip install jsonschema"
            )

        if schema_name not in self._schemas:
            raise AssertionError(
                f"Schema '{schema_name}' not found. "
                f"Available schemas: {list(self._schemas.keys())}"
            )

        schema = self._schemas[schema_name]
        try:
            validate(instance=json_data, schema=schema)
            logger.info(
                f"✓ Schema validation passed: {schema_name}",
                also_console=True,
            )
            return True
        except ValidationError as e:
            msg = (
                f"Schema validation failed for '{schema_name}':\n"
                f"  Path: {' → '.join(str(p) for p in e.path)}\n"
                f"  Error: {e.message}"
            )
            raise AssertionError(msg)

    @keyword("Validate Against Inline Schema")
    def validate_against_inline_schema(self, json_data: Any,
                                        schema: Dict) -> bool:
        """
        Validates JSON data against an inline schema dictionary.

        Args:
            json_data: The JSON data to validate
            schema:    JSON schema as a dictionary

        Returns:
            True if validation passes

        Examples:
            | ${schema}= | Create Dictionary | type=object |
            | Validate Against Inline Schema | ${data} | ${schema} |
        """
        if not HAS_JSONSCHEMA:
            raise ImportError("jsonschema package is required.")

        try:
            validate(instance=json_data, schema=schema)
            logger.info("✓ Inline schema validation passed", also_console=True)
            return True
        except ValidationError as e:
            raise AssertionError(
                f"Inline schema validation failed: {e.message}"
            )

    @keyword("Validate List Against Schema")
    def validate_list_against_schema(self, json_list: List,
                                      schema_name: str,
                                      max_items: int = 0) -> bool:
        """
        Validates each item in a list against a named schema.

        Args:
            json_list:   List of JSON objects
            schema_name: Schema name to validate against
            max_items:   Maximum items to validate (0 = all)

        Returns:
            True if all items pass validation

        Examples:
            | Validate List Against Schema | ${posts} | post |
            | Validate List Against Schema | ${posts} | post | max_items=10 |
        """
        items_to_check = json_list
        if int(max_items) > 0:
            items_to_check = json_list[:int(max_items)]

        for i, item in enumerate(items_to_check):
            try:
                self.validate_against_schema(item, schema_name)
            except AssertionError as e:
                raise AssertionError(
                    f"Item [{i}] failed schema validation: {e}"
                )

        logger.info(
            f"✓ All {len(items_to_check)} items passed "
            f"'{schema_name}' schema validation",
            also_console=True,
        )
        return True

    @keyword("Get Schema Names")
    def get_schema_names(self) -> List[str]:
        """
        Returns the list of loaded schema names.

        Examples:
            | ${schemas}= | Get Schema Names |
        """
        return list(self._schemas.keys())

    @keyword("Validate Response Fields Exist")
    def validate_response_fields_exist(self, json_data: Dict,
                                        *fields: str) -> bool:
        """
        Validates that specified fields exist in the JSON response.

        Args:
            json_data: The JSON response dictionary
            *fields:   Field names to check

        Returns:
            True if all fields exist

        Examples:
            | Validate Response Fields Exist | ${json} | id | title | body |
        """
        missing = [f for f in fields if f not in json_data]
        if missing:
            raise AssertionError(
                f"Missing fields in response: {missing}. "
                f"Available fields: {list(json_data.keys())}"
            )
        logger.info(
            f"✓ All required fields present: {list(fields)}",
            also_console=True,
        )
        return True

    @keyword("Validate Field Types")
    def validate_field_types(self, json_data: Dict,
                             **field_types: str) -> bool:
        """
        Validates that fields in the response have the expected types.

        Args:
            json_data:    JSON response dictionary
            **field_types: field_name=expected_type pairs

        Returns:
            True if all field types match

        Examples:
            | Validate Field Types | ${json} | id=int | title=str | userId=int |
        """
        type_map = {
            "str": str, "string": str,
            "int": int, "integer": int,
            "float": float, "number": (int, float),
            "bool": bool, "boolean": bool,
            "list": list, "array": list,
            "dict": dict, "object": dict,
        }

        for field, expected_type_name in field_types.items():
            if field not in json_data:
                raise AssertionError(f"Field '{field}' not found in response")

            expected_type = type_map.get(expected_type_name.lower())
            if expected_type is None:
                raise AssertionError(
                    f"Unknown type '{expected_type_name}'. "
                    f"Valid types: {list(type_map.keys())}"
                )

            actual_value = json_data[field]
            if not isinstance(actual_value, expected_type):
                raise AssertionError(
                    f"Field '{field}' expected type {expected_type_name}, "
                    f"got {type(actual_value).__name__} ({actual_value})"
                )

        logger.info("✓ All field types validated", also_console=True)
        return True

"""
============================================================================
Test Data Generator Library
============================================================================
Provides factory methods for generating randomized test data.
Eliminates hardcoded test data and prevents test pollution from
duplicate payloads.

Usage in Robot Framework:
    Library    ../libraries/data_generator.py

Usage in Python:
    from libraries.data_generator import DataGenerator
    gen = DataGenerator()
    post = gen.generate_post()
============================================================================
"""

import random
import string
import uuid
import time
from typing import Dict, List, Optional
from robot.api import logger
from robot.api.deco import keyword


class DataGenerator:
    """
    Robot Framework library for generating dynamic test data.
    Ensures test isolation by producing unique payloads per test run.
    """

    ROBOT_LIBRARY_SCOPE = "GLOBAL"

    def __init__(self):
        self._generated_count = 0

    # ========================================================================
    # Post Data Generation
    # ========================================================================

    @keyword("Generate Post Payload")
    def generate_post(self, user_id: int = 1,
                      title: Optional[str] = None,
                      body: Optional[str] = None) -> Dict:
        """
        Generates a unique post payload for testing.

        Args:
            user_id: User ID to assign the post to
            title:   Optional custom title (auto-generated if None)
            body:    Optional custom body (auto-generated if None)

        Returns:
            Dictionary with title, body, and userId

        Examples:
            | ${post}= | Generate Post Payload |
            | ${post}= | Generate Post Payload | user_id=5 |
            | ${post}= | Generate Post Payload | title=My Custom Title |
        """
        self._generated_count += 1
        uid = self._short_uuid()

        payload = {
            "title": title or f"Test Post {uid}",
            "body": body or f"Auto-generated test body for post {uid}. "
                         f"Timestamp: {self._timestamp()}",
            "userId": int(user_id),
        }

        logger.info(f"Generated post payload: {payload['title']}")
        return payload

    @keyword("Generate Multiple Posts")
    def generate_multiple_posts(self, count: int = 5,
                                user_id: int = 1) -> List[Dict]:
        """
        Generates multiple unique post payloads.

        Args:
            count:   Number of posts to generate
            user_id: User ID to assign all posts to

        Returns:
            List of post payload dictionaries

        Examples:
            | ${posts}= | Generate Multiple Posts | count=10 |
        """
        posts = []
        for i in range(int(count)):
            posts.append(self.generate_post(user_id=user_id))
        logger.info(f"Generated {count} post payloads", also_console=True)
        return posts

    # ========================================================================
    # User Data Generation
    # ========================================================================

    @keyword("Generate User Payload")
    def generate_user(self, include_address: bool = True,
                      include_company: bool = True) -> Dict:
        """
        Generates a unique user payload for testing.

        Args:
            include_address: Whether to include nested address
            include_company: Whether to include nested company

        Returns:
            Dictionary with user data

        Examples:
            | ${user}= | Generate User Payload |
            | ${user}= | Generate User Payload | include_address=False |
        """
        uid = self._short_uuid()
        first_name = random.choice([
            "Alice", "Bob", "Charlie", "Diana", "Eve",
            "Frank", "Grace", "Henry", "Ivy", "Jack",
        ])
        last_name = random.choice([
            "Smith", "Johnson", "Williams", "Brown", "Jones",
            "Garcia", "Miller", "Davis", "Rodriguez", "Wilson",
        ])
        username = f"{first_name.lower()}{uid[:4]}"

        user = {
            "name": f"{first_name} {last_name}",
            "username": username,
            "email": f"{username}@testdomain.com",
            "phone": f"+1-{random.randint(200,999)}-{random.randint(100,999)}-{random.randint(1000,9999)}",
            "website": f"www.{username}.dev",
        }

        if include_address:
            user["address"] = {
                "street": f"{random.randint(1, 9999)} {random.choice(['Oak', 'Pine', 'Elm', 'Maple'])} St",
                "suite": f"Suite {random.randint(1, 500)}",
                "city": random.choice(["Springfield", "Riverside", "Portland", "Austin", "Denver"]),
                "zipcode": f"{random.randint(10000, 99999)}",
                "geo": {
                    "lat": f"{random.uniform(-90, 90):.4f}",
                    "lng": f"{random.uniform(-180, 180):.4f}",
                },
            }

        if include_company:
            user["company"] = {
                "name": f"{last_name} {random.choice(['Corp', 'Inc', 'LLC', 'Solutions', 'Tech'])}",
                "catchPhrase": f"Innovative {random.choice(['testing', 'quality', 'automation'])} solutions",
                "bs": f"enterprise {random.choice(['API', 'cloud', 'data'])} services",
            }

        logger.info(f"Generated user: {user['name']}")
        return user

    # ========================================================================
    # Comment Data Generation
    # ========================================================================

    @keyword("Generate Comment Payload")
    def generate_comment(self, post_id: int = 1,
                        name: Optional[str] = None,
                        email: Optional[str] = None) -> Dict:
        """
        Generates a unique comment payload.

        Args:
            post_id: Post ID to attach the comment to
            name:    Optional commenter name
            email:   Optional commenter email

        Returns:
            Dictionary with comment data

        Examples:
            | ${comment}= | Generate Comment Payload | post_id=5 |
        """
        uid = self._short_uuid()
        return {
            "postId": int(post_id),
            "name": name or f"Test Comment {uid}",
            "email": email or f"commenter_{uid}@test.com",
            "body": f"Auto-generated comment body {uid}. "
                    f"Testing at {self._timestamp()}",
        }

    # ========================================================================
    # Utility Keywords
    # ========================================================================

    @keyword("Generate Random String")
    def generate_random_string(self, length: int = 10,
                                chars: str = "alphanumeric") -> str:
        """
        Generates a random string of specified length.

        Args:
            length: String length
            chars:  Character set: 'alpha', 'numeric', 'alphanumeric', 'all'

        Examples:
            | ${str}= | Generate Random String | length=20 |
            | ${str}= | Generate Random String | chars=numeric |
        """
        char_map = {
            "alpha": string.ascii_letters,
            "numeric": string.digits,
            "alphanumeric": string.ascii_letters + string.digits,
            "all": string.ascii_letters + string.digits + string.punctuation,
        }
        charset = char_map.get(chars, string.ascii_letters + string.digits)
        return "".join(random.choice(charset) for _ in range(int(length)))

    @keyword("Generate UUID")
    def generate_uuid(self) -> str:
        """
        Generates a UUID4 string.

        Examples:
            | ${id}= | Generate UUID |
        """
        return str(uuid.uuid4())

    @keyword("Get Generated Count")
    def get_generated_count(self) -> int:
        """
        Returns the total number of payloads generated in this session.

        Examples:
            | ${count}= | Get Generated Count |
        """
        return self._generated_count

    # ========================================================================
    # Internal Helpers
    # ========================================================================

    def _short_uuid(self) -> str:
        """Generate a short 8-char UUID fragment."""
        return uuid.uuid4().hex[:8]

    def _timestamp(self) -> str:
        """Generate ISO-format timestamp."""
        return time.strftime("%Y-%m-%dT%H:%M:%S")

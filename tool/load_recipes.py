"""Fills an empty recipe table from assets/data/recipes.json.

    python tool/load_recipes.py

Reads backend/.env. Creates no accounts, so the recipes have no owner.
"""

import json
import os
from pathlib import Path

from dotenv import load_dotenv
from supabase import create_client

ROOT = Path(__file__).resolve().parents[1]
load_dotenv(ROOT / "backend/.env")
database = create_client(os.environ["SUPABASE_URL"], os.environ["SUPABASE_SERVICE_ROLE_KEY"])

recipes = json.loads((ROOT / "assets/data/recipes.json").read_text(encoding="utf-8"))
for index, recipe in enumerate(recipes):
    recipe["recipe_owner"] = None
    # The home screen lists these two groups and would otherwise be empty.
    recipe["recipe_is_trending"] = index < 20
    recipe["recipe_is_seasonal"] = 20 <= index < 40

for start in range(0, len(recipes), 100):
    database.table("recipe").upsert(recipes[start : start + 100]).execute()
print(database.table("recipe").select("recipe_id", count="exact").limit(1).execute().count)

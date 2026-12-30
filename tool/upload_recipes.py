"""Adds the Kaggle catalogue to the recipe table and indexes every recipe's ingredients.

    python tool/upload_recipes.py <folder with recipes.jsonl.gz, fr.jsonl.gz and ar.jsonl.gz>

Reads backend/.env. Safe to run again: rows are matched on recipe_id.
"""

import gzip
import json
import os
import sys
import zlib
from pathlib import Path

from dotenv import load_dotenv
from supabase import create_client

ROOT = Path(__file__).resolve().parents[1]


def rows(path):
    """The complete lines of a file, which may be cut short if the run was stopped."""
    try:
        with gzip.open(path, "rt", encoding="utf-8") as source:
            for line in source:
                if line.endswith("\n"):
                    yield json.loads(line)
    except (FileNotFoundError, EOFError, zlib.error):
        return


def index(recipe):
    return ", ".join(recipe["recipe_ingredients"]).lower()


def main():
    load_dotenv(ROOT / "backend/.env")
    database = create_client(os.environ["SUPABASE_URL"], os.environ["SUPABASE_SERVICE_ROLE_KEY"])
    folder = Path(sys.argv[1])

    def upsert(recipes):
        # Every row of a request must have the same columns.
        groups = {}
        for recipe in recipes:
            groups.setdefault(tuple(sorted(recipe)), []).append(recipe)
        for group in groups.values():
            for start in range(0, len(group), 200):
                database.table("recipe").upsert(group[start : start + 200]).execute()

    bundled = json.loads((ROOT / "assets/data/recipes.json").read_text(encoding="utf-8"))
    upsert([{**recipe, "recipe_owner": None, "basic_ingredients": index(recipe)} for recipe in bundled])

    taken = {recipe["recipe_name"].lower() for recipe in bundled}
    ids = {recipe["recipe_id"] for recipe in bundled}
    translations = {
        code: {row["recipe_id"]: row for row in rows(folder / f"{code}.jsonl.gz")} for code in ("fr", "ar")
    }
    added = []
    for recipe in rows(folder / "recipes.jsonl.gz"):
        if recipe["recipe_name"].lower() in taken or recipe["recipe_id"] in ids:
            continue
        for found in translations.values():
            recipe.update(found.get(recipe["recipe_id"], {}))
        added.append({**recipe, "basic_ingredients": index(recipe)})
    upsert(added)
    print(len(added), "added;", database.table("recipe").select("recipe_id", count="exact").limit(1).execute().count, "in the table")
    for code, found in translations.items():
        print(code, len(found), "translated")


if __name__ == "__main__":
    main()

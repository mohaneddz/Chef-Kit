"""Convert the team's recipes_cleaned.csv into the JSON catalogue bundled with the app.

Usage: python tool/build_recipe_catalogue.py <recipes_cleaned.csv>
"""
import ast
import csv
import json
import re
import sys
import uuid
from pathlib import Path

OUTPUT = Path(__file__).resolve().parent.parent / "assets" / "data" / "recipes.json"
EXTRA = Path(__file__).resolve().parent / "extra_recipes.txt"
IMPORTED = Path(__file__).resolve().parent / "foodcom_recipes.json"

# The app targets Algerian users, so recipes that need pork or alcohol are left out.
EXCLUDED = re.compile(
    r"\b(pork|bacon|ham|lard|prosciutto|pancetta|andouille|chorizo|pepperoni|"
    r"wine|beer|rum|vodka|brandy|bourbon|whiskey|sherry|liqueur|tequila|kahlua)\b",
    re.IGNORECASE,
)


def parse_list(raw):
    return [str(entry) for entry in ast.literal_eval(raw)] if raw.startswith("[") else []


def written_recipes(seen):
    """Recipes written for the app: name|fr|ar|prep|cook|tags|ingredients|steps."""
    for line in EXTRA.read_text(encoding="utf-8").splitlines():
        name, fr, ar, prep, cook, tags, ingredients, steps = line.split("|")
        if name in seen or EXCLUDED.search(f"{name} {ingredients}"):
            continue
        seen.add(name)
        yield {
            "recipe_id": str(uuid.uuid5(uuid.NAMESPACE_URL, f"chefkit/{name}")),
            "recipe_name": name,
            "title_fr": fr,
            "title_ar": ar,
            "recipe_description": "",
            "recipe_image_url": "",
            "recipe_owner": "",
            "recipe_servings_count": 4,
            "recipe_prep_time": int(prep),
            "recipe_cook_time": int(cook),
            "recipe_calories": 0,
            "recipe_ingredients": ingredients.split(";"),
            "recipe_instructions": steps.split(";"),
            "recipe_tags": tags.split(";"),
        }


def main():
    catalogue, excluded, seen = [], [], set()
    with open(sys.argv[1], encoding="utf-8", newline="") as source:
        for row in csv.DictReader(source):
            ingredients = parse_list(row["recipe_ingredients"])
            name = row["recipe_name"]
            if EXCLUDED.search(" ".join([name, *ingredients])):
                excluded.append(name)
                continue
            if name in seen:
                continue
            seen.add(name)
            catalogue.append(
                {
                    "recipe_id": row["recipe_id"],
                    "recipe_name": name,
                    "recipe_description": row["recipe_description"],
                    "recipe_image_url": "",
                    "recipe_owner": "",
                    "recipe_servings_count": int(row["recipe_servings_count"] or 4),
                    "recipe_prep_time": int(row["recipe_prep_time"] or 0),
                    "recipe_cook_time": int(row["recipe_cook_time"] or 0),
                    "recipe_calories": 0,
                    "recipe_ingredients": ingredients,
                    "recipe_instructions": parse_list(row["recipe_instructions"]),
                    "recipe_tags": parse_list(row["recipe_tags"]),
                }
            )
    catalogue.extend(written_recipes(seen))
    for recipe in json.loads(IMPORTED.read_text(encoding="utf-8")):
        if recipe["recipe_name"] not in seen:
            seen.add(recipe["recipe_name"])
            catalogue.append(recipe)
    OUTPUT.write_text(json.dumps(catalogue, ensure_ascii=False, indent=1), encoding="utf-8")
    print(f"{len(catalogue)} recipes written, excluded: {excluded}")


if __name__ == "__main__":
    main()

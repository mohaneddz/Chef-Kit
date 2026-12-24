"""Filter Food.com recipes to halal ones with photos and translate them.

Usage: python -I tool/import_foodcom.py <recipes.csv> <nllb model dir>

Source: huggingface.co/datasets/AkashPS11/recipes_data_food.com
Model: huggingface.co/facebook/nllb-200-distilled-1.3B (CC BY NC 4.0)
"""
import json
import re
import sys
import uuid
from pathlib import Path

import pandas as pd
import torch
from transformers import AutoModelForSeq2SeqLM, AutoTokenizer

OUTPUT = Path(__file__).resolve().parent / "foodcom_recipes.json"

# Word matching only, not a halal certification.
EXCLUDED = re.compile(
    r"\b(pork|bacon|ham|lard|prosciutto|pancetta|andouille|chorizo|pepperoni|salami|"
    r"sausages?|hot ?dogs?|kielbasa|gelatin[e]?|marshmallows?|jell-?o|"
    r"wine|beer|ale|rum|vodka|gin|brandy|bourbon|whiske?y|scotch|sherry|port|marsala|"
    r"liqueur|liquor|tequila|kahlua|amaretto|cognac|champagne|schnapps|vermouth|"
    r"triple sec|creme de \w+|baileys|cointreau|sake|mirin)\b",
    re.IGNORECASE,
)


def strings(raw):
    """Read an R style list such as c("a", "b")."""
    found = re.findall(r'"((?:[^"\\]|\\.)*)"', str(raw))
    return [" ".join(entry.replace('\\"', '"').split()) for entry in found]


def minutes(raw):
    match = re.fullmatch(r"PT(?:(\d+)H)?(?:(\d+)M)?", str(raw))
    return int(match[1] or 0) * 60 + int(match[2] or 0) if match else 0


def number(raw, fallback):
    return fallback if pd.isna(raw) else int(float(raw))


def read(path):
    seen = set()
    for row in pd.read_csv(path, low_memory=False).dropna(subset=["Name"]).itertuples():
        photos = [url for url in strings(row.Images) if url.startswith("https://")]
        if not photos and str(row.Images).startswith("https://"):
            photos = [row.Images]
        steps = [step for step in strings(row.RecipeInstructions) if step]
        ingredients = strings(row.RecipeIngredientParts)
        name = " ".join(str(row.Name).replace("&amp;", "&").replace("&quot;", '"').split())
        keywords = strings(row.Keywords)
        text = " ".join([name, str(row.RecipeCategory), *keywords, *ingredients, *steps])
        if not (photos and steps and ingredients) or name in seen or EXCLUDED.search(text):
            continue
        seen.add(name)
        category = [] if pd.isna(row.RecipeCategory) else [row.RecipeCategory]
        yield {
            "recipe_id": str(uuid.uuid5(uuid.NAMESPACE_URL, f"foodcom/{int(row.RecipeId)}")),
            "recipe_name": name,
            "recipe_description": "",
            "recipe_image_url": photos[0],
            "recipe_owner": "",
            "recipe_servings_count": number(row.RecipeServings, 4),
            "recipe_prep_time": minutes(row.PrepTime),
            "recipe_cook_time": minutes(row.CookTime),
            "recipe_calories": number(row.Calories, 0),
            "recipe_ingredients": ingredients,
            "recipe_instructions": steps,
            "recipe_tags": list(dict.fromkeys(category + keywords))[:4],
        }


def translator(tokenizer, model, language):
    target = tokenizer.convert_tokens_to_ids(language)

    def translate(texts):
        # NLLB drops text when given several sentences at once.
        split = [re.split(r"(?<=[.!?])\s+", text) for text in texts]
        unique = sorted({sentence for parts in split for sentence in parts}, key=len)
        result = {}
        for start in range(0, len(unique), 32):
            batch = unique[start : start + 32]
            inputs = tokenizer(batch, return_tensors="pt", padding=True, truncation=True).to("cuda")
            with torch.inference_mode():
                output = model.generate(
                    **inputs,
                    forced_bos_token_id=target,
                    num_beams=4,
                    max_length=400,
                    no_repeat_ngram_size=4,
                )
            result.update(zip(batch, tokenizer.batch_decode(output, skip_special_tokens=True)))
        return [" ".join(result[sentence] for sentence in parts) for parts in split]

    return translate


def main():
    source, folder = sys.argv[1:3]
    recipes = list(read(source))
    tokenizer = AutoTokenizer.from_pretrained(folder, src_lang="eng_Latn")
    model = AutoModelForSeq2SeqLM.from_pretrained(folder).half().to("cuda").eval()
    for code, language in (("fr", "fra_Latn"), ("ar", "arb_Arab")):
        translate = translator(tokenizer, model, language)
        titles = translate([recipe["recipe_name"] for recipe in recipes])
        steps = iter(translate([step for recipe in recipes for step in recipe["recipe_instructions"]]))
        for recipe, title in zip(recipes, titles):
            recipe[f"title_{code}"] = title
            recipe[f"steps_{code}"] = [next(steps) for _ in recipe["recipe_instructions"]]
    OUTPUT.write_text(json.dumps(recipes, ensure_ascii=False, indent=1), encoding="utf-8")
    print(f"{len(recipes)} recipes written")


if __name__ == "__main__":
    main()

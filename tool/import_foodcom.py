"""Pick the best rated Food.com recipes with photos, without pork or alcohol, and translate them.

Runs as a Kaggle script with the dataset attached and two T4 GPUs. It writes
recipes.jsonl.gz first, then one file of translations per language, so a run
that hits the time limit still leaves usable output.

Source: kaggle.com/datasets/irkaal/foodcom-recipes-and-reviews
Model: huggingface.co/facebook/nllb-200-distilled-1.3B (CC BY NC 4.0)
"""
import ctypes
import gzip
import json
import re
import subprocess
import sys
import sysconfig
import time
import uuid
from pathlib import Path

import pandas as pd

subprocess.run([sys.executable, "-m", "pip", "install", "-q", "ctranslate2", "nvidia-cublas-cu12"], check=True)
# CTranslate2 is built for CUDA 12, which the image may not ship, and only finds
# these libraries if they are already loaded.
LIBRARIES = Path(sysconfig.get_path("purelib")) / "nvidia"
for name in ("libcublasLt.so.12", "libcublas.so.12"):
    ctypes.CDLL(str(next(LIBRARIES.rglob(name))), mode=ctypes.RTLD_GLOBAL)
import ctranslate2
from transformers import AutoTokenizer

WANTED = 40_000
MODEL = "facebook/nllb-200-distilled-1.3B"
WORK = Path("/kaggle/working")
STARTED = time.time()
DEADLINE = 11.3 * 3600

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
    frame = pd.read_csv(path, low_memory=False).dropna(subset=["Name"])
    ratings = frame.AggregatedRating.fillna(0)
    reviews = frame.ReviewCount.fillna(0)
    # A rating only counts as much as the number of people behind it.
    frame["score"] = (ratings * reviews + ratings.mean() * 5) / (reviews + 5)
    seen = set()
    for row in frame.sort_values(["score", "ReviewCount"], ascending=False).itertuples():
        photos = [url for url in strings(row.Images) if url.startswith("https://")]
        if not photos and str(row.Images).startswith('"https://'):
            photos = [str(row.Images).strip('"')]
        if not photos and str(row.Images).startswith("https://"):
            photos = [row.Images]
        steps = [step for step in strings(row.RecipeInstructions) if step]
        ingredients = strings(row.RecipeIngredientParts)
        name = " ".join(str(row.Name).replace("&amp;", "&").replace("&quot;", '"').split())
        keywords = strings(row.Keywords)
        text = " ".join([name, str(row.RecipeCategory), *keywords, *ingredients, *steps])
        if not (photos and steps and ingredients) or name.lower() in seen or EXCLUDED.search(text):
            continue
        seen.add(name.lower())
        category = [] if pd.isna(row.RecipeCategory) else [row.RecipeCategory]
        yield {
            "recipe_id": str(uuid.uuid5(uuid.NAMESPACE_URL, f"foodcom/{int(row.RecipeId)}")),
            "recipe_name": name,
            "recipe_description": "",
            "recipe_image_url": photos[0],
            "recipe_servings_count": number(row.RecipeServings, 4),
            "recipe_prep_time": minutes(row.PrepTime),
            "recipe_cook_time": minutes(row.CookTime),
            "recipe_calories": number(row.Calories, 0),
            "recipe_ingredients": ingredients,
            "recipe_instructions": steps,
            "recipe_tags": list(dict.fromkeys(category + keywords))[:4],
        }
        if len(seen) == WANTED:
            return


def sentences(text):
    """NLLB drops text when given several sentences at once."""
    return re.split(r"(?<=[.!?])\s+", text)


def translate(translator, tokenizer, texts, language):
    tokens = [tokenizer.convert_ids_to_tokens(tokenizer.encode(text, truncation=True, max_length=256)) for text in texts]
    results = translator.translate_batch(
        tokens,
        target_prefix=[[language]] * len(tokens),
        max_batch_size=4096,
        batch_type="tokens",
        beam_size=2,
        max_decoding_length=320,
        no_repeat_ngram_size=4,
    )
    return [
        tokenizer.decode(tokenizer.convert_tokens_to_ids(result.hypotheses[0][1:]), skip_special_tokens=True)
        for result in results
    ]


def main():
    source = next(Path("/kaggle/input").rglob("recipes.csv"))
    recipes = list(read(source))
    with gzip.open(WORK / "recipes.jsonl.gz", "wt", encoding="utf-8") as out:
        out.writelines(json.dumps(recipe, ensure_ascii=False) + "\n" for recipe in recipes)
    print(len(recipes), "recipes chosen", flush=True)

    subprocess.run(
        ["ct2-transformers-converter", "--model", MODEL, "--output_dir", "/tmp/nllb", "--quantization", "int8_float16"],
        check=True,
    )
    tokenizer = AutoTokenizer.from_pretrained(MODEL, src_lang="eng_Latn")
    gpus = list(range(ctranslate2.get_cuda_device_count()))
    translator = ctranslate2.Translator("/tmp/nllb", device="cuda", device_index=gpus, compute_type="int8_float16")
    print("GPUs", gpus, flush=True)

    for code, language in (("fr", "fra_Latn"), ("ar", "arb_Arab")):
        done = {}
        with gzip.open(WORK / f"{code}.jsonl.gz", "wt", encoding="utf-8") as out:
            # Best rated first, in blocks, so an unfinished run keeps the recipes that matter most.
            for start in range(0, len(recipes), 2000):
                if time.time() - STARTED > DEADLINE:
                    print(code, "stopped at", start, flush=True)
                    break
                block = recipes[start : start + 2000]
                wanted = {s for r in block for text in [r["recipe_name"], *r["recipe_instructions"]] for s in sentences(text)}
                new = sorted(wanted - done.keys(), key=len)
                done.update(zip(new, translate(translator, tokenizer, new, language)))
                for recipe in block:
                    title, *steps = [
                        " ".join(done[s] for s in sentences(text))
                        for text in [recipe["recipe_name"], *recipe["recipe_instructions"]]
                    ]
                    row = {"recipe_id": recipe["recipe_id"], f"title_{code}": title, f"steps_{code}": steps}
                    out.write(json.dumps(row, ensure_ascii=False) + "\n")
                out.flush()
                print(code, start + len(block), f"{(time.time() - STARTED) / 3600:.2f} h", flush=True)


if __name__ == "__main__":
    main()

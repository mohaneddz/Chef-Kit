"""Local stand-in for the ChefKit backend, for demos and usability tests.

It implements the endpoints the mobile app calls, serving assets/data/recipes.json.
The 20 chefs (invented people, AI generated faces) and the notifications are fixtures. Nothing is stored after it stops.

    python tool/demo_server.py [--delay SECONDS] [--fail] [--port 5000]
    adb reverse tcp:5000 tcp:5000
    flutter run --dart-define=BASE_URL=http://localhost:5000

Any email and password (6+ characters) signs in.
"""
import argparse
import json
import random
import re
import time
from datetime import datetime, timedelta
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path
from urllib.parse import parse_qs, urlsplit

ROOT = Path(__file__).resolve().parent.parent
RECIPES = json.loads((ROOT / "assets/data/recipes.json").read_text(encoding="utf-8"))
USER_ID = "demo-user"
favorites = set()
followed = set()
read_notifications = set()


CHEF_PROFILES = """\
Amel Benyahia:Algiers home cooking and Friday couscous
Yacine Haddad:Street food from Oran
Lina Cherif:Quick weeknight dinners
Karim Meziane:Grills and marinades
Sara Boudiaf:Pastry and Eid sweets
Nabil Ferhat:Seafood from the coast
Imene Saadi:Vegetarian everyday meals
Walid Amrani:Breads and doughs
Nour Belkacem:Soups for Ramadan
Riad Khelifi:Italian classics at home
Meriem Ouali:Healthy lunch boxes
Sofiane Taleb:Spice blends and sauces
Hana Mansouri:Breakfast and brunch
Adel Brahimi:Slow cooked stews
Yasmine Kaci:Cakes and desserts
Mourad Zerrouki:Southern Algerian dishes
Feriel Daoud:Salads and mezze
Ilyes Guerfi:Student cooking on a budget
Samira Lounis:Family recipes from Tlemcen
Anis Rahmani:Asian flavours
""".splitlines()


# How many recipes each chef has published, and their followers.
PUBLISHED = [25, 4, 17, 9, 19, 2, 13, 7, 15, 3, 11, 2, 12, 5, 10, 2, 8, 6, 4, 2]
FOLLOWERS = [4210, 380, 2630, 940, 3150, 57, 1720, 610, 2290, 145,
             1310, 88, 1490, 420, 1105, 34, 760, 505, 265, 71]
OWNERS = [index for index, count in enumerate(PUBLISHED, 1) for _ in range(count)]
# Spread each chef's recipes across the catalogue, the same way on every run.
random.Random(7).shuffle(OWNERS)


def chef(index, profile):
    name, bio = profile.split(":")
    return {
        "user_id": f"demo-chef-{index}",
        "user_full_name": name,
        "user_avatar": f"http://localhost:{{port}}/tool/demo_avatars/chef_{index}.jpg",
        "user_bio": bio,
        "user_is_chef": True,
        "user_is_on_fire": index <= 8,
        "user_followers_count": FOLLOWERS[index - 1],
        "user_recipes_count": PUBLISHED[index - 1],
    }


CHEFS = [chef(index, profile) for index, profile in enumerate(CHEF_PROFILES, 1)]


def with_flags(index, recipe):
    return {
        **recipe,
        "recipe_owner": f"demo-chef-{OWNERS[index]}" if index < len(OWNERS) else "",
        "recipe_is_trending": index % 4 == 0,
        "recipe_is_seasonal": index % 9 == 0,
    }


CATALOGUE = [with_flags(index, recipe) for index, recipe in enumerate(RECIPES)]


def cook(payload):
    """Same scoring as backend/cooking.py."""
    wanted = [name.lower().strip() for name in payload.get("ingredients", [])]
    minutes = float(str(payload.get("time", "30:00")).split(":")[0])
    scored = []
    for recipe in CATALOGUE:
        needed = [entry.lower() for entry in recipe["recipe_ingredients"]]
        present = sum(any(name in entry for name in wanted) for entry in needed)
        total = recipe["recipe_prep_time"] + recipe["recipe_cook_time"]
        score = present * 5 - (len(needed) - present) * 3 - max(total - minutes, 0) * 2
        scored.append({**recipe, "score": score})
    return {"recipes": sorted(scored, key=lambda entry: -entry["score"])[:10]}


def recipe_page(query):
    tag = query.get("tag", [None])[0]
    words = query.get("q", [""])[0].lower()
    found = [
        recipe for recipe in CATALOGUE
        if (not tag or tag in recipe["recipe_tags"]) and words in recipe["recipe_name"].lower()
    ]
    offset = int(query.get("offset", [0])[0])
    return found[offset:offset + int(query.get("limit", [100])[0])]


def notifications():
    created = datetime.now() - timedelta(hours=3)
    return [
        {
            "notification_id": "demo-notification-1",
            "notification_title": "New recipe",
            "notification_type": "new_recipe",
            "notification_message": f"{CHEFS[0]['user_full_name']} posted {CATALOGUE[0]['recipe_name']}",
            "notification_created_at": created.isoformat(),
            "notification_is_read": "demo-notification-1" in read_notifications,
        }
    ]


class Handler(BaseHTTPRequestHandler):
    options = None

    def reply(self, body, status=200):
        text = json.dumps(body).replace("{port}", str(self.options.port))
        self.send_response(status)
        self.send_header("Content-Type", "application/json")
        self.end_headers()
        self.wfile.write(text.encode())

    def handle_request(self):
        path = self.path.split("?")[0]
        length = int(self.headers.get("Content-Length") or 0)
        payload = json.loads(self.rfile.read(length) or b"{}") if length else {}
        if path.startswith("/tool/demo_avatars/") and ".." not in path:
            self.send_response(200)
            self.send_header("Content-Type", "image/jpeg")
            self.end_headers()
            self.wfile.write((ROOT / path.lstrip("/")).read_bytes())
            return
        time.sleep(self.options.delay)
        if self.options.fail:
            self.reply({"error": "demo failure"}, 500)
            return
        self.route(path, payload)

    def route(self, path, payload):
        user = {"id": USER_ID, "email": payload.get("email", "demo@example.com"), "full_name": "Demo User"}
        session = {"access_token": "demo", "refresh_token": "demo", "user": user}
        profile = {
            "user_id": USER_ID,
            "user_full_name": "Demo User",
            "user_email": "demo@example.com",
            "user_is_chef": False,
            "user_following_count": len(followed),
        }
        fixed = {
            "/health": {"status": "ok"},
            "/wake-up": {"status": "ok"},
            "/auth/signup": {"message": "ok"},
            "/auth/verify": session,
            "/auth/login": session,
            "/auth/refresh": session,
            "/auth/logout": {"message": "ok"},
            "/api/recipes": recipe_page(parse_qs(urlsplit(self.path).query)),
            "/api/recipes/trending": [recipe for recipe in CATALOGUE if recipe["recipe_is_trending"]],
            "/api/recipes/seasonal": [recipe for recipe in CATALOGUE if recipe["recipe_is_seasonal"]],
            "/api/chefs/on-fire": [entry for entry in CHEFS if entry["user_is_on_fire"]],
            "/api/users": CHEFS,
            f"/api/users/{USER_ID}": profile,
            "/api/favorites": [recipe for recipe in CATALOGUE if recipe["recipe_id"] in favorites],
            "/api/favorites/ids": sorted(favorites),
            "/api/notifications": notifications(),
        }
        if path == "/api/cook":
            self.reply(cook(payload))
        elif path == "/api/notifications/read-all":
            read_notifications.add("demo-notification-1")
            self.reply({"success": True})
        elif path in fixed:
            self.reply(fixed[path])
        elif found := re.fullmatch(r"/api/favorites/([^/]+)/toggle", path):
            favorites.symmetric_difference_update({found[1]})
            self.reply({"is_favorite": found[1] in favorites})
        elif found := re.fullmatch(r"/api/recipes/([^/]+)", path):
            self.reply_first([recipe for recipe in CATALOGUE if recipe["recipe_id"] == found[1]])
        elif found := re.fullmatch(r"/api/chefs/([^/]+)/recipes", path):
            self.reply([recipe for recipe in CATALOGUE if recipe["recipe_owner"] == found[1]])
        elif found := re.fullmatch(r"/api/chefs/([^/]+)/follow", path):
            followed.symmetric_difference_update({found[1]})
            self.reply({"is_following": found[1] in followed, "followers_count": FOLLOWERS[int(found[1].rsplit("-", 1)[1]) - 1] + (found[1] in followed)})
        elif found := re.fullmatch(r"/api/chefs/([^/]+)", path):
            self.reply_first([{**entry, "is_followed": found[1] in followed} for entry in CHEFS if entry["user_id"] == found[1]])
        else:
            self.reply({"error": f"not in the demo server: {path}"}, 404)

    def reply_first(self, matches):
        self.reply(matches[0] if matches else {"error": "not found"}, 200 if matches else 404)

    do_GET = do_POST = do_PUT = do_DELETE = handle_request


def main():
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--port", type=int, default=5000)
    parser.add_argument("--delay", type=float, default=0, help="seconds to wait before each API reply")
    parser.add_argument("--fail", action="store_true", help="answer every API call with an error")
    Handler.options = parser.parse_args()
    ThreadingHTTPServer(("127.0.0.1", Handler.options.port), Handler).serve_forever()


if __name__ == "__main__":
    main()

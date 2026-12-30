# AI usage

| Tool | Purpose | Output | Human verification | Adaptation | Final use |
|---|---|---|---|---|---|
| Claude Code (Anthropic) | Read the code, list usability issues, implement changes, write tests and draft documents | Code, tests, these documents | **To do:** each member reviews what they present | Navigation bar restored to the original centre flame and rounded corners at the team's request | Mobile app and `docs/hci` |
| Antigravity agent (Gemini, Claude) | Scanner research, benchmark, first version | `ar/` documents, first scanner code | **To do:** check ground truth labels, licences and prices | Scanner interface, privacy steps and translations rewritten afterwards | Fridge scanner |
| Gemini 3.8 Flash | Recognise food in a photo inside the app | Names and boxes | The user confirms every item before it is added | Names matched to the app's ingredient list | Fridge scanner, not yet tried with a real key |
| Groq (model set on the server) | Answer questions about the dish being cooked | Short answers | The app tells the user answers can be wrong | None | Ask ChefKit, answers not yet checked by a cook |
| NLLB 200 (1.3B) on Kaggle | Translate Food.com recipes | French and Arabic titles and steps | **To do:** not proofread | None | Bundled recipes |
| thispersondoesnotexist.com | Portraits for invented chefs | Pictures | Looked at when chosen | Cropped by the app | Test server only |

No participant data, feedback or measurements were generated.

Recipes: huggingface.co/datasets/AkashPS11/recipes_data_food.com. Pork and alcohol are filtered by ingredient words, which is not a halal certification.

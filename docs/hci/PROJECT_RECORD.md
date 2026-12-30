# ChefKit: HCI project record

ENSIA, Human-Computer Interaction, 4th year, 2026/2027. Video due Sunday 3 January 2027.

This file records what was done on the ChefKit **mobile app** from the start of the HCI project (24 December 2026) to version 1.12.2 (30 December 2026): every change, why it was made, the principle behind it and the pictures before and after. It is the source to build the video from. The website is another member's work and is not covered.

**Read this first**

- Nothing in the mobile app has been tested with users yet. No participant, quote, time or score in this file was invented. Sections that need the team's research say so.
- The one user test that exists was on the **original website** (section 5).
- "Before" means the original published design where the `screenshots` folder has the screen, otherwise the version tagged `hci-baseline` (commit `6b22c6a`). Section 8 says which is which.
- The code was written with AI tools, directed and reviewed by Mohaned (section 11).

## For my teammate

Your seven tasks, where each one starts in this file and what you still have to produce. Everything in this file that is not listed as yours is done.

| Your task | Read | You still need to |
|---|---|---|
| Heuristic evaluation | Sections 6 and 9 | Do your own pass on the current app. The audit in section 6 is the developer's, on the original app |
| User research and surveys | Section 5 | Write the questions, ask people, note the answers |
| Persona creation | Section 5, template | Write 2 to 4 from what you learn |
| Usability testing | Section 5, tasks and [scanner protocol](ar/EVALUATION_PROTOCOL.md) | Run it with novices and experienced cooks, record time, success and errors |
| Accessibility testing and tools | Section 10 | TalkBack and Accessibility Scanner on a phone, check the contrast figures |
| Disability inclusion evaluation | Section 10, barriers table | Check each row, say which you could not test with disabled participants |
| Feedback and results analysis | Sections 13 and 14 | Turn findings into a list by severity, send it back for fixes, finish the reflection |

Test with version 1.12.2 and write that version next to every result. Do not fill any table with guesses.

## Contents

1. [The project](#1-the-project)
2. [Who does what](#2-who-does-what)
3. [Timeline](#3-timeline)
4. [User-centred design process](#4-user-centred-design-process)
5. [User research and evaluation so far](#5-user-research-and-evaluation-so-far)
6. [The starting point](#6-the-starting-point)
7. [Every change to the app](#7-every-change-to-the-app)
8. [Screen by screen, before and after](#8-screen-by-screen-before-and-after)
9. [HCI principles and disciplines](#9-hci-principles-and-disciplines)
10. [Accessibility and people with disabilities](#10-accessibility-and-people-with-disabilities)
11. [AI tools](#11-ai-tools)
12. [The advanced feature: fridge scanner](#12-the-advanced-feature-fridge-scanner)
13. [Reflection](#13-reflection)
14. [Course checklist and what is left](#14-course-checklist-and-what-is-left)
15. [Appendix A: every request and its result](#appendix-a-every-request-and-its-result)
16. [Appendix B: every commit](#appendix-b-every-commit)

## 1. The project

**ChefKit** helps a person decide what to cook from the food they already have. The app (Flutter, Android) keeps a list of ingredients, suggests recipes that use them and guides the cooking. The team also has a website, made by another member.

**Problem.** People have ingredients at home but do not know what to make with them. Food is forgotten and spoils, and following a recipe on a phone is awkward with wet or dirty hands.

**Target users (to be confirmed by research).** Home cooks in Algeria who use English, French or Arabic: beginners who need words explained, busy people with a time limit, and experienced cooks who want less on screen.

| Part | Technology |
|---|---|
| App | Flutter and Dart, BLoC state management, local SQLite, English, French and Arabic |
| Server | Flask, hosted on Vercel, database and sign-in on Supabase |
| Recognition | Google Gemini (online), YOLO11n with YOLO-World (on the phone) |
| Assistant | Groq, through our own server |

The app is working software, not a static mock-up.

## 2. Who does what

| Person | Tasks |
|---|---|
| Mohaned | UI and UX changes, documenting the HCI principles, accessibility improvements, the optional AI/AR fridge scanner |
| Teammate | Heuristic evaluation, persona creation, user research and surveys, usability testing, accessibility testing and tools, disability inclusion evaluation, feedback and results analysis |
| Teammate | The website |

**To fill in:** names of all four members, group leader, lab instructor.

## 3. Timeline

| Date | What happened |
|---|---|
| 24 Dec | Baseline tagged. Heuristic audit of 19 problems. First redesign pass. Recipe data grown from 97 to 479. Fridge scanner researched, benchmarked and built |
| 25 Dec | Ingredient bowl, hands-free cooking with voice commands |
| 26 Dec | Website's evaluation carried into the app (settings, timers, swaps, shopping list, assistant). Warmer visual identity, website fonts and dish photos. Accessibility tests in Arabic. Walk through on an emulator |
| 28 Dec | Shorter sign-up, Google sign-in, real ingredient pictures, on-phone scanner model, tried on a real phone |
| 29 Dec | Our own server, drawings for empty states, assistant through the server, 40,234 recipes with French and Arabic, many small interface fixes, new Discovery page |
| 30 Dec | Discovery leads with search and chefs, time slider back, chef bios shown, demo chefs on the live database (version 1.12.1) |

## 4. User-centred design process

The course asks for user-centred design (ISO 9241-210). This is where each step stands.

| Step | Done | Still needed |
|---|---|---|
| 1. Understand the context of use | Problem statement, review of the original app, the team's website test with five people | Interviews or a survey for the app |
| 2. Specify user requirements | 19 audited problems, website findings, hypotheses to test | Two to four personas from real data |
| 3. Produce design solutions | Redesign of the app, described below | |
| 4. Evaluate against requirements | Heuristic review, automated accessibility tests, developer review on emulator and phone | Usability test of the new app with novices and experienced cooks |
| Iterate | Several rounds after developer review (Appendix A) | A round driven by user test results |

## 5. User research and evaluation so far

### Research input: the team's website test

From the team's summary "ChefKit: problems and changes": five people tried four tasks on the original website and completed **11 of 20**. An AI-assisted heuristic evaluation then listed **48 problems**.

Problems seen in that test: the match percentage was misread, four ingredients were already selected, the Match button was lost while scrolling, saved recipes were hard to find, difficulty was not shown and times were not trusted, ingredients and instructions were mixed up, diet labels were wrong, photos did not match recipes, and contrast was too low.

These results are about the website. They guided the app where the same problem could happen (section 7.3), but they say nothing about how well the app now works.

### Personas

Not written yet. They have to come from the research. Template for two to four:

| Field | Persona 1 | Persona 2 |
|---|---|---|
| Name, age, occupation | | |
| Cooking experience and comfort with phones | | |
| Goals | | |
| Frustrations | | |
| How they would use ChefKit | | |
| Access needs | | |

The project playbook suggests three starting hypotheses (novice cook, busy home cook, experienced cook). They are guesses until data supports them.

### Tasks prepared for the app test

| Task | Success means |
|---|---|
| Find a recipe under a given time | Correct recipe found without help |
| Add three ingredients and ask what to cook | Correct ingredients selected and results understood |
| Open a recipe and find the steps | Correct instructions located |
| Save a recipe and find it again | Recipe retrieved |

Record for each: success, time, errors, help given and ease from 1 to 7. A protocol comparing manual entry with the scanner is in [ar/EVALUATION_PROTOCOL.md](ar/EVALUATION_PROTOCOL.md).

### Ideas to check with users

- People understand "Cook" as "find recipes from my kitchen".
- One grid with two tabs is faster than two stacked lists.
- Seven stops on the time slider are enough.
- Guests want to save recipes without an account.
- The warmer look and the movement are liked and do not distract.
- Removing Undo after deleting an ingredient does not cause mistakes.

## 6. The starting point

The original app, as published before the project:

<table>
<tr>
<td><img src="record/history/originalDiscovery.jpg" width="230" alt="Original discovery screen"></td>
<td><img src="record/history/originalInventory.jpg" width="230" alt="Original inventory screen"></td>
<td><img src="record/history/originalRecipe.jpg" width="230" alt="Original recipe screen"></td>
</tr>
<tr><td>Discovery</td><td>Inventory</td><td>Recipe</td></tr>
</table>

State found on 24 December: the database host no longer resolved, so the live app could show no recipes and nobody could sign in. `flutter analyze` reported 188 notes, and 12 of 78 tests failed. For comparisons both versions were pointed at a small test server ([BASELINE.md](BASELINE.md)).

### Heuristic audit of the original app

Severity: 0 none, 4 blocks the task or misleads. No users took part.

| # | Screen | Problem | Principle | Severity | Fixed by |
|---|---|---|---|---|---|
| 1 | Inventory | Pantry lost on restart | Recognition rather than recall, user control | 4 | Saved on the phone |
| 2 | Recipe cards | Every card said "30 min" | Match with the real world | 4 | Real times |
| 3 | Favourites | A failed save left an empty "Recipe" card | Error recovery | 4 | Reverts with a message |
| 4 | Loading | Fake progress, no cancel, raw error text | Visibility of status, user control | 3 | Honest wait with Cancel |
| 5 | Results | No empty state, recipes over the time limit shown | Visibility, error prevention | 3 | Filtered, "You have 4 of 9" |
| 6 | Search | Heart and search icon did nothing, no time filter | Affordance, efficiency | 3 | Dead controls removed, time chips |
| 7 | Inventory | 4 of 15 categories, 86×23 px buttons, no undo | Fitts's law, error prevention | 3 | Whole tile toggles, all categories |
| 8 | Bottom bar | Centre button unlabelled and pulsing forever | Recognition, contrast | 3 | Labelled "Cook", no pulsing |
| 9 | Colours | White on red 3.26:1, grey text 2.68:1 | WCAG 1.4.3 | 3 | Grey text fixed. **Red is still 3.26:1** (section 10) |
| 10 | Cook sheet | "Generate Recipe" though it only matches, 23-stop slider | Match with the real world, Hick's law | 2 | "Find recipes", stepped time slider |
| 11 | Details | "0" calories, "90m", steps could not be marked | Consistency, memory load | 2 | Unknowns hidden, steps ticked |
| 12 | Onboarding | English only, "thousands of recipes", needed network | Match, honesty | 2 | Three languages, offline |
| 13 | Login | "Forgot password" did nothing, guest "Sign Up" opened Login | Consistency | 2 | Removed and relabelled |
| 14 | Whole app | No screen reader labels | WCAG 4.1.2 | 3 | Controls labelled |
| 15 | Recipe editor and others | English only, unreadable in dark mode | Consistency, WCAG 1.4.3 | 3 | Translated, follow the theme |
| 16 | Recipe editor | Back discarded everything | Error prevention | 3 | Asks first |
| 17 | Chef page | "Verified" badge on every chef | Match with the real world | 2 | Removed |
| 18 | All chefs | Names cut off, unnamed arrows | Recognition, WCAG 4.1.2 | 2 | Grid with names |
| 19 | Account screens | Raw error text | Error recovery | 3 | Plain message and retry |

## 7. Every change to the app

Grouped from the biggest to the smallest. Appendix B lists each commit.

### 7.1 New features

| Feature | What it does | Principle | Picture |
|---|---|---|---|
| Fridge scanner | Photo of the fridge, food is boxed and listed, the user confirms before anything is added | Recognition over recall, error prevention, user control | section 12 |
| On-phone recognition | The same scan without internet or a key, chosen per phone | Flexibility, privacy | section 12 |
| Hands-free cooking | One step at a time in large text, read aloud; "next", "back", "repeat", "stop", "finish" by voice in three languages, including Algerian words | Flexibility, inclusive design | below |
| Hand-wave control | A wave over the front camera moves to the next step. Frames stay on the phone | Inclusive design (dirty or limited hands) | |
| Step timers | Keep running, alert by voice, vibration and an optional screen flash | Visibility of status, more than one sense | |
| Ask ChefKit | Questions about the dish, typed or spoken, answered through our server | Help and documentation | below |
| Make it yours | Three text sizes, high contrast, less movement, timer flash, simple layout, beginner or expert, foods to avoid | Flexibility and efficiency, accessibility | section 8 |
| Shopping list and swaps | Missing ingredients are named, with a replacement, and collected in a list | Error recovery, help | |
| Add by voice | Say several ingredients at once | Efficiency, motor access | |
| Use soon | Mark food about to spoil so recipes that use it rank first | Match with the user's goal | |
| Cooking words explained | Beginners see what "sauté" or "fold" means | Help, match with the user's level | |
| Google sign-in | One tap instead of typing an email and password | Efficiency, error prevention | section 8 |
| Offline use | 479 bundled recipes and a clear notice when the server is unreachable | Error recovery | |
| Large catalogue | 40,234 recipes searched by the server, names and steps in French and Arabic | Match with the user's language | below |
| New Discovery page | Search and chefs first, category chips, several recipe rows, a daily pick, a tip, a random recipe, endless list | Information architecture, aesthetic design | section 8 |
| Credits page | Says where drawings and photos come from, in plain words | Trust | below |

<table>
<tr>
<td><img src="record/history/handsFreeAfter.jpg" width="220" alt="Hands-free cooking"></td>
<td><img src="record/history/askChefKitAnswer.jpg" width="220" alt="Ask ChefKit answering"></td>
<td><img src="record/history/searchLargeCatalogue.jpg" width="220" alt="Search over the large catalogue"></td>
<td><img src="record/history/creditsPage.jpg" width="220" alt="Credits page"></td>
</tr>
<tr><td>Hands-free cooking</td><td>Ask ChefKit</td><td>Search, 59 results</td><td>Credits</td></tr>
</table>

### 7.2 Visual identity

The first redesign was readable but plain. Mohaned's review on 26 December ("so soulless, where's the lively vibe like the website") led to the current look.

| Change | Principle |
|---|---|
| Cream background, coral-to-orange buttons, one accent word in each heading | Consistency with the website, aesthetic design |
| Outfit typeface, Tajawal for Arabic, as on the website | Consistency, readability |
| Ingredient pictures in the hero banner and onboarding | Recognition rather than recall |
| A drawing for each tab in the header, sized to the free space | Recognition of where you are |
| Open Doodles characters on every empty and error screen, recoloured for light and dark | Friendly error messages |
| Raised centre flame and rounded navigation bar kept from the original, on request | Consistency for existing users |
| Darker red and green removed so only the brand colours remain, on request | Identity, at a cost to contrast (section 10) |
| Difficulty as a badge that keeps its word | Colour never carries meaning alone |
| Movement stops after about five seconds and is off with "Less movement" | WCAG 2.2.2 and 2.3.3 |

<table>
<tr>
<td><img src="record/history/firstPassOnboarding.jpg" width="220" alt="Onboarding, first pass"></td>
<td><img src="record/history/warmOnboarding.jpg" width="220" alt="Onboarding, final look"></td>
<td><img src="record/history/openDoodlesLight.jpg" width="440" alt="Drawings used for empty states"></td>
</tr>
<tr><td>Readable but plain (24 Dec)</td><td>Warmer (26 Dec)</td><td>Empty and error drawings</td></tr>
</table>

### 7.3 Website problems prevented in the app

| Website problem | In the app |
|---|---|
| A finished timer gave no alert | Voice, vibration and flash |
| Hard to use with dirty hands | Voice and hand-wave control |
| Missing ingredients not named | "You have" marks, swaps, shopping list |
| Difficulty not shown | Easy, medium or takes care, estimated from the recipe's length |
| Wrong diet labels | "Foods to avoid" hides dishes that name them. Name matching only, not an allergy check |
| Low contrast, one screen for everyone | Make it yours |
| People get stuck mid-recipe | Ask ChefKit |

### 7.4 Improvements to existing screens

| Area | Before | After | Principle |
|---|---|---|---|
| Sign-up | Name, email, password and confirm password on one screen | Email and password, then name | Minimalism, memory load |
| Sign-up | Floating "Continue as guest" covered "Already have an account?" | Scrolls with the form | Error prevention, visibility |
| Sign-in | Google button was text only | Coloured Google "G" | Recognition, signifiers |
| Onboarding | English, network images | Three languages, bundled pictures | Consistency, offline use |
| Discovery | Fixed chef strip and two recipe rows | Categories, rows, chefs, endless list, search by chef | Information architecture |
| Discovery | Hero banner and offline notice always shown | Each can be closed | User control |
| Discovery | Own header, title shifted between tabs | Same header as the other tabs | Consistency |
| Search | No time filter, dead controls | Time chips, server search | Efficiency, affordance |
| Inventory | Small Add and Delete buttons | The whole tile toggles | Fitts's law |
| Inventory | 4 of 15 categories | All, with an icon and colour per category on filters and tiles | Similarity, recognition |
| Inventory | Five strips of controls above the first ingredient | Search and tabs; category chips only on long lists | Minimalism, hierarchy |
| Inventory | Pictures: photos, drawings and emoji mixed | Realistic picture for all 153 ingredients, centred | Consistency |
| Inventory | Long names made tiles uneven | Two lines reserved for every name | Alignment |
| Cook | 23 ten-minute stops and "Generate Recipe" | A slider over seven useful times with marks, "Find recipes", "use soon" chosen here | Hick's law, match |
| Loading | Fake steps | Chosen ingredients gather in a bowl, Cancel | Visibility of status |
| Results | A long header of picked ingredients | One line, tap to expand | Minimalism |
| Recipe | Picture cut off sharply, loose info cards | Wave edge, one panel with equal columns | Gestalt: common region |
| Recipe | Recipes without a photo borrowed another dish's photo | Own photo for each bundled recipe, else its ingredients | Match with the real world |
| Favourites | Endless sideways carousel | Category chips | Consistency, screen reader use |
| Chefs | "Verified" on everyone, names cut off, bio never shown | No false badge, labelled grid with search, bio under About | Honesty, recognition |
| Recipe editor | English only, lost work on Back | Translated, asks before discarding | Error prevention |
| Profile | Guest and member laid out differently, developer tools visible | One layout, tools hidden | Consistency, minimalism |
| Notifications | Unclear read state | Clear unread and empty states | Visibility of status |

### 7.5 Small fixes reported during review

Each was seen by Mohaned while using the app, then fixed.

<table>
<tr><th>Reported</th><th>What was wrong</th><th>Fix</th></tr>
<tr><td>Chef pages</td><td>The bio was stored on the server but the page never showed it</td><td>Shown under About</td></tr>
<tr><td>Discovery</td><td>The search bar sat under the chefs</td><td>Search is first</td></tr>
<tr><td>Cook sheet</td><td>Time chips took two rows and gave less control than the original slider</td><td>Stepped slider with 15 min, 1 h and Any marked</td></tr>
<tr><td><img src="record/reported/navbarRequest.jpg" width="240"></td><td>The new bottom bar lost the original raised flame and round corners</td><td>Both restored, with the "Cook" label</td></tr>
<tr><td><img src="record/reported/offlineNoticeAndHero.jpg" width="240"></td><td>Banner and server notice pushed recipes off screen, and the server was unreachable</td><td>Both can be closed; new server set up</td></tr>
<tr><td><img src="record/reported/kitchenWithoutNavbar.jpg" width="240"></td><td>"Find my dish" opened the inventory without the navigation bar. A plus on every tile and green added a second colour</td><td>Switches to the tab; plus removed; brand red only</td></tr>
<tr><td><img src="record/reported/wrongDishPhotos.jpg" width="240"></td><td>Kesra, Tamina and date balls showed unrelated pictures</td><td>Photo of each dish bundled, with its source recorded</td></tr>
<tr><td><img src="record/reported/snackBarLiftsCook.jpg" width="240"></td><td>The "removed" message pushed the Cook button out of the bar</td><td>Message dropped (and its Undo); other messages float above</td></tr>
<tr><td><img src="record/reported/crowdedFilters.jpg" width="240"></td><td>Three rows of controls before the first ingredient</td><td>"Use soon" moved to Cook, chips only on long lists, shopping list to an icon</td></tr>
<tr><td><img src="record/reported/headerDrawingIdea.jpg" width="320"></td><td>Request: a drawing behind the page titles</td><td>One drawing per tab, shrinks or hides instead of overlapping</td></tr>
<tr><td><img src="record/reported/categoryIconIdea.jpg" width="240"></td><td>Request: small category icons matching the filters</td><td>Tinted corner icon on each tile</td></tr>
<tr><td><img src="record/reported/twoLineTitle.jpg" width="240"></td><td>Inventory title on two lines, unlike the other tabs</td><td>Shortened to "My Inventory"</td></tr>
<tr><td><img src="record/reported/askFieldLabel.jpg" width="240"></td><td>The "Ask about this dish" label spilled out of its field</td><td>Borderless fields keep labels inside</td></tr>
<tr><td><img src="record/reported/licencesScreen.jpg" width="220"></td><td>Credits opened a list of code library names that mean nothing to users</td><td>Plain Credits page first, licences behind a link</td></tr>
<tr><td><img src="record/reported/longResultsHeader.jpg" width="240"></td><td>Too much text before the results</td><td>One summary line</td></tr>
</table>

Fixed without a picture:

- Listening beeps repeated non-stop in hands-free mode, and "finish" and "repeat" were not heard. Beeps are muted on the right channel and many more words are understood, for example قدم and ارجع.
- Dark outlines around chips, tabs and the mic were softened.
- Tabs and filter chips gained the same warm shadow as the cards.
- Category chips stay on "In my kitchen" so the screen keeps its shape.
- The shopping list button moved beside the mic because it shifted the header drawing.
- Server: recipes failed to load when asked for several things at once, and long lists were cut off.
- A crash when leaving a recipe before its ingredients were translated.
- Questions to the assistant are capped at the length the server accepts.
- The notification bell had no name and sat on the wrong side in Arabic.
- French and Arabic text of 205 recipes proofread.

Other pictures of changes:

<table>
<tr><td><img src="record/history/ingredientPicturesBefore.jpg" width="330"></td><td><img src="record/history/ingredientPicturesAfter.jpg" width="330"></td></tr>
<tr><td>Ingredient pictures before the gaps were filled</td><td>The 58 realistic pictures added</td></tr>
</table>

<table>
<tr><td><img src="record/history/greenTicksInventory.jpg" width="220"></td><td><img src="record/history/shoppingListMoved.jpg" width="220"></td><td><img src="record/history/forkPlaceholders.jpg" width="220"></td><td><img src="record/history/discoveryDishPhotos.jpg" width="220"></td></tr>
<tr><td>Green ticks and plus signs (28 Dec)</td><td>One colour, icons, shopping list by the mic (29 Dec)</td><td>Recipes with no picture (28 Dec)</td><td>Dish photos (29 Dec)</td></tr>
</table>

<table>
<tr><td><img src="record/history/scannerFirstVersion.jpg" width="240"></td><td><img src="record/history/scannerRebuilt.jpg" width="240"></td></tr>
<tr><td>Scanner, first version: percentages, crowded labels</td><td>Rebuilt: "Recognised" in words, labels off the food</td></tr>
</table>

<table>
<tr><td><img src="record/history/headersUnified.jpg" width="450"></td></tr>
<tr><td>The four tab headers after they were made identical</td></tr>
</table>

### 7.6 In-between versions

States the app passed through on the way, taken during the work.

<table>
<tr><td><img src="record/history/baselineSignUp.jpg" width="200" alt="baselineSignUp"></td><td><img src="record/history/baselineDemoScreens.jpg" width="330" alt="baselineDemoScreens"></td><td><img src="record/history/firstPassCookSheet.jpg" width="200" alt="firstPassCookSheet"></td></tr>
<tr><td>Sign-up in the build tagged on 24 Dec</td><td>Original with the test server</td><td>First pass cook sheet: selected chips unreadable, fixed the same day</td></tr>
</table>

<table>
<tr><td><img src="record/history/firstPassResults.jpg" width="200" alt="firstPassResults"></td><td><img src="record/history/chefPortraits.jpg" width="280" alt="chefPortraits"></td><td><img src="record/history/chefProfile.jpg" width="200" alt="chefProfile"></td></tr>
<tr><td>First pass results</td><td>Candidate faces for the demo chefs</td><td>Chef page before the "verified" badge was removed</td></tr>
</table>

<table>
<tr><td><img src="record/history/warmSignUp.jpg" width="200" alt="warmSignUp"></td><td><img src="record/history/warmDiscovery.jpg" width="200" alt="warmDiscovery"></td><td><img src="record/history/warmInventory.jpg" width="200" alt="warmInventory"></td><td><img src="record/history/dishPhotoRecipe.jpg" width="200" alt="dishPhotoRecipe"></td></tr>
<tr><td>Sign-up with four fields, 26 Dec</td><td>Discovery, 26 Dec</td><td>Inventory, 26 Dec</td><td>First real dish photo</td></tr>
</table>

<table>
<tr><td><img src="record/history/discoveryBeforeSignUpChange.jpg" width="200" alt="discoveryBeforeSignUpChange"></td><td><img src="record/history/recipeInfoPanel.jpg" width="200" alt="recipeInfoPanel"></td><td><img src="record/history/ingredientFallbackPictures.jpg" width="200" alt="ingredientFallbackPictures"></td><td><img src="record/history/phoneRecipeSteps.jpg" width="200" alt="phoneRecipeSteps"></td></tr>
<tr><td>Discovery, 28 Dec</td><td>Facts joined into one panel</td><td>Green removed, one colour</td><td>Recipe on the real phone</td></tr>
</table>

<table>
<tr><td><img src="record/history/handsFreeBefore.jpg" width="200" alt="handsFreeBefore"></td><td><img src="record/history/askChefKitEmpty.jpg" width="200" alt="askChefKitEmpty"></td><td><img src="record/app/after/inventoryOwned.jpg" width="200" alt="categoryIconsInventory"></td><td><img src="record/render/inventory_arabicDark.jpg" width="220" alt="inventoryDark"></td></tr>
<tr><td>Hands-free before the voice fixes</td><td>Assistant before a question</td><td>Category icons on tiles and filters</td><td>Dark mode, Arabic</td></tr>
</table>

<table>
<tr><td><img src="record/history/googleButtonBefore.jpg" width="280" alt="googleButtonBefore"></td><td><img src="record/history/profileWithCredits.jpg" width="200" alt="profileWithCredits"></td><td><img src="record/history/openDoodlesDark.jpg" width="320" alt="openDoodlesDark"></td></tr>
<tr><td>Google button without its logo</td><td>Credits replaces Licences</td><td>Drawings recoloured for dark mode</td></tr>
</table>

### 7.7 Data, server and engineering

| Change | Why |
|---|---|
| Recipes 97 → 176 → 479 → 40,234 on the server | A real choice of dishes |
| 303 Food.com recipes filtered (no pork or alcohol words) and machine translated | Halal preference and three languages. A word filter is not certification |
| Server moved to our own Vercel project with a new Supabase database | The old server belonged to someone else and its database was gone |
| Server holes closed: emails and device tokens exposed, any user able to edit any recipe | Privacy and security |
| Database tables closed to the public key | Privacy |
| 25 demo chefs on the live database: 5 labelled parodies with cartoon avatars, 20 invented people | A full chef page for the demo without using real people's names or photos. Removable |
| Assistant key kept on the server, not on phones | Privacy, no setup for users |
| Automated tests grown from 78 to 281, including accessibility. All pass when run one file at a time; run together, one can fail on a locked test database | Catch regressions |
| App version raised from 1.0.0 to 1.11.0 | So testers can tell builds apart |

## 8. Screen by screen, before and after

"Before" is the original published design, from the repository's `screenshots` folder, where it has the screen. For onboarding, the cook sheet, search, recipe steps, favourites and notifications it is the build tagged on 24 December, run on an emulator with a test server. "After" is the app on 30 December: most shots are version 1.11.0 with the same test server, and Discovery, the cook sheet and the chefs are version 1.12.1 with the live server. Pictures marked *drawn* come from the app's code through the test renderer (`test/helpers/render_screens.dart`) with sample data, not from a device.

### Onboarding

Stock photo and "thousands of recipes" became bundled ingredient pictures and an accurate sentence, in three languages.

<table>
<tr><td><img src="record/app/before/onboarding.jpg" width="230" alt="onboarding"></td><td><img src="record/app/after/onboarding.jpg" width="230" alt="onboarding"></td></tr>
<tr><td>Before</td><td>After</td></tr>
</table>

### Sign-up

Four fields became two, the name moved to the next step, Google sign-in was added. The "before" picture is the original red and orange design, from the repository's `screenshots` folder; the build tagged at the start of the project already had a white version of this form (section 7.6).

<table>
<tr><td><img src="record/history/originalSignUp.jpg" width="230" alt="auth"></td><td><img src="record/app/after/auth.jpg" width="230" alt="auth"></td></tr>
<tr><td>Before: the original design</td><td>After</td></tr>
</table>

### Discovery

Search first, then chefs, categories, several recipe rows and an endless list replace a chef strip and two short rows. Cards show a picture, a real time and a level.

<table>
<tr><td><img src="record/original/discovery.jpg" width="230" alt="discovery"></td><td><img src="record/app/after/discovery.jpg" width="230" alt="discovery"></td><td><img src="record/app/after/discoveryEndless.jpg" width="230" alt="discoveryEndless"></td><td><img src="record/app/after/discoveryMore.jpg" width="230" alt="discoveryMore"></td></tr>
<tr><td>Before</td><td>After</td><td>Further down</td><td>Endless list</td></tr>
</table>

### Inventory

Large cards with their own Add or Delete buttons became a three-column grid where the whole tile toggles. Voice, shopping list, category icons and the scanner are reachable from here.

<table>
<tr><td><img src="record/original/inventory.jpg" width="230" alt="inventory"></td><td><img src="record/app/after/inventory.jpg" width="230" alt="inventory"></td><td><img src="record/app/after/inventoryOwned.jpg" width="230" alt="inventoryOwned"></td></tr>
<tr><td>Before</td><td>After</td><td>Four items added</td></tr>
</table>

### Cook

"Generate Recipe" with a slider and an unexplained grey button became "What can I cook?" with a stepped slider, the chosen ingredients and "use soon".

<table>
<tr><td><img src="record/app/before/cookSheet.jpg" width="230" alt="cookSheet"></td><td><img src="record/app/after/cookSheet.jpg" width="230" alt="cookSheet"></td></tr>
<tr><td>Before</td><td>After</td></tr>
</table>

### Loading

The original showed four step messages that never moved past "Analyzing your ingredients", and offered no way out. The chosen ingredients now gather in a bowl, one sentence says what is happening, a message changes if the search is slow, and Cancel goes back.

<table>
<tr><td><img src="record/app/before/loading.jpg" width="230" alt="before"></td><td><img src="record/app/after/loading.jpg" width="230" alt="after"></td></tr>
<tr><td>Before (drawn from the 24 December code)</td><td>After</td></tr>
</table>

### Results

The original put every picked ingredient in a long block above the results. It is now one line, and each result says how many of its ingredients you have.

<table>
<tr><td><img src="record/original/results.jpg" width="230" alt="before"></td><td><img src="record/app/after/results.jpg" width="230" alt="after"></td></tr>
<tr><td>Before</td><td>After</td></tr>
</table>

### Recipe

"14m" and "0 calories" became readable durations, a level and one panel of facts.

<table>
<tr><td><img src="record/original/recipe.jpg" width="230" alt="recipe"></td><td><img src="record/app/after/recipe.jpg" width="230" alt="recipe"></td></tr>
<tr><td>Before</td><td>After</td></tr>
</table>

### Recipe, ingredients and steps

Owned and missing ingredients are marked with swaps, steps can be ticked, and two ways to get help sit above them.

<table>
<tr><td><img src="record/app/before/recipeSteps.jpg" width="230" alt="recipeSteps"></td><td><img src="record/app/after/recipeSteps.jpg" width="230" alt="recipeSteps"></td></tr>
<tr><td>Before</td><td>After</td></tr>
</table>

### Search

The original had no time filter (audit row 6). Search now asks the server, filters by time and finds chefs. The pictures show the original before typing and the new page with results.

<table>
<tr><td><img src="record/app/before/search.jpg" width="230" alt="search"></td><td><img src="record/history/searchLargeCatalogue.jpg" width="230" alt="searchLargeCatalogue"></td></tr>
<tr><td>Before</td><td>After</td></tr>
</table>

### Favourites

The empty state gained a drawing and the page shares the tab header.

<table>
<tr><td><img src="record/app/before/favourites.jpg" width="230" alt="favourites"></td><td><img src="record/app/after/favourites.jpg" width="230" alt="favourites"></td></tr>
<tr><td>Before</td><td>After</td></tr>
</table>

### Profile

Settings are grouped in one card; "Make it yours" and Credits are new.

<table>
<tr><td><img src="record/original/profile.jpg" width="230" alt="profile"></td><td><img src="record/render/profile.jpg" width="230" alt="profile"></td></tr>
<tr><td>Before</td><td>After (drawn, signed in)</td></tr>
</table>

### Notifications

<table>
<tr><td><img src="record/app/before/notifications.jpg" width="230" alt="notifications"></td><td><img src="record/render/notifications.jpg" width="230" alt="notifications"></td></tr>
<tr><td>Before</td><td>After (drawn, signed in)</td></tr>
</table>

### Chef page

The "verified" badge that every chef had is gone, and the page follows the new identity.

<table>
<tr><td><img src="record/original/chefPage.jpg" width="230" alt="before"></td><td><img src="record/chefs/gordonRamsalt.jpg" width="230" alt="after"></td></tr>
<tr><td>Before</td><td>After</td></tr>
</table>

### Email code

The full red screen became the same light layout as the rest, translated and readable.

<table>
<tr><td><img src="record/original/emailCode.jpg" width="230" alt="before"></td><td><img src="record/render/verifyEmail.jpg" width="230" alt="after"></td></tr>
<tr><td>Before</td><td>After (drawn)</td></tr>
</table>

### Inventory in Arabic

The buttons still said "Add" in English; the screen is now fully translated and mirrored.

<table>
<tr><td><img src="record/original/arabic.jpg" width="230" alt="before"></td><td><img src="record/render/inventory_arabicDark.jpg" width="230" alt="after"></td></tr>
<tr><td>Before</td><td>After (drawn, dark mode)</td></tr>
</table>

### Screens that did not exist before

<table>
<tr><td><img src="record/app/after/cooking.jpg" width="230" alt="cooking"></td><td><img src="record/render/comfort.jpg" width="230" alt="comfort"></td><td><img src="record/render/shopping.jpg" width="230" alt="shopping"></td><td><img src="record/render/companion.jpg" width="230" alt="companion"></td></tr>
<tr><td>Hands-free cooking</td><td>Make it yours (drawn)</td><td>Shopping list (drawn)</td><td>Ask ChefKit (drawn)</td></tr>
</table>

Fridge scanner (drawn, with the sample photo):

<table>
<tr><td><img src="record/render/scanner.jpg" width="230" alt="scanner"></td><td><img src="record/render/scannerReview.jpg" width="230" alt="scannerReview"></td><td><img src="record/render/scannerDone.jpg" width="230" alt="scannerDone"></td></tr>
<tr><td>Start</td><td>Review</td><td>Added</td></tr>
</table>

### The chefs and what they cook

The live database has 25 demo chefs: five parodies with cartoon avatars, labelled "Parody chef", and 20 invented people. Each owns recipes that fit their speciality.

<table>
<tr><td><img src="record/chefs/allChefs.jpg" width="200" alt="allChefs"></td><td><img src="record/chefs/gordonRamsalt.jpg" width="200" alt="gordonRamsalt"></td><td><img src="record/chefs/oumWalima.jpg" width="200" alt="oumWalima"></td><td><img src="record/chefs/samiraTabkha.jpg" width="200" alt="samiraTabkha"></td></tr>
<tr><td>All chefs</td><td>Gordon Ramsalt: steak, grills, meat</td><td>Oum Walima: Algerian, couscous</td><td>Samira Tabkha: semolina, sweets</td></tr>
</table>

<table>
<tr><td><img src="record/chefs/jamieOlive.jpg" width="200" alt="jamieOlive"></td><td><img src="record/chefs/saltBey.jpg" width="200" alt="saltBey"></td><td><img src="record/chefs/gordonAbout.jpg" width="200" alt="gordonAbout"></td><td><img src="record/chefs/oumAbout.jpg" width="200" alt="oumAbout"></td></tr>
<tr><td>Jamie Olive: quick dinners</td><td>Salt Bey: barbecue</td><td>Bio under About</td><td>Bio under About</td></tr>
</table>

### Other screens in their current state (drawn)

<table>
<tr><td><img src="record/render/login.jpg" width="230" alt="login"></td><td><img src="record/render/verifyEmail.jpg" width="230" alt="verifyEmail"></td><td><img src="record/render/allChefs.jpg" width="230" alt="allChefs"></td><td><img src="record/render/chefProfile.jpg" width="230" alt="chefProfile"></td></tr>
<tr><td>Sign in</td><td>Email code</td><td>All chefs</td><td>Chef page</td></tr>
</table>

<table>
<tr><td><img src="record/render/personalInfo.jpg" width="230" alt="personalInfo"></td><td><img src="record/render/security.jpg" width="230" alt="security"></td><td><img src="record/render/myRecipes.jpg" width="230" alt="myRecipes"></td><td><img src="record/render/editRecipe.jpg" width="230" alt="editRecipe"></td></tr>
<tr><td>Personal info</td><td>Security</td><td>My recipes</td><td>Recipe editor</td></tr>
</table>

### Arabic with dark mode, and French at 160% text (drawn)

<table>
<tr><td><img src="record/render/discovery_arabicDark.jpg" width="170" alt="discovery_arabicDark"></td><td><img src="record/render/inventory_arabicDark.jpg" width="170" alt="inventory_arabicDark"></td><td><img src="record/render/recipeDetails_arabicDark.jpg" width="170" alt="recipeDetails_arabicDark"></td><td><img src="record/render/comfort_arabicDark.jpg" width="170" alt="comfort_arabicDark"></td><td><img src="record/render/profile_arabicDark.jpg" width="170" alt="profile_arabicDark"></td><td><img src="record/render/cooking_arabicDark.jpg" width="170" alt="cooking_arabicDark"></td></tr>
<tr><td>Discovery</td><td>Inventory</td><td>Recipe</td><td>Make it yours</td><td>Profile</td><td>Cooking</td></tr>
</table>

<table>
<tr><td><img src="record/render/discovery_large.jpg" width="170" alt="discovery_large"></td><td><img src="record/render/inventory_large.jpg" width="170" alt="inventory_large"></td><td><img src="record/render/recipeDetails_large.jpg" width="170" alt="recipeDetails_large"></td><td><img src="record/render/comfort_large.jpg" width="170" alt="comfort_large"></td><td><img src="record/render/profile_large.jpg" width="170" alt="profile_large"></td><td><img src="record/render/cooking_large.jpg" width="170" alt="cooking_large"></td></tr>
<tr><td>Discovery</td><td>Inventory</td><td>Recipe</td><td>Make it yours</td><td>Profile</td><td>Cooking</td></tr>
</table>


## 9. HCI principles and disciplines

### 9.1 Disciplines involved

| Discipline | Where it shows in ChefKit |
|---|---|
| Computer science | App, server, database, recognition models |
| Cognitive psychology | Recognition over recall, fewer choices at once, one step at a time |
| Ergonomics and human factors | Touch target size, one-handed bar, use with wet hands, kitchen distance reading |
| Visual and graphic design | Colour, type, hierarchy, pictures |
| Linguistics and localisation | English, French, Arabic, right to left, Algerian words for voice |
| Sociology and culture | Algerian dishes, pork and alcohol filtered out |
| Artificial intelligence | Fridge recognition and the assistant, with the user confirming |
| Ethics | Consent before a photo leaves the phone, honest labels, no invented ratings |

### 9.2 Nielsen's ten heuristics

| Heuristic | How ChefKit applies it |
|---|---|
| 1. Visibility of system status | Slow searches say so and can be cancelled; offline notice; scanner states |
| 2. Match between system and the real world | Real cooking times; "What can I cook?"; "Not sure, please check" instead of percentages |
| 3. User control and freedom | Cancel, close buttons, Back leaves the scan review first. **Exception:** removing an ingredient has no Undo any more; tap it again to restore |
| 4. Consistency and standards | Same header on every tab, one filter pattern, fonts and colours shared with the website |
| 5. Error prevention | Confirm before discarding a recipe; unsure scan items start unticked; time limit enforced |
| 6. Recognition rather than recall | Ingredient pictures, category icons, labelled "Cook", saved pantry |
| 7. Flexibility and efficiency of use | Voice, wave, the time slider, Google sign-in, beginner and expert, simple layout |
| 8. Aesthetic and minimalist design | Unknown values hidden, dead buttons removed, fewer control rows |
| 9. Help users recognise and recover from errors | Plain messages with a retry; failed favourite reverts; illustrated error screens |
| 10. Help and documentation | Cooking words explained, swaps, Ask ChefKit |

### 9.3 Shneiderman's eight golden rules

| Rule | Example |
|---|---|
| Strive for consistency | One header, one card style, one button shape |
| Seek universal usability | Three languages, text sizes, hands-free mode |
| Offer informative feedback | Tile ticks at once, bowl fills while loading |
| Design dialogs to yield closure | Scan ends with "added to your kitchen" and a next action |
| Prevent errors | Confirmations, unticked uncertain items |
| Permit easy reversal of actions | Toggle tiles again; Undo in the shopping list |
| Keep users in control | Nothing is added by the AI without confirmation |
| Reduce short-term memory load | One cooking step, ticked steps, pantry remembered |

### 9.4 Norman's principles

| Principle | Example |
|---|---|
| Visibility | The main action is the large central flame |
| Feedback | Ticks, borders, vibration, spoken alerts |
| Affordance and signifiers | Filled buttons for main actions, plus and tick marks, Google logo |
| Mapping | Back and Next sit left and right, mirrored in Arabic |
| Constraints | The time slider stops only at useful times; question length capped |
| Conceptual model | Kitchen → Cook → Recipe → Step by step |

### 9.5 Gestalt and layout

| Law | Example |
|---|---|
| Proximity | Time, level and servings grouped in one panel |
| Similarity | Every ingredient is the same tile; categories share a colour |
| Common region | White cards on cream |
| Figure and ground | Shadows lift cards and tabs |
| Continuity | Wave edge leads from picture to facts; sideways rows |
| Hierarchy | Heading, supporting line, one main button |

### 9.6 Motor and cognitive laws

| Law | Example |
|---|---|
| Fitts's law | The whole tile is the target; targets of at least 48 dp; large centre button |
| Hick's law | Seven stops replaced 23 ten-minute stops |
| Miller's law and chunking | Ingredients by category, recipes in named rows, steps one at a time |
| Jakob's law | Standard bottom navigation, search field and Google button |
| Aesthetic-usability effect | The warmer look, still to be tested |

### 9.7 Usability (ISO 9241-11)

| Measure | How to measure it in the team's test |
|---|---|
| Effectiveness | Tasks completed without help |
| Efficiency | Time and number of taps |
| Satisfaction | Ease 1 to 7, System Usability Scale |

The code paths and tests behind the principles are listed in [HCI_PRINCIPLES.md](HCI_PRINCIPLES.md). That file was written on 26 December, so its colour ratios and its mention of Undo in the inventory are older than the current app.

## 10. Accessibility and people with disabilities

### Barriers and what the app offers

| Need | Barrier | What ChefKit does | Not yet verified |
|---|---|---|---|
| Low vision | Small text, weak contrast | Three text sizes on top of the phone's, high contrast setting, layouts tested at large text | Use with real users |
| Blindness | Unlabelled controls | Spoken labels, read order follows the layout, photo information also in a list | TalkBack on a phone |
| Colour blindness | Meaning in colour only | Words, icons and line style go with colour | |
| Motor impairment, dirty hands | Small targets, scrolling | 48 dp targets, voice commands, hand wave, two large buttons | Recognition accuracy in a kitchen |
| Hearing | Sound-only alerts | Vibration and screen flash | |
| Cognitive and attention | Busy screens | Simple layout, one step at a time, cooking words explained, "Less movement" | With real users |
| Sensitivity to motion | Endless animation | Stops after five seconds, respects reduced motion, flash under three per second | |
| Language | English only | Arabic with right-to-left layout, French, English | Some tags stay in English; machine translation has errors |

### Tools and guidelines used

| Tool or guideline | Used for | Result |
|---|---|---|
| WCAG 2.1 and 2.2 | Reference for contrast, targets, labels, motion | Partial, see below |
| Flutter accessibility guideline tests (contrast, 48 dp targets, labelled targets) | 17 screens in English light and dark and Arabic light and dark, plus Arabic at 200% | 24 December: 20 passed, 40 failed (some from the test setup); 60 passed after fixes. 30 December, version 1.11.0: all accessibility tests pass |
| Own contrast sampler at phone resolution | Thin Arabic strokes | Added 26 December |
| Android accessibility tree (uiautomator) on an emulator | Control names | Every control named |

Passing automated checks is not WCAG conformance, and no level is claimed.

### A known failure to decide on

Brand colours were restored to their exact values on 29 December. Against WCAG 1.4.3 (4.5:1 for normal text):

| Pair | Ratio |
|---|---|
| Brand red `#FF4C5A` text on white | 3.26 |
| White on brand red buttons | 3.26 |
| White on the orange end of a button `#FF914D` | 2.23 |
| Muted text on cream | 6.02 |
| Red text with High contrast on | 8.30 |
| Dark theme muted text | 7.88 |

The accessibility tests no longer hold text in or on the brand red and orange to the rule. An evaluator will find this. Options: keep the identity and present High contrast as the accommodation (weaker, because users must find the setting), or darken text and button fills by default.

### Problems found while making this record

Seen in the drawn screens on 30 December and fixed in version 1.12.2.

| Screen | Problem | Fix | Guideline |
|---|---|---|---|
| Discovery, French at 160% text | "Chefs recommandés" broke in the middle of the word | "See all" moves below the title when there is no room | WCAG 1.4.4, resize text |
| Search fields, French at 160% text | The hint was cut off | The hint may take two lines | WCAG 1.4.4 |

The automated tests had passed on these screens because they do not check how words wrap.

### Not done

TalkBack and Accessibility Scanner on a phone, dark mode and large text on a phone, and any session with people with disabilities.

## 11. AI tools

The course asks which tools were used, for what, and how their output was checked and changed.

| Tool | Purpose | How its output was checked or adapted |
|---|---|---|
| Claude Code (Anthropic) | Read the code, audit usability, implement changes, write tests and documents | Mohaned reviewed builds on an emulator and a phone and sent corrections (below); automated tests |
| Antigravity agent | Scanner research, benchmark and first version | Scanner screens, privacy steps and translations rewritten afterwards |
| Google Gemini (inside the app) | Recognise food in a photo | The user confirms every item. Accuracy not measured |
| Groq (inside the app) | Answer cooking questions | The app warns that answers can be wrong |
| YOLO11n and YOLO-World (on the phone) | Recognition without internet | Measured on 18 held-out photos |
| NLLB-200 on Kaggle | French and Arabic recipes | 205 of the first 303 proofread. The 40,000 are not; some are wrong |
| AI-assisted heuristic evaluation (team, website) | List usability problems | Grouped and compared with the user test |
| thispersondoesnotexist.com | Faces for invented demo chefs | Adults only, chosen by eye |
| Image search (not a generator) | Dish photos | Picked by eye. **No open licence**, so replace before any release |

### Examples of review changing the AI's output

| Mohaned's review | What changed |
|---|---|
| Keep the old bar's raised flame and round corners | Restored |
| The new interface is soulless | Warmer identity based on the website |
| These database pictures are not the recipe | Borrowed stock photos removed, real ones added |
| The voice mode beeps non-stop and misses words | Beeps muted, vocabulary widened |
| Only the brand colours | Darker red and green removed |
| I asked for tens of thousands of recipes | The first answer had delivered 303; the 40,234 import was then built |
| Three rows of filters | Control rows reduced |
| Use a computer vision model, not a large language model, on the phone | YOLO models used |

## 12. The advanced feature: fridge scanner

The user takes or chooses one photo. A model returns food names with boxes, the app draws labels on the photo and lists them, and the user unticks, renames or adds before saving. It is augmented photo review. It is **not** live tracked AR, so do not call it that in the video.

<table>
<tr><td><img src="record/history/scannerRebuilt.jpg" width="250"></td></tr>
<tr><td>Review step with the sample photo (its labels were placed by hand, no model ran)</td></tr>
</table>

| HCI concern | Design answer |
|---|---|
| Trust | Words ("Recognised", "Not sure, please check"), no percentages |
| Error prevention | Uncertain items start unticked |
| Control | Nothing saved before confirming; manual entry unchanged |
| Privacy | Asks before the first photo is sent, names who receives it; on-phone option sends nothing |
| Error recovery | Separate messages for network, time limit, busy service, bad key and empty photo |

On-phone model results on 18 photos that played no part in choosing it:

| Scanner | Precision | Recall | F1 | Size |
|---|---|---|---|---|
| First (30 foods) | 0.22 | 0.16 | 0.19 | 51 MB |
| Final (65 foods) | 0.44 | 0.33 | 0.38 | 62 MB |

It still misses about two ingredients in three, so the online option is better when allowed. Gemini has not been benchmarked. Details: [ar/RESEARCH.md](ar/RESEARCH.md), [ar/BENCHMARKS.md](ar/BENCHMARKS.md), [ar/LIMITATIONS.md](ar/LIMITATIONS.md).

Expected effort for eight items is about 50 actions by hand and 5 to 10 with the scanner. These are counts from walking through the screens, not user data.

## 13. Reflection

Draft answers from the record. The team should rewrite them in its own words.

**What was most challenging?** Keeping the brand's look while meeting accessibility rules (section 10); a server and database that had stopped working before the project began; recognition on the phone that is still weak; and pictures and translations at the scale of thousands of recipes.

**Which heuristics and guidelines were prioritised?** Visibility of status, match with the real world, error prevention, recognition over recall and consistency, because the audit's severity 3 and 4 problems fell there, plus WCAG contrast, target size and labels.

**What changed because of feedback?** From the website test: the features of section 7.3. From developer review: sections 7.2 and 7.5. From user testing of the app: nothing yet.

## 14. Course checklist and what is left

| Checklist item | State |
|---|---|
| 1. Group of 4 to 6 | Four members, names to add here |
| 2. Website, at least 3 pages | Another member's part |
| 3. App, at least 3 screens | Met |
| 4. Usability testing | **Website only. The app still needs it** |
| 5. Accessibility tools | Automated tests done; phone tools still to run |
| 6. People with disabilities | Addressed in design (section 10); no participants yet |
| 7. Advanced features | Fridge scanner, voice and wave control, assistant |
| 8. Video | To produce, 15 minutes at most |

### What the video must cover, and where it is here

| Required in the video | Section | Ready |
|---|---|---|
| Project name and member names | Title, 2 | Names missing |
| Target audience and problem | 1 | Yes, to confirm by research |
| User research | 5 | Website test only |
| 2 to 4 personas | 5 | No |
| Usability tests and heuristics | 5, 6, 10 | Heuristics yes, app tests no |
| Accessibility tools | 11 | Yes |
| Prototype demonstration | 8 | App yes; website by another member |
| Advanced features | 13, 7.1 | Yes |
| Reflection: challenge, heuristics, changes | 14 | Draft |
| AI tools: purpose, checking, adaptation | 12 | Yes |

Before 3 January:

- [ ] Run the usability test on the app and record results in section 5.
- [ ] Write two to four personas.
- [ ] Decide about the contrast of the brand colours.
- [ ] Try TalkBack, the camera scan, voice and wave on a phone.
- [ ] Spot-check the French and Arabic recipes that will appear in the video.
- [ ] Add member names, confirm registration and the same lab instructor.
- [ ] Script and record the video.

Before any public release: replace the unlicensed dish photos, and settle the licence of the recognition models (GPL/AGPL).

## Appendix A: every request and its result

Every change request made to the AI tools for this project, rewritten in plain words, in order. It is the record of the review rounds behind sections 7 and 12.

| Date | Request | Result |
|---|---|---|
| 24 Dec | Start the HCI tasks: UI and UX, principles, accessibility, AI/AR fridge scanner | Baseline tagged, audit, first redesign merged |
| 24 Dec | Research, benchmark and build the fridge scanner | Phases 1 to 4 in `docs/hci/ar` |
| 24 Dec | Keep the old bar's raised centre button and round corners | Restored |
| 24 Dec | The website changed; why are there no recipe pictures? | Explained: the data had none. Stock photos added |
| 24 Dec | Enlarge the data: recipes, ingredients, about 20 chefs | 176 recipes, 151 ingredients, 20 invented chefs |
| 24 Dec | Give chefs faces and between 2 and 25 recipes each | Done with generated faces |
| 24 Dec | Find the old dataset, or another one, filter, translate, add images | 303 Food.com recipes, translated on Kaggle |
| 24 Dec | Finish all remaining tasks, make the interface very good and the scanner work | Scanner rebuilt, account and recipe screens, accessibility tests |
| 25 Dec | Build the website's missing features, starting with voice | Hands-free cooking, then settings, timers, swaps, shopping list, assistant |
| 26 Dec | The new interface is soulless; make it lively like the website | Warmer colours, banner, pictures, movement |
| 26 Dec | Finish the gap with the website | 42 dish photos, Outfit and Tajawal, motion tests |
| 28 Dec | Run it on the emulator, then on a real phone to try the scanner | Running on both |
| 28 Dec | Add Google sign-in; ask for the name after email and password; guest button must not overlap | All done |
| 28 Dec | List which ingredient pictures are real and which are drawn | 94 real, 59 not |
| 28 Dec | Use the supplied pictures | All 153 ingredients now have a realistic picture |
| 28 Dec | Scanning should also work on the phone with a vision model, depending on the phone | YOLO-World option, chosen in the scanner |
| 28 Dec | Soften the picture edge, fix card widths and spacing, add separators, stop the voice beeps, remove black outlines | Wave edge, panel, beeps muted, soft borders |
| 28 Dec | Add close buttons to the banner and server notice; try a better scanner model; raise version numbers | All done, version 1.1.0 |
| 28 Dec | Shorter "listening" hint; understand many more words in all languages | Done |
| 28 Dec | Give tabs and chips the same shadow as the rest | Done |
| 29 Dec | Why does the server still fail? Use the new database and host our own server | Server on Vercel |
| 29 Dec | "Find my dish" loses the navigation bar; tone down the plus; only the brand colours | Fixed in version 1.1.2 |
| 29 Dec | Use drawn characters for errors and empty states | Open Doodles added |
| 29 Dec | The recipe pictures do not match the recipes | Borrowed photos removed, then a real photo for each bundled recipe |
| 29 Dec | Put the cooking assistant in the app with a Groq key held by the server | Done |
| 29 Dec | The removal message pushes the Cook button | Message removed |
| 29 Dec | The catalogue should have tens of thousands of recipes, translated, filtered, with pictures | 40,234 recipes in the database, French and Arabic |
| 29 Dec | Three rows of filters are too much | Control rows reduced |
| 29 Dec | Reload the app after every change | Done from then on |
| 29 Dec | Centre the pictures and keep tile heights equal | Done |
| 29 Dec | Small category icons on tiles and a drawing behind each title | Done |
| 29 Dec | Keep the Inventory title on one line; Discovery's header differs from the others | Both fixed |
| 29 Dec | The licences screen makes no sense | Credits page |
| 29 Dec | Keep the category chips in "In my kitchen" | Done |
| 29 Dec | Move the shopping list icon; it shifts the drawing | Moved beside the mic |
| 29 Dec | Too much text before the results | One summary line |
| 29 Dec | Finish Google sign-in and show the Google logo | Done |
| 29 Dec | Hide developer settings from Profile | Done |
| 29 Dec | Break up the run of recipe cards; put chefs first | New Discovery page |
| 29 Dec | Add fun chef accounts | 25 demo chefs on the live database: 5 obvious parodies and 20 invented people, with an undo |
| 30 Dec | Document everything done in the project, with pictures, and the HCI side | This file |
| 30 Dec | Search above the chefs; keep the slider; replace pictures with the old header; leave the website out; show the chefs | Done, version 1.12.1 |
| 30 Dec | The new chefs have no bio | Bio shown on chef pages |

## Appendix B: every commit

201 commits in the app repository from the baseline to version 1.12.2 (merge commits left out), oldest first.


### 24 Dec

- `bd37796` chore(hci): bundle recipe catalogue and add a demo server for tests while the backend is down
- `e4a6e1f` docs(hci): add Phase 1 research comparing fridge scanner AI/AR approaches
- `dd0964a` docs(hci): add comparative usability evaluation protocol
- `9a47489` chore(deps): refresh lockfile for Flutter 3.41.7
- `39f7465` feat(design): readable brand colours, durations and new strings in en, fr and ar
- `be0f218` feat(recipes): match recipes to the pantry and read the bundled catalogue
- `394f8a3` fix(inventory): keep the pantry between launches
- `1cd4f6b` fix(recipes): revert failed favourites, fall back when offline, filter search by time
- `f5ea5aa` feat(ui): shared state, card and navigation components with accessible targets
- `b46fde1` feat(inventory): one tappable grid with kitchen tab, undo and search
- `1178fb6` feat(cook): cancellable search, match counts and checkable steps
- `6bec9ce` feat(discovery): honest states, search suggestions and localized onboarding
- `af0741c` docs(hci): add Phase 4 HCI justification covering all 8 usability principles
- `f06e62c` chore(scanner): add camera, permission_handler, image dependencies and platform camera permissions
- `74bbcdf` docs(hci): baseline, audit, changes, accessibility and AI usage
- `891abdc` docs: explain offline recipes and the test server
- `024880b` docs(hci): add Phase 2 empirical benchmark report and model comparison visualizations
- `ac5030c` feat(scanner): add fridge scanner domain models, normalizer, Gemini vision service, and cubit
- `9f557ec` feat(scanner): add scanner page, spatial overlay, inventory entry point and tests
- `8dbee15` fix(cook): readable selected chips and no zero-match results
- `572a434` docs(hci): before and after screenshots from the emulator
- `d167f8f` docs(hci): note which screens lack evidence
- `bb211ae` docs(hci): add implementation, limitations, AI log; polish overlay and screenshots
- `b369fbe` feat(ui): bring back the raised cook flame and visible rounded corners
- `38b062a` feat(recipes): show the website's stock dish photos when a recipe has none
- `cff632b` feat(data): 176 recipes, 57 more ingredients and 20 invented demo chefs
- `16a5b4b` feat(demo): portraits and varied recipe counts for chefs, real cards on chef pages
- `ab9c0bb` feat(data): 303 Food.com recipes with photos and French and Arabic translations
- `6e91520` feat(l10n): wording for account, recipe editing, chefs and verification in en, fr and ar
- `dd3c946` fix(theme): text and outlined buttons readable in light and dark
- `8b54f3d` fix(ingredients): use SQL string quotes so ingredient names translate on every SQLite
- `cd6958a` fix(nav): named notifications button that follows the reading direction
- `5b42f60` feat(auth): translated email verification, larger links and a named password toggle
- `5ca3a78` feat(profile): one settings layout for guests and members, readable forms in dark mode
- `627e2f4` feat(chefs): labelled chef cards in a grid and no badge claiming every chef is verified
- `66b3c52` feat(recipes): translated recipe list and editor with a warning before losing changes
- `b3de2db` feat(notifications): translated list with clear unread and empty states
- `dc6e293` fix(scanner): keep food labels off the food when there is room
- `9eef8ee` test(accessibility): check every screen for contrast, tap size, labels and Arabic at 200% text
- `b3dddbb` feat(favourites): filter chips instead of an endless carousel, clearer empty states
- `51f42c2` fix(recipes): no crash when leaving a recipe before its ingredients are translated
- `c5c135a` fix(layout): words stay whole at large text in the pantry and profile, readable durations
- `2cd33c6` docs(hci): second round of findings, changes and automated accessibility results
- `cdda96c` docs(scanner): describe the scanner as built, its privacy steps and what is untested
- `a61226c` docs(readme): fridge scanner setup, accessibility checks and screen renders

### 25 Dec

- `45c9bac` feat(inventory): show the pantry gathered in a bowl with how close you are to cooking
- `fa7e491` fix(l10n): singular and plural forms for ready recipes
- `339cd3e` build: add text to speech and speech recognition for hands-free cooking
- `42bcd97` feat(cooking): understand next, back, repeat and stop in English, French and Arabic
- `3855783` feat(cooking): hands-free mode that reads each step and follows the cook's voice
- `dbafef0` docs(hci): describe hands-free cooking and what is still untested

### 26 Dec

- `19b92b5` feat(inventory): use the website's ingredient pictures and add merguez and beef strips
- `1ac2eb9` feat(accessibility): make it yours settings for text size, contrast, movement and timer flash
- `b63f09e` feat(cooking): step timers that keep running and alert by voice, vibration and flash
- `95456ae` feat(kitchen): ingredient swaps, shopping list and adding ingredients by voice
- `550ae58` docs(hci): map the website evaluation to what the app now does
- `934fc15` feat(recipes): hide dishes with foods to avoid and show how much work each takes
- `2cca243` feat(kitchen): mark food to use soon and offer a simpler layout
- `062fdf6` feat(cooking): explain cooking words to beginners and move on with a wave
- `6a81949` feat(cooking): ask ChefKit questions about the dish being cooked
- `ee4ad45` fix(layout): difficulty on its own line and use soon chips in one row
- `be3db12` docs(hci): record the remaining features carried over from the website
- `c9c7311` feat(theme): cream background, gradient pill buttons and shared motion widgets
- `c2a2e92` style(buttons): drop per screen shapes so the gradient matches the outline
- `5e6f611` feat(ui): gradient headings, warm glow and rounder search
- `8b47d2d` feat(recipes): taller photos with a coloured difficulty badge
- `a3a3a3d` feat(kitchen): floating food in the bowl and bouncier ingredient tiles
- `a2a64d8` feat(discovery): hero banner with floating food and cards that rise in
- `618f9fc` feat(onboarding): food on a plate on each page
- `8fcf93d` docs(hci): record the warmer look and its motion limits
- `225fe52` feat(recipes): show the website's own photos for its five Algerian dishes
- `1d2d6ba` build(fonts): convert the website's Outfit files for Flutter
- `d58dddd` style(type): set the app in Outfit like the website
- `58daf03` test(motion): cover floating food, rising cards and the ingredient bounce
- `f5e54c2` docs: note the Outfit typeface, bundled dish photos and motion tests
- `6b58423` test(recipes): check which photo a recipe cover picks
- `4ca4a56` docs(hci): say how far the movement has been checked
- `6aa0ca5` feat(assets): add the rest of the website's dish photos
- `705f66b` feat(recipes): match the website's dish photos to recipes by title
- `5127550` docs: describe which recipes use the bundled dish photos
- `d8edbdc` style(type): draw Arabic in Tajawal like the website
- `e95967e` test(a11y): check contrast, targets and labels in Arabic
- `b1e558d` chore(profile): drop an unused import
- `67b0cfa` docs(hci): redraw the screen pictures with the current fonts and photos
- `26985c1` docs(hci): list each principle with where it is applied and what shows it
- `dd59735` docs(hci): record the walk through the app on an emulator
- `b6286eb` fix(assets): credit the dish photo authors and name their licences

### 28 Dec

- `d59c19a` fix(i18n): proofread French and Arabic for recipes 177 to 190
- `73e822a` fix(i18n): proofread French and Arabic for recipes 191 to 201
- `fe06771` fix(i18n): proofread French and Arabic for recipes 213 to 228
- `b48a451` fix(i18n): proofread French and Arabic for recipes 243 to 257
- `2c8dc08` fix(i18n): proofread French and Arabic for recipes 258 to 274
- `783a0c2` fix(i18n): proofread French and Arabic for recipes 293 to 307
- `e38a0ca` fix(i18n): proofread French and Arabic for recipes 319 to 330
- `6284c16` fix(i18n): proofread French and Arabic for recipes 348 to 365, correct two oven temperature typos
- `a7c8c1a` fix(i18n): proofread French and Arabic for recipes 382 to 396
- `6ec3cf2` fix(i18n): proofread French and Arabic for recipes 202 to 212
- `f0ef6e3` fix(i18n): proofread French and Arabic for recipes 229 to 242
- `ee3e52f` fix(i18n): proofread French and Arabic for recipes 275 to 292
- `8147127` fix(i18n): proofread French and Arabic for recipes 308 to 318
- `a0610a0` fix(i18n): proofread French and Arabic for recipes 331 to 347
- `b9fbf44` fix(i18n): proofread French and Arabic for recipes 366 to 381
- `ff3b571` fix(auth): let the guest button scroll with the form so it stops covering the account link
- `9d77409` feat(auth): ask for the name after email and password, and drop confirm password
- `d256e0e` fix(demo): answer sign-up and verification so a new account can be tried
- `64324a0` feat(auth): sign in with Google through Supabase when a client ID is built in
- `9d4a93b` feat(backend): record the database schema and keep tables closed to the public key
- `b7ba0df` feat(scanner): offer an on-device YOLO-World model beside Gemini
- `527f226` docs: how to build with Google sign-in and pick the scanner model
- `375fbe8` fix(inventory): replace the drawn ingredient pictures with realistic ones
- `0bcd9be` feat(inventory): give the emoji-only ingredients real pictures

### 29 Dec

- `a7234e2` fix(theme): soften the control outlines
- `44244b4` fix(inventory): give the search bar its row back and drop the bowl
- `29dbcfd` feat(cook): show the chosen ingredients in the bowl while recipes load
- `7a62ad3` feat(recipe): wave the picture into the panel and line up the facts
- `1db6c52` fix(voice): stop the listening beeps and keep hearing commands
- `6e93548` feat(discovery): let the hero card and offline notice be closed
- `2b1a9bd` style(ui): give the tabs and pills the warm shadow
- `c66d55b` chore: bump version to 1.1.0 for the sign-up, sign-in and scanner changes
- `03c9911` fix(backend): use a Supabase client that accepts the new key format
- `0fc9e77` fix(voice): mute the beep on the channel it plays on and hear more words
- `76f6c87` feat(tool): load the bundled recipes into an empty database
- `ec960cc` fix(backend): serve one request at a time so shared database clients stop colliding
- `c6f4f06` feat(scanner): pair a fridge-trained YOLO11n with YOLO-World on the device
- `8fffd3b` docs(hci): record the second round of fridge scanner benchmarks
- `f0ca432` fix(backend): raise PyJWT to the version the new Supabase client requires
- `869cab5` style: use the brand red and orange as they are, and keep the navbar
- `a986137` fix(recipes): stop showing another dish's stock photo on recipes without one
- `4eabb51` chore(assets): add Open Doodles drawings and flutter_svg
- `59ffcde` feat(ui): illustrate empty and error states in the app's colours
- `b8bc730` chore: bump version to 1.2.0
- `27f8cf7` feat(cooking): ask ChefKit through our own server instead of each cook's Gemini key
- `6287e96` feat(cooking): ask a question from cooking mode without losing the step
- `88a8c57` feat(cooking): speak a question and hear the answer
- `1a7f9f5` docs: say the assistant runs through the server, not a Gemini key
- `ed40cc7` chore: bump version to 1.3.0
- `0612ca5` fix(cooking): cap questions at the length the server accepts
- `60c5a2b` fix(ui): stop snack bars lifting the Cook button
- `b77cbba` fix(inventory): drop the popup after removing an ingredient
- `a0ee169` chore: bump version to 1.3.2
- `e8396dd` feat(recipes): bundle photos for the Algerian dishes that had none
- `d053a61` chore: bump version to 1.3.3
- `1a636dc` chore: bump version to 1.4.0
- `6763e06` feat(recipes): bundle a photo for every recipe that had none
- `03065a6` chore: bump version to 1.4.1
- `bf8a259` feat(search): ask the server for matching recipes
- `b0f0752` feat(tool): build and upload a 40,000 recipe catalogue
- `6a65a61` chore: bump version to 1.5.0
- `a6135c8` feat(cook): choose what to use soon where recipes are asked for
- `41d503c` feat(inventory): clear the control rows above the ingredients
- `4cadb1a` chore: bump version to 1.6.0
- `2451799` fix(assets): centre the off-centre ingredient pictures
- `f666c00` fix(inventory): give every tile two lines for its name
- `f5edcec` chore: bump version to 1.6.1
- `ccc396c` feat(inventory): mark tiles and filters with their category
- `956a001` feat(header): give each tab a drawing that fits its free space
- `86da91b` chore: bump version to 1.7.0
- `3a9ec74` fix(ui): keep field labels from spilling over borderless inputs
- `bcaa849` fix(inventory): keep the title on one line like the other tabs
- `9342d9a` chore: bump version to 1.7.1
- `936024f` fix(inventory): keep the category chips on In my kitchen
- `7bcc6bd` feat(profile): credit the pictures in plain words
- `d7d80d9` chore: bump version to 1.8.0
- `2a3d644` fix(discovery): use the same header as the other tabs
- `f6dfd5e` fix(tool): load the CUDA libraries the translator needs on Kaggle
- `6cf9f3a` fix(inventory): move the shopping list button beside the mic
- `fc15ad5` chore: bump version to 1.8.1
- `b3305e0` fix(ui): fold the results summary into one line
- `674c03d` feat(auth): show Google sign-in in normal builds
- `9cbda48` docs: explain what Google sign-in needs
- `5347302` chore: bump version to 1.9.0
- `8367dae` feat(auth): mark the Google button with its logo and colours
- `0413136` chore: bump version to 1.9.1
- `92c7383` fix(profile): hide the developer section unless asked for
- `871128e` feat(discovery): add categories, recipe rows, recommended chefs and an endless list
- `e7d4f64` feat(tool): page and filter recipes in the demo server like the real one
- `8d43253` chore: bump version to 1.10.0
- `220edaa` fix(discovery): leave out of the endless list what the rows above show
- `76bb1e1` chore: bump version to 1.10.1

### 30 Dec

- `df7bc33` feat(discovery): lead with the chefs and break up the recipe grids
- `5a7662b` chore: bump version to 1.11.0
- `3708981` docs(hci): add the same screens before and after, plus the ones drawn from code
- `b565be1` docs(hci): add pictures of the versions in between and of each reported problem
- `913e6ed` docs(hci): add the website before and after the new design
- `eeb3830` docs(hci): record every change with its reason and principle for the video
- `4813247` chore(tool): build the project record as a PDF
- `8dd9a45` fix(discovery): put the search bar above the chefs
- `fb40636` feat(cook): pick the time with a slider again, its end meaning any time
- `de422b9` fix(chefs): show the bio on a chef's page
- `aecffeb` chore: bump version to 1.12.0
- `064aa2d` feat(cook): step the time slider through useful times with marks under it
- `4c3f720` chore: bump version to 1.12.1
- `c636af3` docs(hci): add the demo chefs and what they cook
- `2a6e983` docs(hci): retake the pictures for search, the slider and the tab headers
- `be7cf6e` docs(hci): cover the app only, since the website is another member's work
- `53bb45b` docs(hci): show the original red sign-up as the picture from before
- `6e3f8f2` docs(hci): compare against the original design wherever its screenshot exists
- `a77451c` docs(hci): compare the loading screen before and after
- `561e990` fix(a11y): keep headings and search hints whole at large text
- `77a3856` test(screens): draw the cooking step as the English text it is
- `52c8a90` chore: bump version to 1.12.2

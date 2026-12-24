# Phase 4 — Comparative Usability Evaluation Protocol

> **Status:** Protocol prepared for upcoming participant evaluation (to be conducted by teammate). **No participant data has been collected or fabricated in this document.**

Before testing: enter a Gemini key and try each fridge photo once. The sample photo has fixed labels, so do not use it to measure the scanner.

## 1. Evaluation Objective

Evaluate whether ChefKit's AI/AR Smart Fridge Scanner reduces user effort, task completion time, interaction count, and cognitive load compared to ChefKit's existing manual ingredient entry workflow, while maintaining high inventory accuracy and perceived user control.

---

## 2. Experimental Design

- **Study Type:** Within-subjects comparative usability study (each participant completes both conditions).
- **Independent Variable (Input Condition):**
  - **Condition A (Baseline — Manual Entry):** Existing ChefKit `InventoryPage` search bar, category filters, and manual `+` tapping.
  - **Condition B (Treatment — AI Fridge Scanner):** ChefKit Smart Fridge Scanner (camera capture or photo scan -> spatial bounding-box overlay review -> edit/remove/verify -> confirm add to inventory).
- **Counterbalancing:** To prevent learning and fatigue bias, half of the participants start with Condition A -> B, and the other half start with Condition B -> A (AB/BA crossover design).
- **Target Sample Size:** $N = 10\text{–}16$ university students / home cooks (recruited from ENSIA campus; mix of familiar and first-time ChefKit users).
- **Stimuli (Standardized Fridge Scenarios):**
  - Two equivalent, balanced stimulus sets (Set 1 and Set 2, 8 visible ingredients each, spanning produce, dairy/eggs, and packaged condiments, with 1–2 partially occluded items and 1 duplicate/multi-instance item) so participants do not memorize the exact same list across conditions.
  - Set assignment is counterbalanced across Conditions A and B.

---

## 3. Dependent Variables & Quantitative Metrics

| Metric | Definition | Measurement Method |
| :--- | :--- | :--- |
| **Task Completion Time (s)** | Elapsed time from opening the Inventory screen to having all target ingredients shown in "In my kitchen". | Stopwatch / screen-recording timestamps (seconds). |
| **Correct Ingredients Added (Accuracy)** | True positives added to inventory vs. the standardized ground-truth list of 8 items ($\text{Precision}$, $\text{Recall}$, $F_1$). | Compare final the In my kitchen tab against ground truth. |
| **Number of Interactions (Taps / Keystrokes)** | Total discrete user input actions (taps, search keystrokes, scroll gestures, confirm taps). | Screen recording / counted by hand with `Show taps` on in Android Developer Options. |
| **Errors & Corrections** | Count of: (a) misadded ingredients, (b) missed ingredients, (c) AI false positives removed by user, (d) AI mislabels corrected by user, (e) manual search typos/backtracks. | Structured observer tally sheet + screen recording review. |
| **Perceived Ease of Use & Workload** | Subjective usability and cognitive load after each condition. | **SUS** (System Usability Scale, 0–100) + **Raw NASA-TLX** (Mental Demand, Effort, Frustration subscales, 1–7) + single-item **SEQ** (Single Ease Question, 1–7). |

---

## 4. Session Procedure (~15–20 Minutes per Participant)

1. **Consent & Briefing (2 min):**
   - Explain the study purpose (evaluating the interface, not testing the participant).
   - Collect brief demographics (age, cooking frequency, smartphone OS, prior recipe-app experience).
2. **Warm-up (1 min):**
   - Allow 30 seconds of free navigation on ChefKit's Home/Inventory tab to establish baseline familiarity.
3. **Task 1 (Condition A or B, counterbalanced, ~4 min):**
   - *Scenario Prompt:* "You are about to cook dinner. Add every visible ingredient from this refrigerator into your ChefKit inventory, then open the recipe suggestions screen."
   - Think-aloud encouraged gently (without interrupting timing on timed trials, or retrospective debrief if silent).
   - Record all quantitative metrics and complete post-condition SEQ + NASA-TLX.
4. **Short Break (1 min)** to reset mental context.
5. **Task 2 (Alternate Condition, ~4 min):**
   - Same scenario prompt with the alternate balanced fridge stimulus set.
   - Record all quantitative metrics and complete post-condition SEQ + NASA-TLX.
6. **Post-Study Debrief & Preference Interview (5 min):**
   - Complete comparative SUS questionnaire.
   - Ask structured open-ended questions:
     1. *"Which method felt faster, and which felt more trustworthy?"*
     2. *"How did you react when the scanner showed an item marked "Not sure, please check"?"*
     3. *"Were the bounding boxes on the photo helpful for checking what the AI saw, or distracting?"*
     4. *"When would you still prefer manual entry over scanning?"*

---

## 5. Data Recording Template (To Be Filled During Study)

| Participant ID | Order | Cond A Time (s) | Cond B Time (s) | Cond A Taps | Cond B Taps | Cond A Correct (/8) | Cond B Correct (/8) | Cond A Errors | Cond B Errors | Cond A SEQ (1–7) | Cond B SEQ (1–7) | Preferred (A/B) |
| :--- | :--- | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: |
| P01 | A→B | _TBD_ | _TBD_ | _TBD_ | _TBD_ | _TBD_ | _TBD_ | _TBD_ | _TBD_ | _TBD_ | _TBD_ | _TBD_ |
| P02 | B→A | _TBD_ | _TBD_ | _TBD_ | _TBD_ | _TBD_ | _TBD_ | _TBD_ | _TBD_ | _TBD_ | _TBD_ | _TBD_ |
| ... | ... | ... | ... | ... | ... | ... | ... | ... | ... | ... | ... | ... |

---

## 6. Planned Statistical Analysis

- **Normality Check:** Shapiro–Wilk test on paired differences ($B - A$).
- **Paired Comparison:** Paired $t$-test (if normal) or Wilcoxon signed-rank test (if skewed) for Completion Time, Interaction Count, Accuracy, Error Count, and SEQ/NASA-TLX scores ($\alpha = 0.05$).
- **Effect Size:** Cohen's $d_z$ (parametric) or rank-biserial correlation $r$ (non-parametric).
- **Qualitative Coding:** Thematic clustering of debrief responses focusing on trust in AI predictions, overlay clarity, and fallback preference.

---

## 7. Ethical & Practical Considerations

- Participation is voluntary and anonymous (IDs `P01`–`P16`, no personally identifiable information stored).
- If online VLM scanning is enabled during evaluation, participants are informed that test fridge photos are sent to the configured vision API; standardized non-personal test fridge photos are used so no private household images are transmitted.
- All participants are explicitly told that AI detections are **suggestions** requiring their confirmation, ensuring realistic evaluation of human-in-the-loop control.

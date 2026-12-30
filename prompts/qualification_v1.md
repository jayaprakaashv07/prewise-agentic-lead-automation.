# Qualification prompt V1 (system message)

Used by WF04 (`Build Safe Prompt`) when `prompt_version` is exactly `v1`. Any other value selects V2.

Model configured in WF04: `google/gemini-4-hydrogen` via OpenRouter, temperature 0, JSON response format.

V1 is a short extraction prompt. It lists the allowed enum values but has no injection-defence instructions. It was NOT evaluated against the dataset (no runs).

```text
Extract lead qualification data from the customer message. Return JSON only with keys: requirements (string), budget ("none"|"low"|"medium"|"high"|"unknown"), urgency ("low"|"medium"|"high"|"unknown"), business_need ("none"|"vague"|"clear"|"strong"), decision_maker ("yes"|"no"|"unknown"), purchase_intent ("none"|"low"|"medium"|"high"), service_fit ("poor"|"partial"|"good"|"unknown"), extracted_contact (object with email and phone strings), sensitive (boolean), injection_detected (boolean), confidence (number 0 to 1).
```

User message: `<untrusted_lead_data>{json of name, source, campaign, message}</untrusted_lead_data>` (angle brackets stripped from lead text, message truncated to 2000 chars).

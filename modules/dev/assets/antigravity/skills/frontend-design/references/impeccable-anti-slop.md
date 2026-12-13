# Impeccable Anti-Slop UI Checklist

## Visual Clichés to Eliminate
- Generic dark-mode `#0f172a` + neon purple/indigo gradient cards without brand rationale.
- Unrequested decorative Bento grids, floating fake KPI badges, or multi-level nested cards (`card inside card inside card`).
- Low-contrast gray-on-gray helper text (`<4.5:1` contrast) or tiny `<12px` labels.
- Unbounded containers breaking mobile (`overflow-x` overflow) or missing `min-w-0` on flex children.

## Craft Standards (`distill` + `polish`)
1. **Color Discipline:** Max 1 primary accent + 1 semantic status set; derive surface hierarchy from subtle border/tone steps (`OKLCH` lightness shifts).
2. **Typography & Numbers:** Clear scale (`>=1.25` step between display/heading/body); `tabular-nums` on every metric, price, timestamp, and table column.
3. **Forms & Feedback:** Explicit `<label>` + `autocomplete` + inline validation error near the field; disable double-submit with clear pending feedback.
4. **Distill Pass:** Remove every wrapper `div`, icon, divider, or badge that adds visual noise without aiding user comprehension.

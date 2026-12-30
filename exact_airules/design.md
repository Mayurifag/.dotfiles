# Visual Design

## Direction

- Start with the subject, audience, medium, primary task, and real content; choose a visual direction that fits them,
  not a generic template. Preserve existing visual language and platform patterns unless redesign is requested.
- Prefer existing controls and native interactions when they meet the need. For example, don’t add a “Show more”
  button for content users can already reach by scrolling. Add a control if it provides a distinct action or a
  needed accessible alternative.
- Make important content and actions clear. Match density to the task; group related information and controls by
  meaning, not arbitrary card boundaries.
- Build hierarchy through composition, alignment, spacing, typography, scale, and contrast. Use a cohesive palette and
  consistent type, icons, and component treatments; let emphasis and whitespace reflect importance.
- Name semantic color tokens by purpose, such as text-muted, and reserve hue names for palette values.

## Labels and Icons

- For web and native UI, remove each heading, label and hint in turn. Leave it out if the layout, value, unit,
  selected control or nearby text already makes the meaning clear. Do not replace redundant text with an icon.
- When a cue is needed, prefer a familiar icon over a word. Give icon controls an accessible name and a tooltip
  on hover and focus. Keep short text when an icon could be ambiguous or a mistake would be costly.
- Check the result with real data, including empty, loading and error states. Keep distinct actions and states
  clear without relying on color alone.

## Avoid AI Defaults

- Avoid formulaic hero sections, repetitive cards or nested boxes, ornamental badges or eyebrow labels, and
  stock-looking illustrations. Use these only when they serve the brief.
- Avoid random gradients, glassmorphism, glows, neon shadows, and colored list-item accent bars; use effects
  deliberately, not as a substitute for hierarchy.
- Use specific, concise copy and meaningful icons. Avoid filler, buzzwords, and decoration that adds no information.
  Never present invented claims, metrics, testimonials, controls, or states as real; label placeholders.

## Verification

- For interactive designs, support accessible contrast, visible focus, keyboard navigation, reduced motion, and
  responsive layouts where applicable. Check relevant loading, empty, error, disabled, and unavailable states.
- Inspect the actual output at intended sizes and in context; fix issues with hierarchy, alignment, clipping,
  legibility, artifacts, and state accuracy. For images, check subject fidelity, cropping, unintended distortions, and
  rendered text. Verify interactions where applicable; report checks that could not be performed.

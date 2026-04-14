# Design System Document: The Seasonal Observer

## 1. Overview & Creative North Star
### The Creative North Star: "The Digital Lithograph"
This design system moves beyond the utility of a standard calendar to become a "Digital Lithograph"—a living, breathing piece of editorial art. Traditional Vietnamese calendars are often cluttered; this system rebels through **Soft Minimalism** and **Intentional Asymmetry**. 

By leveraging high-contrast typography scales and overlapping elemental layers, we create a "High-End Editorial" experience. The UI is not a grid of boxes, but a series of curated surfaces that shift with the natural cycle of the seasons. We prioritize the "Lunar-Solar" relationship through spatial hierarchy, ensuring the ancestral calendar feels as premium and essential as the modern one.

---

## 2. Colors & Seasonal Fluidity
The palette is rooted in a "Living Neutral" base (`background: #faf9f5`), which provides a paper-like warmth. The secondary and tertiary tokens act as seasonal anchors, shifting the mood of the application without breaking the structural logic.

### The "No-Line" Rule
**Borders are strictly prohibited for sectioning.** To define boundaries, designers must use background color shifts. A section should be distinguished by moving from `surface` to `surface-container-low`. High-contrast 1px lines are replaced by the rhythmic use of negative space.

### Surface Hierarchy & Nesting
Treat the UI as a series of physical layers.
*   **Base:** `surface` (The foundation).
*   **The Content Well:** `surface-container` (Nested inside the base for primary interaction areas).
*   **The Focus Layer:** `surface-container-lowest` (For floating date cards or lunar detail modals to create a soft "lift").

### The "Glass & Gradient" Rule
To elevate the experience, use **Glassmorphism** for floating action buttons and navigation bars. Use the `surface` token at 70% opacity with a `24px` backdrop blur. 
*   **Signature Textures:** Apply a subtle linear gradient from `primary` to `primary-container` (at a 135-degree angle) for "Today" indicators and primary CTAs to provide a "silk-press" finish.

---

## 3. Typography
Our typography is a dialogue between the modern Vietnamese identity and international minimalism. We use **Be Vietnam Pro** for its heritage-inspired geometric clarity and **Plus Jakarta Sans** for its high-performance readability.

| Level | Token | Font | Size | Weight | Character Spacing |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **Hero Date** | `display-lg` | Be Vietnam Pro | 3.5rem | 700 | -0.02em |
| **Lunar Date** | `headline-md` | Be Vietnam Pro | 1.75rem | 300 | 0.05em |
| **Section Title** | `title-lg` | Plus Jakarta Sans | 1.375rem | 600 | 0 |
| **Body Reading** | `body-lg` | Plus Jakarta Sans | 1rem | 400 | 0.01em |
| **Ancestral Note** | `label-sm` | Plus Jakarta Sans | 0.6875rem | 500 | 0.08em (All Caps) |

**Editorial Intent:** Use `display-lg` for the solar date and `headline-md` for the lunar date in an asymmetrical lockup. This creates a clear visual hierarchy where the current moment is bold, but the lunar tradition is elegant and airy.

---

## 4. Elevation & Depth
### The Layering Principle
Avoid the "Material" drop shadow. Depth is achieved via **Tonal Layering**.
*   **Primary Card:** Use `surface-container-lowest` on top of a `surface-container` background.
*   **Ambient Shadows:** For floating elements (Modals/Pickers), use a shadow color tinted with `on-surface` at 6% opacity, with a `32px` blur and `12px` Y-offset. It should feel like a soft glow of light, not a heavy weight.

### The "Ghost Border" Fallback
If a separation is required for accessibility (e.g., in Dark Mode), use a **Ghost Border**: `outline-variant` at 15% opacity. Never use 100% opacity for borders.

---

## 5. Components
### Elegant Date Cards
Date cards should not have a border. Use `surface-container-high` for the current month’s dates and `surface` for the previous/next month. The "Selected" state is a soft `primary-container` circle with `on-primary-container` text.

### Dual-Calendar Toggle
A pill-shaped component using `rounded-full`. The inactive state is `surface-container-highest`; the active state uses a subtle `Glassmorphism` effect to "float" over the track.

### Stylized Icons (Events & Notes)
Icons must be "Monoline Editorial" style. Use the `primary` color for the stroke. Avoid filled shapes unless it is an active state.

### Buttons
*   **Primary:** Gradient of `primary` to `primary-container`. `rounded-md`. No shadow.
*   **Secondary:** `surface-container-highest` background, `on-surface` text.
*   **Tertiary:** Transparent background, `primary` text, `label-md` uppercase.

### Inputs & Fields
Use a "Bottom-Line Only" approach or a soft-filled `surface-container-low` container with `rounded-sm`. When focused, the bottom border animates to the `primary` color. 

---

## 6. Do’s and Don’ts

### Do:
*   **Do** use asymmetrical margins (e.g., 24px left, 32px right) for a magazine-style layout.
*   **Do** allow the `primary` color to change dynamically based on the current Lunar month (Spring Greens to Winter Whites).
*   **Do** use `body-sm` for Lunar details like "Can Chi" or "Giờ Hoàng Đạo," keeping them tucked away but legible.

### Don’t:
*   **Don’t** use black (`#000000`). Use `on-surface` for deep contrast.
*   **Don’t** use dividers or lines to separate list items. Use `16px` of vertical white space or a slight tonal shift in the background.
*   **Don’t** use standard "Material" blue for links. Stick to the seasonal `primary` or `secondary` (Red/Pink tones).
*   **Don’t** crowd the calendar. If a day has multiple events, show a single stylized "dot" in `secondary` rather than a list of text.

---

## 7. Seasonal Adaptation Logic
The system must swap the following tokens based on the Solstice/Equinox data:
*   **Spring:** `primary` -> `#0d631b` (Green), `secondary` -> `#b7004d` (Cherry Blossom).
*   **Summer:** `primary` -> `#0061a4` (Deep Sea), `secondary` -> `#e29a00` (Solar Gold).
*   **Autumn:** `primary` -> `#944b00` (Rust), `secondary` -> `#5d6200` (Olive).
*   **Winter:** `primary` -> `#3f6375` (Slate), `secondary` -> `#ffffff` (Frost).

*Note: All backgrounds (`surface`) remain constant to ensure brand recognition; only accents and interactive tiers shift.*
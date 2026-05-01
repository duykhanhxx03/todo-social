# Todo Social - Design System Documentation

## 1. Introduction & Core Philosophy
Welcome to the internal Design System for the **Todo Social** app. This document outlines the foundations of our UI design, design tokens, styling rules, and reusable component catalog. 

### Core Theme: Neobrutalism
Our application leverages a **Neobrutalism** aesthetic. Distinctive visual traits include:
- **Thick Dark Borders:** Bold, unapologetic borders around structural elements (Cards, Buttons, Inputs).
- **Hard Box Shadows:** Solid block shadows without soft blurring (`offset: Offset(4,4)` with border colors).
- **Playful Rotations:** Slight tilt and off-axis layouts applied to elements like chips and cards to break monotony.
- **Bold Typography:** Round, friendly, yet imposing typography (Fredoka for headings, Nunito for body).
- **Expressive Iconography & Emojis:** Widespread usage of standard Unicode emojis as prominent icons to keep the mood social, friendly, and fun.

---

## 2. Design Tokens

### Colors
Defined in `AppColors` (`lib/ui/core/theme.dart`), our palette relies on high-contrast pastel and vivid hues on a bright background.

* **Background:** `#FEFCE8` — Gentle warm yellow-white (paper-like).
* **Foreground / Border:** `#1E293B` (Slate-800) — Primary text and standard thick border color.
* **Primary:** `#10B981` (Emerald) — Used for primary buttons & hero elements.
* **Secondary:** `#F59E0B` (Amber) — Accents and alternative highlights.
* **Muted:** `#E2E8F0` — Background structural elements.
* **Destructive:** `#EF4444` — Errors and deletion actions.
* **Accent:** `#F43F5E` (Rose) — E.g., Floating Action Buttons.
* **Input / Forms:** `#FEF08A` 

### Typography
Defined via `AppTheme` using Google Fonts:
* **Heading (Google Fonts - Fredoka):** Used for titles, app bars, and large buttons. Default weight `900`.
* **Body (Google Fonts - Nunito):** Highly legible, friendly rounded sans-serif for reading. Default weight `700`.

### Radii and Shadows
* **Radii (`AppRadius`):** The base rounding is high at **24.0px**. 
* **Shadows (`AppShadows`):** Solid block shadows replacing standard drop shadows.
   - *Small:* `Offset(2, 2)`
   - *Medium:* `Offset(4, 4)`
   - *Large:* `Offset(6, 6)`
   - *ExtraLarge:* `Offset(8, 8)`

---

## 3. UI Components

All custom component implementations live in `lib/ui/core/widgets.dart` and embrace our Neobrutalist design language. 

### NeoCard
A fundamental container widget that brings the neobrutalism card block to life.
- **Visuals:** Thick `Border.all(width: 4)`, solid medium drop shadow, heavy corner rounding.
- **Props:** Accepts `child`, custom `color`, padding, and an optional `rotation` (in degrees).

### NeoButton
Primary call-to-action component featuring a physical press-down interaction.
- **Interaction:** On tap down, the button translates visually by `(4.0, 4.0)` to mimic closing the gap with its hard block shadow, making it feel like a real mechanical button.
- **Usage:** Ideal for form submissions and primary actions.

### NeoChip
Compact, pill-shaped tags commonly used for filters or categories.
- **Features:** Accepts a `label` and an optional `emoji`.
- **Styling:** Fully rounded (`100px` radius), heavy border, explicit primary/background color combinations, supports playful rotation.

### NeoIconButton
A square icon container that acts exactly like `NeoButton` functionally.
- **Sizing:** Fixed default width/height `48.0`.
- **Usage:** Standardized interaction for top app bar icons or lists items that require an icon-only control.

### AppAvatar
User identification component.
- **Visuals:** A completely circular image or fallback initial wrapped in our standard 4px thick border and a small shadow.
- **Behavior:** Renders `NetworkImage` if an avatar URL is supplied. Otherwise, computes an initial-based placeholder using the `primary` color theme.

### EmptyStateWidget
Standardized placeholder for empty lists or unpopulated views.
- **Content:** Big emoji (64px) or an illustration from Icons8, Title (Muted Foreground, 20px), optional Subtitle, and a configurable `action` widget (typically a `NeoButton`).

### NeoDialog & NeoModal
Custom alert dialogs that override standard system modals to maintain the Neobrutalist theme.
- **Visuals:** Centered fixed-width containers with our maximum shadow (`Offset(8, 8)`), thick borders, and a stark overlay background (often a hard solid color like `#1E293B` at 50% opacity strictly instead of a soft blur).
- **Structure:** Always includes a highly visible close button (usually a `NeoIconButton` anchored to the top right) and primary/secondary `NeoButton` actions stacked at the bottom.

### NeoBottomSheet
Used for contextual actions, filters, and extended forms.
- **Visuals:** Slides up from the bottom, featuring only top-left and top-right heavy radii (`24.0px`), with a continuous 4px top border.
- **Interactions:** Draggable indicator represented by a thick solid line (`8px` height, full opacity, heavily rounded).

### SectionHeader & NeoListItem
Complex layout wrappers used to break up list content with clear typographic hierarchy.
- **SectionHeader:** Usually pairs a bold Fredoka heading with a trailing `NeoButton` or `NeoIconButton` for section-level actions (e.g., "See All").
- **NeoListItem:** A unified horizontal row containing a leading `AppAvatar` or Icons8 asset, a vertical title/subtitle stack, and trailing action buttons, all wrapped in a `NeoCard` container.

### NeoBottomNavigationBar (Navbar)
The global navigation anchor for the application, strictly adhering to the chunky block style.
- **Visuals:** Defined by a thick upper border (`Border(top: BorderSide(width: 4))`) and a solid background color (typically `#FEFCE8` or `#FFFFFF`). Completely avoids the usage of standard soft drop-shadows seen in Material elements, instead opting for a sharp, contrasting division from the main content.
- **Item States:**
  - *Active:* The selected item heavily highlights its active state by wrapping the icon in a pill or circle shape (often bright `#10B981` or `#F59E0B`) with its own thick 4px border.
  - *Inactive:* Unselected items use muted colors and thick outline variants of Icons8 assets or grayscale emojis.
- **Floating Action Button (FAB):** Often centrally docked into the Navbar. It is essentially an oversized `NeoIconButton` (circular or slightly rotated square) with highly contrasting colors (e.g., `#F43F5E`) and maximum shadow depth.

---

## 4. Iconography & Imagery
To harmonize with the thick borders and bright colors, the app integrates vibrant, high-contrast visual assets, primarily leveraging resources from **Icons8.com** alongside native emojis.

### Emojis (Native)
- **Usage:** Used for inline text accents, simple tags (`NeoChip`), and quick visual feedback. They scale effortlessly and fit the highly informal, "Social" attitude of the app.

### Icons (Icons8)
- **Source:** [Icons8.com](https://icons8.com)
- **Style Guidelines:** We specifically target styles that feature thick, solid strokes, flat colors, and a slightly unpolished/quirky feel (such as the *Doodle*, *Pastel*, or *Hand Drawn* libraries on Icons8) to perfectly match Neobrutalism.
- **Implementation:** Icons from Icons8 are downloaded as SVGs (or high-res PNGs) and used throughout the app. UI controls (like settings, back buttons) utilize thick-stroked vector icons wrapped in a `NeoIconButton` to maintain the chunky aesthetic.

### Imagery & Illustrations (Icons8 Ouch!)
- For larger visual set pieces (like the `OnboardingScreen` images, error states, and the `EmptyStateWidget`), we rely heavily on full-color illustration packs from **Icons8 Ouch!**.
- **Visual Rules:** Illustrations must feature hard black outlines (matching our 4px border rule where possible) and avoid soft gradients or realistic drop shadows. Abstract, pop-art, comic-style, and geometric vector styles are strictly preferred over photorealism or 3D renders.

---

## 5. Key Screen Layouts & Templates

### The Profile Screen
The profile acts as the user's digital identity and heavily leans into the playful nature of Neobrutalism.

- **Header Section (Semi-Circle Backdrop):**
  - The top of the profile screen features a massive **Semi-Circle Backdrop** (Header Arc). Theo phong cách Neobrutalism, this curved "half-moon" arc usually has a striking flat color fill (like `#10B981` Emerald) bounded at the bottom by a thick 4px black stroke, cleanly separating the top header from the rest of the screen background.
  - Nestled halfway across this curved boundary is a prominent, oversized `AppAvatar` (e.g., width/height 120px) bordered by a 4px black stroke and possessing a significant hard shadow. To add playfulness, the avatar or its surrounding container is often given a slight `rotation` (e.g., +3 or -2 degrees).
  - The username is printed in maximum-weighted `Fredoka` directly underneath, serving as a loud anchor.

- **Stats Row:**
  - Placed immediately below the bio, the summary stats (Followers, Following, Streak) are separated into individual `NeoCard` widgets laid out horizontally. Each card has a tight, padded grouping, rotated in alternating directions to create an organic, pasted-on "scrapbook" feeling.

- **Content Tabs & Posts:**
  - Tab selectors (e.g., "Posts", "Media", "Likes") utilize `NeoChip` designs that scale horizontally when active, or simply employ ultra-thick underline borders (`Border(bottom: BorderSide(width: 6, color: boldColor))`).
  - Individual post items below revert back to standard `NeoCard` lists.

- **Action Controls:**
  - Major actions (like "Edit Profile" or "Settings") are rendered as secondary `NeoButton` components with muted or bright contrasting backgrounds (like `#F59E0B` Amber), positioned right below the stats or within the custom `SliverAppBar`.
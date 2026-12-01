# KiwiSpeed

> **⚠️ Disclaimer:** This addon was generated with AI. Please review the code and use it at your own caution.

**KiwiSpeed** is a lightweight World of Warcraft addon that displays your character's real-time movement speed percentage directly on your screen, with click-and-drag positioning and saved layout persistence.

---

## ✨ What This Addon Does

* **Real-Time Movement Speed Display:** Converts your character's movement velocity (`GetUnitSpeed`) into a clean percentage relative to standard baseline run speed (`7 yards/sec = 100%`), updated smoothly every `50ms`.
* **Smart Stationary Indicator:**
  * Displays bright gold speed numbers (e.g., `100%`, `160%`, `200%`) while moving.
  * Dims to a subtle green `0%` when standing still and locked—or shows `[#NA]` while unlocked so you can easily grab and move it.
* **Persistent Drag-and-Drop Positioning:** Left-click and drag the text anywhere on your screen while unlocked; your exact coordinates and lock state are saved automatically across sessions (`KiwiSpeedConfig`).

---

## 🛠️ Slash Commands

* `/kiwispeed` — Show available commands and current lock status
* `/kiwispeed lock` — Toggle locking or unlocking the speed text for dragging

---

## 📦 Installation

1. Download or clone this repository into a folder named `KiwiSpeed` (if downloading as a ZIP from GitHub, extract it and rename `KiwiSpeed-main` to `KiwiSpeed`).
2. Move the `KiwiSpeed` folder into your WoW AddOns directory:
   * **Classic / SoD / Era:** `World of Warcraft\_classic_era_\Interface\AddOns\KiwiSpeed` (or `_classic_`)
   * **Retail:** `World of Warcraft\_retail_\Interface\AddOns\KiwiSpeed`
3. Restart WoW or type `/reload` in-game.

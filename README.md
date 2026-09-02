# 🚀 2D Space Arcade Shooter

A dynamic, wave-based space survival game built with **Godot 4**. The game takes the classic *Asteroids* formula and modernizes it with roguelite progression elements, an automatic wave spawner, and a heavy focus on game feel and modular code architecture.

## ✨ Features

* 🌊 **Wave-Based Spawning System:** An automated spawner that controls enemy pacing, creates safe-zones around the player, and provides strategic "rest" periods between waves.
* 🔫 **Dynamic Weapon Component:** A fully scalable shooting system. Upgrading the weapon dynamically calculates mathematical angular spreads for multi-shot configurations (Double-shot, Triple-shot, up to 5 projectiles).
* ⬆️ **Roguelite Upgrades & XP:** Destroying asteroids grants Experience Points. Leveling up pauses the game and presents an upgrade menu (e.g., shrinking ship hitbox, increasing fire rate/multi-shot).
* 🎬 **Juicy Game Feel:** Features a dramatic "freeze-frame" death mechanic where all enemies and projectiles instantly stop in place upon player death, followed by an instant one-button (Key `4`) scene restart.
* 🧩 **Conflict-Free Architecture:** Built with team collaboration in mind. The project uses a strictly modular, component-based design (e.g., `WeaponComponent`, `ExperienceComponent`) and Godot's Node Groups to prevent Git merge conflicts.

## 🛠️ Tech Stack

* **Engine:** Godot Engine 4.6
* **Language:** GDScript

## 🎮 How to Play

1. Clone this repository.
2. Open the **Godot 4** Project Manager and click **Import**.
3. Select the `project.godot` file in the cloned folder.
4. Open `Main.tscn` and press **Play** (F5).
5. **Controls:**
   * Movement: W/A/D
   * Shoot: Space
   * Instant Restart: `4`
   * Dev level UP: '`1`

## 🤝 Team / Contributors
* [marseley] - Core Mechanics, Spawner, Weapon Systems
* [Xoriner] - XP System, Progression, Upgrades

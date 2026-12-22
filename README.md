# Hyun Training Dummy

A FiveM Training Dummy System designed for melee and Pool Cue practice.  
Features multiple dummy modes, real-time HP display, floating damage numbers, critical hit indicators, and automatic respawning.

## ✨ Features

- **Multiple Dummy Modes**
  - `stand` – Normal dummy that can be knocked down and killed.
  - `painkiller` – Dummy performing a painkiller animation.
  - `immortal` – Immortal dummy that cannot die, move, or ragdoll.

- **3D Health Bar**
  - Displays dummy HP above the NPC.
  - Real-time health updates.
  - Dynamic health bar colors based on remaining HP.

- **Damage Display**
  - Floating damage numbers for every hit.
  - Critical hit indicator (`CRIT!`) for damage of 35 or higher.
  - Immortal dummies display damage numbers without dying.

- **Automatic Respawn**
  - Dummies automatically respawn after death.
  - Automatic health regeneration after a configurable period.
  - Dummies return to their original positions if moved too far.

- **Performance Optimization**
  - Dummies spawn only when players are nearby.
  - Automatically remove dummies when players leave the spawn area.

- **Reset Command**
  - Reset all training dummies using `/resetdummy`.

## 📦 Installation

1. Download or clone this repository.
2. Place the resource folder inside your FiveM server's `resources` directory.

```bash
resources/
└── hy_trainingdummy/
    ├── fxmanifest.lua
    ├── config.lua
    └── client.lua
```

3. Add the following line to your `server.cfg`:

```cfg
ensure hy_trainingdummy
```

4. Restart your server or start the resource.

## ⚙️ Configuration

You can customize the system in `config.lua`.

### General Settings

| Setting | Default | Description |
|---|---|---|
| `PedModel` | `mp_m_freemode_01` | Dummy ped model |
| `MaxHealth` | `200` | Maximum HP for normal dummies |
| `RespawnDelay` | `2500` | Respawn delay in milliseconds |
| `MaxDriftDistance` | `6.0` | Maximum distance before returning to spawn |
| `SpawnRadius` | `90.0` | Distance required to spawn dummies |
| `AutoHealSeconds` | `6` | Seconds before automatic HP regeneration (0 = disabled) |

### Dummy Modes

```lua
Config.Dummies = {
    {
        label = 'DUMMY #1',
        mode = 'stand',
        coords = vector4(x, y, z, heading)
    },

    {
        label = 'DUMMY #2 [ยา]',
        mode = 'painkiller',
        coords = vector4(x, y, z, heading)
    },

    {
        label = 'IMMORTAL #1',
        mode = 'immortal',
        coords = vector4(x, y, z, heading)
    },
}
```

### Available Modes

| Mode | Description |
|---|---|
| `stand` | Normal standing dummy. Can take damage, ragdoll, and die. |
| `painkiller` | Dummy continuously plays the configured painkiller animation. |
| `immortal` | Stationary dummy that cannot die or ragdoll but still displays damage. |

### Painkiller Animation

```lua
Config.PainkillerAnim = {
    dict = 'anim@heists@narcotics@funding@gang_idle',
    anim = 'gang_chatting_idle01'
}
```

You can change the animation dictionary and animation name to customize the dummy's animation.

## 🎮 Commands

| Command | Description |
|---|---|
| `/resetdummy` | Reset all training dummies to their configured positions and health. |

## 📍 Default Locations

The resource includes 8 pre-configured training dummies:

- 4 Normal / Painkiller Dummies
- 4 Immortal Dummies

All coordinates can be customized in `config.lua`.

## 📋 Requirements

- FiveM Server
- GTA V
- FXServer with Lua 5.4 support

No additional framework dependency is specified in this resource.

## 📁 Resource Structure

| File | Description |
|---|---|
| `fxmanifest.lua` | Resource manifest |
| `config.lua` | Configuration and dummy locations |
| `client.lua` | Dummy spawning, damage detection, HP display, and respawn logic |

## 📝 Version

**Version:** 1.0.0  
**Author:** Hyun

## 📄 License

You may modify this resource for your own server. Please respect the original author's work when redistributing.

---

**Developed by Hyun ❤️**

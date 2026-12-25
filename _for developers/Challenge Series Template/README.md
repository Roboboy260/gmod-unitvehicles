# Unit Vehicles - Challenge Series

The Challenge Series is a list of pursuit challenges, like the Challenge Series in Need for Speed: Most Wanted (2005). Every challenge gives the player a preset vehicle, starts a pursuit at a set Heat Level and asks them to reach a goal (earn bounty, commit infractions, cost to state, dodge roadblocks and so on).

It is opened from its own **Challenge Series** tab in the Unit Vehicles menu.

Anyone can add challenges. A challenge is one `.json` file, and a vehicle preset is another `.json` file.

---

## Where the files go

| | Challenges | Vehicle presets |
|---|---|---|
| **Your own game** (local) | `garrysmod/data/unitvehicles/challenges/` | `garrysmod/data/unitvehicles/challengevehicles/` |
| **Workshop addon** | `data_static/uv_import/<PackName>/uvdata/challenges/` | `data_static/uv_import/<PackName>/uvdata/challengevehicles/` |

- `<PackName>` is any folder name you like (for example `MyChallengePack`).
- Do **not** create subfolders inside `challenges` or `challengevehicles`. Files in a folder that also has subfolders are ignored.
- File names must be unique across every installed pack, so start them with your pack name (`mypack_01.json`). If two packs have a file with the same name, only one of them is loaded.
- After adding or changing files while the game runs, use **Challenge Series > Options > Reload challenges** (or `uv_challenge_reload`).

The **Example Pack** folder next to this file is a complete Workshop addon. Copy it, rename `MyChallengePack` and the `mypack_` files, edit the JSON and upload it with gmad / gmpublish.

---

## Challenge file

```json
{
	"Name": "Lime Light",
	"Description": "Earn bounty in a lime Corvette.",
	"Author": "Your Name",
	"Series": "My Challenge Pack",
	"SeriesOrder": 100,
	"Order": 1,
	"Heat": 2,
	"MaxHeat": 3,
	"Vehicle": "mypack_corvette",
	"Goals": [
		{ "Type": "bounty", "Target": 40000 }
	]
}
```

| Field | Required | Description |
|---|---|---|
| `Name` | yes | Shown in the list. Can be a localisation key starting with `#`. |
| `Description` | no | Short text shown in the details. |
| `Author` | no | Shown in the details. |
| `Series` | no | Challenges with the same `Series` are grouped in one tab. Default: the Unit Vehicles Challenge Series. |
| `SeriesOrder` | no | Sorts the series tabs (lower first). Default `100` for custom series. |
| `Order` | no | Position inside the series. With sequential unlocking on, a challenge unlocks once the previous one is completed. |
| `Heat` | no | Heat Level the pursuit starts at (1-10). Default `1`. |
| `MaxHeat` | no | Highest Heat Level the pursuit can reach. Default: same as `Heat` (locked). |
| `TimeLimit` | no | Seconds. The challenge fails when the time runs out. |
| `RequireEvade` | no | `true`: after every goal is reached, the player must also evade the pursuit. Until the goals are reached, evading is turned off (`unitvehicle_neverevade` is set to `1`), then it is turned back on (`0`). The old value is restored when the challenge ends. |
| `ExitTime` | no | Seconds the player may spend outside the vehicle before the challenge fails. Default: the `unitvehicle_challenges_exittime` setting (10). `0` fails at once. |
| `Vehicle` | yes | The name of a vehicle preset file (without `.json`), **or** a vehicle preset written directly in the challenge (see below). |
| `VehicleName` | no | Vehicle name shown in the menu. Default: the preset's `Name` or class. |
| `Goals` | yes | A list of goals. **Every** goal must be reached. (`"Goal": { ... }` with a single goal also works.) |
| `Maps` | no | List of map names. The challenge can only be played on these maps. Default: every map. |
| `Spawns` | no | Fixed start position per map: `{ "gm_mymap": { "Pos": "[x y z]", "Ang": "{0 yaw 0}" } }`, or a list of positions for multiplayer: `{ "gm_mymap": [ { "Pos": ..., "Ang": ... }, { ... } ] }`. On other maps the vehicle spawns in front of the player. Use `getpos` in the console to find a position. |
| `UnitPreset` | no | Name (or file name) of a Unit Manager preset used during the challenge, for example `"Default Lite"`. If the server does not have it, the `Default` preset is used. The player's own Unit settings are restored afterwards. Without this field the current Unit settings are used. |
| `UnitDifficulty` | no | Unit difficulty during the challenge: `"easy"`, `"medium"` or `"hard"` (or `0`, `0.5`, `1`), same as Settings > Unit Difficulty. Without it the player's own setting is used. Restored afterwards. |
| `AllowCatchUp` | no | `true` / `false`: Settings > Allow Catch-up during the challenge. Without it the player's own setting is used. Restored afterwards. |
| `ConVars` | no | Unit Vehicles settings used during the challenge, for example `{ "unitvehicle_neverevade": "1" }`. Only `unitvehicle_` settings are allowed. The old values are restored when the challenge ends. |

### Goal types

| `Type` | `Target` | Completed when |
|---|---|---|
| `bounty` | bounty | the pursuit bounty reaches the target |
| `infractions` | count | the player committed that many infractions |
| `costtostate` | dollars | the Cost to State reaches the target (see below) |
| `roadblocks` | count | that many roadblocks were dodged (the map needs Roadblocks) |
| `spikestrips` | count | that many spike strips were dodged |
| `tradepaint` | count | that many Units were rammed |
| `takedowns` | count | that many Units were disabled |
| `heat` | Heat Level | the pursuit reaches that Heat Level (set `MaxHeat` high enough) |
| `survive` | seconds | the pursuit lasted that long |
| `evade` | seconds or `0` | the player evaded. With a target above 0, they must evade within that time. |
| `evade_after` | seconds | the pursuit lasted that long **and then** the player evaded. Evading earlier fails. |

**Cost to State** adds up: $250 per Unit rammed, $2,000 per roadblock dodged, $1,500 per spike strip dodged, $500 per property damage infraction, and per Unit disabled: Patrol $2,500, Support $3,500, Pursuit $5,000, Interceptor $7,500, Special $10,000, Commander $15,000, Helicopter $50,000. Addons can change these in `UVChallenges.CostValues`.

A challenge **fails** when the player is busted, the vehicle is wrecked, the player stays out of the vehicle longer than `ExitTime`, the time limit runs out, or the pursuit ends (evaded) before every goal is reached.

---

## Multiplayer

When a player starts a challenge on a server with other players, a lobby opens for `unitvehicle_challenges_lobbytime` seconds (15 by default). Everyone gets a message and can join from the Challenge Series menu or with `uv_challenge_join`. The host can start early or cancel.

- Every player gets their own vehicle. They spawn on the challenge's `Spawns` for the map (first player on the first one, and so on). When there are more players than listed spawns, or none are listed, the rest are placed in a grid two cars wide behind the first spot. Spots blocked by players, vehicles or walls are skipped.
- All players are chased in the same pursuit. Goals, results and progress are per player. A player who finishes leaves the pursuit while the others keep going.
- Roadblocks and spike strips are counted for the whole pursuit by Unit Vehicles, so in a group challenge a dodge counts for everyone.
- With `RequireEvade`, every player can only evade once they reached their own goals.

---

## Vehicle preset file

There are two formats. Both can be saved as a file in `challengevehicles`, or written directly in a challenge's `Vehicle` field.

### 1. Simple format (any vehicle base)

```json
{
	"Name": "Chevrolet Corvette C7 (Lime)",
	"Class": "uv_corvettec7uc",
	"Skin": 2,
	"Color": "120,220,20,255",
	"Bodygroups": { "0": 1, "12": 1, "15": 1 },
	"SubMaterials": { "3": "models/debug/debugwhite" },
	"DT": { "MaxRPMTorque": 9500 }
}
```

| Field | Description |
|---|---|
| `Class` | Spawn class of the vehicle: a Glide or LVS entity class, a simfphys spawn name, or a Half-Life 2 vehicle name from the Vehicles spawn list. |
| `Color` | `"r,g,b,a"` |
| `Skin` | Skin number. |
| `Bodygroups` | `{ "bodygroup id": value }`. The id can also be the bodygroup's name. |
| `SubMaterials` | `{ "material index": "material path" }` |
| `DT` | Network variable overrides, for example Glide tuning (`MaxRPMTorque`, `BrakePower`, `SpringStrength`, ...). |
| `Fields` | Values set directly on the entity table, for example Glide nitrous settings (`NitrousPower`). |

### 2. Racer Manager format (Glide and LVS)

Files saved by the **Racer Manager** or **Unit Manager** tool (`data/unitvehicles/glide/racers/*.json`) can be copied into `challengevehicles` as they are. The colour stored in the file is always used. You can add `Bodygroups`, `Skin` or `Color` on top to change the look.

### Saving the vehicle you are driving

The easiest way: spawn a vehicle, paint it, set its skin and bodygroups and tune it, get in, then use **Challenge Series > Options > Save current vehicle as challenge vehicle** (or `uv_challenge_savevehicle mypack_corvette` in the console). The preset is written to `data/unitvehicles/challengevehicles/mypack_corvette.json` and can be used straight away with `"Vehicle": "mypack_corvette"`.

---

## Bodygroups of the Unit Vehicles cars

To make the included police cars look like civilian cars, use the undercover (`uc`) class, skin `2`, and hide the light bar and lights:

| Class | Civilian bodygroups |
|---|---|
| `uv_corvettec7uc` | `{ "0": 1, "9": 2, "10": 2, "12": 1, "13": 2, "14": 2, "15": 1 }` |
| `uv_chargerbeeuc` | `{ "0": 1, "11": 2, "12": 2, "14": 1, "15": 2, "16": 2, "17": 1 }` |
| `uv_fordcrownvicuc` | `{ "0": 1, "7": 2, "8": 2, "9": 1, "10": 2, "11": 2, "12": 1 }` |
| `uv_fordexploreruc` | `{ "0": 1, "8": 2, "9": 2, "11": 1, "12": 2, "13": 2, "14": 1 }` |
| `uv_coloradozr2uc` | `{ "0": 1, "6": 2, "7": 2, "9": 1, "10": 2, "11": 2, "12": 1 }` |
| `uv_rhinotruck` | `{ "5": 2, "6": 2, "8": 1 }` |

---

## Console commands

| Command | Description |
|---|---|
| `uv_challenge_start <file name>` | Starts a challenge (same rules as the menu). |
| `uv_challenge_join` | Joins the challenge another player just started (multiplayer). |
| `uv_challenge_abort` | Leaves / aborts your challenge. A superadmin who is not taking part aborts it for everyone. |
| `uv_challenge_reload` | Reloads every challenge and vehicle file (superadmin). |
| `uv_challenge_list` | Prints every loaded challenge (superadmin). |
| `uv_challenge_savevehicle <name>` | Saves the vehicle you are driving as a vehicle preset (superadmin). |

| Setting | Default | Description |
|---|---|---|
| `unitvehicle_challenges_sequential` | 1 | Unlock challenges one after another. |
| `unitvehicle_challenges_endpursuit` | 1 | End the pursuit when a challenge ends. |
| `unitvehicle_challenges_lobbytime` | 15 | Multiplayer: seconds other players have to join a challenge. |
| `unitvehicle_challenges_exittime` | 10 | Seconds a player may spend outside the challenge vehicle. |
| `unitvehicle_challenges_allowplayers` | 0 | Let non-admins start challenges in multiplayer. |
| `unitvehicle_challenges_hud` | 1 | (client) Show the progress panel. |
| `unitvehicle_challenges_hud_y` | 0.14 | (client) Vertical position of the progress panel. |

Progress is saved per player in `data/uvchallenges/<SteamID64>.json` on the server.

---

## For Lua developers

```lua
-- Add a goal type (shared file)
UVChallenges.RegisterGoal( "airtime", {
	label = "uv.mypack.goal.airtime",              -- "Get %s of air time"
	format = UVChallenges.FormatTime,
	Value = function( state ) return state.myAirTime or 0 end, -- server: current value
} )

-- Server hooks
hook.Add( "UVChallengeStarted", "MyAddon", function( id, ply, vehicle ) end )
hook.Add( "UVChallengeEnded", "MyAddon", function( id, success, reason, ply, vehicle, seconds ) end )

-- Client: change the menu icons
UVChallenges.MenuIcon = "mypack/challenges.png"
UVChallenges.SeriesIcon = "mypack/series.png"
```

`state` is `UVChallenges.Active` on the server (`state.veh`, `state.ply`, `state.def`, ...).

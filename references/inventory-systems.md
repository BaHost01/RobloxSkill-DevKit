# Roblox Inventory Systems Reference

---

## 1. Overview

Inventory systems manage the lifecycle of items a player owns, equips, trades, and consumes. Load and initialize the inventory system when:

- **Building inventory UI** -- The player opens their backpack, equipment screen, or any item management interface.
- **Items and equipment** -- The player picks up loot, equips gear, or consumes items during gameplay.
- **Trading** -- Two players negotiate and swap items in a secure, server-validated transaction.
- **Shops and stores** -- The player buys from or sells to NPC vendors.

The core principle is **server authority**: the server owns all inventory state, and the client is only a rendering layer. Every mutation flows through the server, which validates ownership, capacity, and legality before committing changes.

---

## 2. Item Data Architecture

### Item Definitions (Shared Schema)

Item definitions are static, read-only templates that describe what an item *is*. Store them in a shared `ModuleScript` inside `ReplicatedStorage` so both server and client can reference them without duplication.

```luau
-- ReplicatedStorage/Shared/ItemDefinitions.luau
local ItemDefinitions = {
    [1001] = {
        Id = 1001,
        Name = "Iron Sword",
        Description = "A sturdy blade forged from iron.",
        Rarity = "Common",
        Category = "Weapon",
        Stats = { Attack = 10, Speed = 1.2 },
        Icon = "rbxassetid://123456789",
        Stackable = false,
        MaxStack = 1,
    },
    [1002] = {
        Id = 1002,
        Name = "Health Potion",
        Description = "Restores 50 HP.",
        Rarity = "Common",
        Category = "Consumable",
        Stats = { HealAmount = 50 },
        Icon = "rbxassetid://123456790",
        Stackable = true,
        MaxStack = 99,
    },
    [2001] = {
        Id = 2001,
        Name = "Dragon Helmet",
        Description = "Helm forged from dragon scales.",
        Rarity = "Legendary",
        Category = "Helmet",
        Stats = { Defense = 45, FireResist = 20 },
        Icon = "rbxassetid://123456791",
        Stackable = false,
        MaxStack = 1,
    },
    [2002] = {
        Id = 2002,
        Name = "Leather Boots",
        Description = "Light boots that increase movement speed.",
        Rarity = "Uncommon",
        Category = "Boots",
        Stats = { Defense = 5, Speed = 1.5 },
        Icon = "rbxassetid://123456792",
        Stackable = false,
        MaxStack = 1,
    },
}

return ItemDefinitions
```

### Item Instances (Player-Specific Data)

An item instance is a player's copy of an item. It references the definition by `itemId` and stores instance-specific data like quantity, durability, or enchantments. Never duplicate the full definition into instance data.

```luau
-- Example item instance stored in a player's inventory slot
local item = {
    itemId = 1001,          -- references ItemDefinitions[1001]
    quantity = 1,           -- always 1 for non-stackable
    metadata = {
        durability = 85,    -- instance-specific
        enchantments = { "Sharpness II" },
        uuid = "a1b2c3d4",  -- unique instance identifier for trading/logging
    },
}
```

Key rules:
- `itemId` is the only link to the definition. All display data (name, icon, stats) comes from `ItemDefinitions[itemId]`.
- `metadata` holds mutable, instance-specific state.
- Generate a `uuid` for non-stackable items so individual copies are distinguishable (critical for trading and logging).

---

## 3. Inventory Storage

### Server-Side Inventory Table

The server maintains each player's inventory as a Luau table. Two common layouts exist and can be combined.

**Slot-based (fixed slots):**

Used for equipment where each slot has a specific purpose. Slots are keyed by name.

```luau
local equipment = {
    Weapon = nil,       -- one item instance or nil
    Helmet = nil,
    Armor = nil,
    Boots = nil,
    Accessory1 = nil,
    Accessory2 = nil,
}
```

**List-based (dynamic backpack):**

Used for general inventory where items fill sequential slots up to a capacity limit.

```luau
local backpack = {
    -- [slotIndex] = itemInstance
    [1] = { itemId = 1002, quantity = 10, metadata = {} },
    [2] = { itemId = 1001, quantity = 1, metadata = { durability = 100, uuid = "x1y2" } },
    -- slots 3..maxSlots are nil (empty)
}
```

### Capacity and Overflow

```luau
local MAX_BACKPACK_SLOTS = 30

local function getUsedSlotCount(backpack: { [number]: any }): number
    local count = 0
    for _ in backpack do
        count += 1
    end
    return count
end

local function hasSpace(backpack: { [number]: any }): boolean
    return getUsedSlotCount(backpack) < MAX_BACKPACK_SLOTS
end
```

Overflow handling strategies:
- **Reject** -- Refuse the action and notify the player ("Inventory full").
- **Mailbox / overflow stash** -- Store overflow items in a secondary collection the player can retrieve later.
- **Drop to ground** -- Spawn the item in the world near the player (risky if other players can loot it).

Always check capacity *before* committing an add operation. Never silently discard items.

---

## 4. Equipment System

### Equip Slots

```luau
local EQUIP_SLOTS = {
    "Weapon",
    "Helmet",
    "Armor",
    "Boots",
    "Accessory1",
    "Accessory2",
}

-- Map item categories to valid equip slots
local CATEGORY_TO_SLOT: { [string]: { string } } = {
    Weapon    = { "Weapon" },
    Helmet    = { "Helmet" },
    Armor     = { "Armor" },
    Boots     = { "Boots" },
    Accessory = { "Accessory1", "Accessory2" },
}
```

### Equip Flow

1. **Validate ownership** -- Confirm the item exists in the player's backpack.
2. **Validate slot compatibility** -- Ensure the item's category matches the target slot.
3. **Unequip current** -- If the target slot is occupied, move the current item back to backpack (requires space check).
4. **Remove from backpack** -- Take the item out of the backpack slot.
5. **Place in equip slot** -- Assign the item instance to the equipment table.
6. **Apply stat bonuses** -- Recalculate the player's stats.
7. **Update visuals** -- Attach the Tool or Accessory to the character model.

### Unequip Flow

Reverse of equip: validate backpack has space, remove from equip slot, add to backpack, remove stat bonuses, remove visual.

### Code Example

```luau
-- Illustrative method inside an existing InventoryManager with the named helpers

local function getItemDef(itemId: number)
    return ItemDefinitions[itemId]
end

local function findBackpackSlot(playerData, itemId: number, uuid: string?): number?
    for slot, item in playerData.backpack do
        if item.itemId == itemId then
            if uuid == nil or (item.metadata and item.metadata.uuid == uuid) then
                return slot
            end
        end
    end
    return nil
end

local function findEmptyBackpackSlot(playerData): number?
    for i = 1, MAX_BACKPACK_SLOTS do
        if playerData.backpack[i] == nil then
            return i
        end
    end
    return nil
end

function InventoryManager.equip(player: Player, backpackSlot: number, equipSlot: string): (boolean, string?)
    local playerData = InventoryManager._getPlayerData(player)
    if not playerData then
        return false, "Player data not found"
    end

    local item = playerData.backpack[backpackSlot]
    if not item then
        return false, "No item in that backpack slot"
    end

    local def = getItemDef(item.itemId)
    if not def then
        return false, "Unknown item"
    end

    -- Validate slot compatibility
    local validSlots = CATEGORY_TO_SLOT[def.Category]
    if not validSlots or not table.find(validSlots, equipSlot) then
        return false, "Item cannot be equipped in that slot"
    end

    -- If slot is occupied, ensure we have room to unequip
    local currentEquip = playerData.equipment[equipSlot]
    if currentEquip then
        local emptySlot = findEmptyBackpackSlot(playerData)
        if not emptySlot then
            return false, "Inventory full, cannot unequip current item"
        end
        -- Move current equipment to backpack
        playerData.backpack[emptySlot] = currentEquip
    end

    -- Move item from backpack to equipment
    playerData.equipment[equipSlot] = item
    playerData.backpack[backpackSlot] = nil

    -- Recalculate stats
    InventoryManager._recalculateStats(player)

    -- Update character visuals
    InventoryManager._updateVisuals(player, equipSlot, item)

    return true, nil
end
```

### Visual Updates

```luau
function InventoryManager._updateVisuals(player: Player, equipSlot: string, item: any?)
    local character = player.Character
    if not character then return end

    if equipSlot == "Weapon" then
        -- Remove existing tool
        for _, tool in character:GetChildren() do
            if tool:IsA("Tool") and tool:GetAttribute("EquipSlot") == "Weapon" then
                tool:Destroy()
            end
        end
        -- Add new tool if item provided
        if item then
            local def = getItemDef(item.itemId)
            local toolTemplate = ServerStorage.Tools:FindFirstChild(def.Name)
            if toolTemplate then
                local tool = toolTemplate:Clone()
                tool:SetAttribute("EquipSlot", "Weapon")
                tool.Parent = character
            end
        end
    elseif equipSlot == "Helmet" or equipSlot == "Armor" or equipSlot == "Boots" then
        -- Handle Accessories attached to the Humanoid
        local humanoid = character:FindFirstChildOfClass("Humanoid")
        if not humanoid then return end

        -- Remove old accessory for this slot
        for _, acc in character:GetChildren() do
            if acc:IsA("Accessory") and acc:GetAttribute("EquipSlot") == equipSlot then
                acc:Destroy()
            end
        end
        -- Add new accessory
        if item then
            local def = getItemDef(item.itemId)
            local accTemplate = ServerStorage.Accessories:FindFirstChild(def.Name)
            if accTemplate then
                local acc = accTemplate:Clone()
                acc:SetAttribute("EquipSlot", equipSlot)
                humanoid:AddAccessory(acc)
            end
        end
    end
end
```

---

## 5. Loot / Drop Systems

### Rarity Weights

Standard rarity tiers with drop weights:

| Rarity    | Weight | Approximate Chance |
|-----------|--------|--------------------|
| Common    | 60     | 60%                |
| Uncommon  | 25     | 25%                |
| Rare      | 10     | 10%                |
| Epic      | 4      | 4%                 |
| Legendary | 1      | 1%                 |

### Drop Tables

Each enemy or chest defines a drop table listing which items can drop and at what rarity:

```luau
local DropTables = {
    Goblin = {
        { itemId = 1001, rarity = "Common" },
        { itemId = 1002, rarity = "Common" },
        { itemId = 1003, rarity = "Uncommon" },
        { itemId = 2001, rarity = "Legendary" },
    },
    TreasureChest = {
        { itemId = 1003, rarity = "Uncommon" },
        { itemId = 1004, rarity = "Rare" },
        { itemId = 2001, rarity = "Epic" },
        { itemId = 2002, rarity = "Legendary" },
    },
}
```

### Weighted Random Selection Algorithm

```luau
local RARITY_WEIGHTS: { [string]: number } = {
    Common = 60,
    Uncommon = 25,
    Rare = 10,
    Epic = 4,
    Legendary = 1,
}

local function weightedRandomPick(dropTable: { { itemId: number, rarity: string } }): number?
    -- Build weighted entries
    local entries = {}
    local totalWeight = 0
    for _, entry in dropTable do
        local weight = RARITY_WEIGHTS[entry.rarity] or 0
        if weight > 0 then
            totalWeight += weight
            table.insert(entries, { itemId = entry.itemId, weight = weight })
        end
    end

    if totalWeight == 0 then
        return nil
    end

    -- Roll
    local roll = math.random() * totalWeight
    local cumulative = 0
    for _, entry in entries do
        cumulative += entry.weight
        if roll < cumulative then
            return entry.itemId
        end
    end

    -- Fallback (should not reach here)
    return entries[#entries].itemId
end
```

### Guaranteed drop after a threshold

Keep each counter with the player's state, keyed by drop pool. Decide whether a guarantee
applies on attempt N or N+1. Derive eligible entries before spending a roll. Record the item
and counter change together only when the item can actually be delivered. Test a full bag,
a pool with no eligible items, a manually granted item and a retry at the threshold.
These examples concern free gameplay drops. Review current platform rules separately for
anything acquired with paid currency.

## 6. Trade ownership

Represent a draft by server-assigned ID, participant IDs, version and item instance IDs.
Each change clears both confirmations. Show a final server-computed preview. Reject duplicate
IDs, equipped or locked items, and stale confirmations. Recheck capacity in both directions.

For session-only items, construct both next inventories on copies. Acquire both participants
in a stable order, revalidate versions, then commit without yielding. Cancel on disconnect
before commit. After commit, use the transaction ID to answer a retried request without moving
items again. A UI animation cannot be part of the commit.

For durable trade, two datastore keys do not commit together. Use a recoverable transaction
record with reservations, an explicit decision and idempotent application on each side.
Reconcile interrupted work on rejoin. Keep affected items locked until the decision is known.
Do not enable cross-profile trading before a crash between any two steps is recoverable.

## 7. Shop and crafting

[Shop.luau](../recipes/Shop.luau) implements a server-owned stack purchase. The caller supplies
a trusted catalog and a loaded bag. The player supplies item ID, quantity and last displayed
revision. Use one revision for all operations on the same bag, including free grants and
crafting. The sample is an in-memory operation and does not authorize any paid purchase.

```luau
local Shop = require(script.Parent.Shop)
local bag = {revision = 0, coins = 50, items = {}}
local catalog = {Seed = {price = 10, limit = 4}}
local ok, reason = Shop.buy(bag, catalog, "Seed", 3, 0)
assert(ok and bag.coins == 20 and bag.items.Seed == 3)
local replay = Shop.buy(bag, catalog, "Seed", 1, 0)
assert(not replay and bag.coins == 20)
```

Check proximity to a valid vendor, a server rate budget and the session's identity before
calling this module. On rejection send a fresh private snapshot. For crafting, aggregate
repeated ingredient IDs first, verify every requirement, reserve output capacity and commit
ingredients with the result. Never consume partial ingredients on a failed recipe.

## 8. Durable inventory

Persist stable IDs, quantities and validated mutable metadata. Recreate tools from server-owned
templates after load. Serialize sparse slots using explicit records, preserve item versions and
reject unknown future schemas. A failed read leaves the bag unavailable. Never replace it with
writable defaults. See [profile ownership](datastore-persistence.md) and
[receipt handling](monetization-systems.md) for durable value.

Test over-capacity, repeated purchase, two requests for the same slot, stale revisions,
respawn with equipped gear, and a disconnect at each transaction stage. Run
[the transaction spec](../recipes/Shop.spec.luau) with standalone Luau.

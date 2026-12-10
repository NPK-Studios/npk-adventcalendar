QBCore: wklej do `qb-core/shared/items.lua`, przed ostatnim `}`.

```lua
['burger'] = {
    ['name'] = 'burger',
    ['label'] = 'Burger',
    ['weight'] = 220,
    ['type'] = 'item',
    ['image'] = 'burger.png',
    ['unique'] = false,
    ['useable'] = true,
    ['shouldClose'] = true,
    ['combinable'] = nil,
    ['description'] = 'Burger'
},

['water'] = {
    ['name'] = 'water',
    ['label'] = 'Water',
    ['weight'] = 500,
    ['type'] = 'item',
    ['image'] = 'water.png',
    ['unique'] = false,
    ['useable'] = true,
    ['shouldClose'] = true,
    ['combinable'] = nil,
    ['description'] = 'Woda'
},
```

ESX: wykonaj w bazie:

```sql
INSERT IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`) VALUES
    ('burger', 'Burger', 1, 0, 1),
    ('water', 'Water', 1, 0, 1);
```

`burger` i `water` są domyślnie w `ox_inventory/data/items.lua`. Jeśli je usunąłeś, wklej przed ostatnim `}`:

```lua
['burger'] = {
    label = 'Burger',
    weight = 220,
    client = {
        status = { hunger = 200000 },
        anim = 'eating',
        prop = 'burger',
        usetime = 2500,
    },
},

['water'] = {
    label = 'Water',
    weight = 500,
    client = {
        status = { thirst = 200000 },
        anim = { dict = 'mp_player_intdrink', clip = 'loop_bottle' },
        prop = { model = `prop_ld_flow_bottle`, pos = vec3(0.03, 0.03, 0.02), rot = vec3(0.0, 0.0, -1.5) },
        usetime = 2500,
        cancel = true,
    },
},
```

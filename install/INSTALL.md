# npk-adventcalendar — Instalacja

## 1. Zasoby

Te zasoby muszą startować przed `npk-adventcalendar`:

```cfg
ensure oxmysql
ensure ox_lib
ensure twoj-ekwipunek
ensure npk-bridge
ensure npk-adventcalendar
```

## 2. Baza danych

Wykonaj [`npk_adventcalendar.sql`](npk_adventcalendar.sql). Skrypt sam tworzy tę tabelę przy starcie, więc SQL jest potrzebny tylko wtedy, gdy użytkownik bazy nie ma prawa `CREATE`.

| Tabela | Do czego |
|---|---|
| `npk_adventcalendar` | odebrane prezenty i postęp zadania dnia, osobno dla każdej postaci i roku |

Postać rozpoznaje identyfikator z frameworka (`Bridge.Framework.getUniqueId`).

## 3. Obsługiwane ekwipunki

Działa z każdym ekwipunkiem obsługiwanym przez npk-bridge. Kalendarz nie ma własnego przedmiotu: ekwipunek tylko wydaje nagrody (`Bridge.Inventory.canCarryItem` i `addItem`). Ekwipunek wykrywa bridge sam przy `Config.Inventory = 'auto'` w `npk-bridge/config.lua`.

| Ekwipunek (`Config.Inventory`) | Itemy |
|---|---|
| `ox_inventory` | [`ox_inventory.md`](ox_inventory.md) |
| `qb-inventory` | [`qb-inventory.md`](qb-inventory.md) |
| `ps-inventory` | [`ps-inventory.md`](ps-inventory.md) |
| `jpr-inventory` | [`jpr-inventory.md`](jpr-inventory.md) |
| `qs-inventory` | [`qs-inventory.md`](qs-inventory.md) |
| `tgiann-inventory` | [`tgiann-inventory.md`](tgiann-inventory.md) |
| `codem-inventory` | [`codem-inventory.md`](codem-inventory.md) |
| `origen_inventory` | [`origen_inventory.md`](origen_inventory.md) |
| `core_inventory` | [`core_inventory.md`](core_inventory.md) |
| `ak47_inventory` | [`ak47_inventory.md`](ak47_inventory.md) |
| `jaksam_inventory` | [`jaksam_inventory.md`](jaksam_inventory.md) |
| `S-inventory` | [`S-inventory.md`](S-inventory.md) |

## 4. Itemy nagród

Każdy item z `shared/config-gifts.lua` (prezenty dzienne i `Config.Bonus`) musi istnieć w ekwipunku, inaczej gracz go nie dostanie. Domyślne nagrody to `burger` i `water`.

1. Otwórz plik swojego ekwipunku z tabeli wyżej, np. [`qb-inventory.md`](qb-inventory.md).
2. Wklej itemy tam, gdzie wskazuje plik (**przed ostatnim zamykającym `}`**), albo wykonaj podany SQL.
3. Dodaj grafiki `burger.png` i `water.png` do folderu z grafikami ekwipunku. Oba pliki są w `ox_inventory/web/images/`.
4. Zrestartuj ekwipunek, potem `npk-adventcalendar`.

| Item | Nazwa | Gdzie użyty |
|---|---|---|
| `burger` | Burger | nagroda dzienna, nagroda główna, przykładowe zadanie `tasks.eat_burgers` |
| `water` | Water | nagroda dzienna, nagroda główna |

Gdy zmienisz nagrody na własne itemy, dodaj je do ekwipunku tak samo. Jeśli `burger` i `water` już masz, nic nie dodajesz.

## 5. Zadania

Pole `item` w zadaniu (np. `task = { item = 'burger', count = 10 }`) liczy użycia przedmiotu automatycznie tylko w ox_inventory, przez event `ox_inventory:usedItem`. Przy pozostałych ekwipunkach postęp dodajesz eksportem po stronie serwera, np. w miejscu, gdzie przedmiot jest używany:

```lua
exports['npk-adventcalendar']:UpdateTask(source, day, 1)
```

## 6. Komenda

`/calendar` otwiera kalendarz (nazwa w `Config.Command.name`). Komenda jest dla każdego gracza, bez uprawnień.

## 7. Język

`Config.Language` w `shared/config.lua`, 20 języków: `ar`, `bg`, `cs`, `de`, `en`, `es`, `fr`, `hu`, `it`, `ja`, `ko`, `nl`, `pl`, `pt`, `ro`, `ru`, `sv`, `tr`, `uk`, `zh`. Pliki są w `locales/`. Gdy pliku wybranego języka nie ma, kalendarz działa po angielsku.

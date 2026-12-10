Dodaj itemy w panelu jaksam_inventory albo wykonaj w bazie:

```sql
INSERT IGNORE INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`) VALUES
    ('burger', 'Burger', 1, 0, 1),
    ('water', 'Water', 1, 0, 1);
```

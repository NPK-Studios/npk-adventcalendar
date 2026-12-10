CREATE TABLE IF NOT EXISTS `npk_adventcalendar` (
    `identifier` VARCHAR(64) NOT NULL,
    `year` SMALLINT UNSIGNED NOT NULL,
    `claimed` LONGTEXT NOT NULL,
    `progress` INT NOT NULL DEFAULT 0,
    `progress_day` TINYINT UNSIGNED NOT NULL DEFAULT 0,
    PRIMARY KEY (`identifier`, `year`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

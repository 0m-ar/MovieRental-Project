CREATE TABLE IF NOT EXISTS `dim_date` (
    `date_key` INT NOT NULL,
    `full_date` DATE NOT NULL,
    `year` INT NOT NULL,
    `quarter` INT NOT NULL,
    `month` INT NOT NULL,
    `day` INT NOT NULL,
    `weekday` VARCHAR(160) NOT NULL,
    PRIMARY KEY (`date_key`),
    UNIQUE (`full_date`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS `dim_customer` (
    `customer_key` INT NOT NULL,
    `customer_id` INT NOT NULL,
    `full_name` VARCHAR(160) NOT NULL,
    `city` VARCHAR(160) NOT NULL,
    `country` VARCHAR(160) NOT NULL,
    `active` TINYINT NOT NULL,
    PRIMARY KEY (`customer_key`),
    UNIQUE (`customer_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS `dim_staff` (
    `staff_key` INT NOT NULL,
    `staff_id` INT NOT NULL,
    `full_name` VARCHAR(160) NOT NULL,
    `store_id` INT NOT NULL,
    PRIMARY KEY (`staff_key`),
    UNIQUE (`staff_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS `dim_store` (
    `store_key` INT NOT NULL,
    `store_id` INT NOT NULL,
    `address` VARCHAR(160) NOT NULL,
    `city` VARCHAR(160) NOT NULL,
    `country` VARCHAR(160) NOT NULL,
    PRIMARY KEY (`store_key`),
    UNIQUE (`store_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS `dim_film` (
    `film_key` INT NOT NULL,
    `film_id` INT NOT NULL,
    `title` VARCHAR(160) NOT NULL,
    `language` VARCHAR(160) NOT NULL,
    `rental_duration` INT NOT NULL,
    `rental_rate` DECIMAL(7,2) NOT NULL,
    `length` INT NOT NULL,
    `rating` VARCHAR(160) NOT NULL,
    PRIMARY KEY (`film_key`),
    UNIQUE (`film_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS `dim_category` (
    `category_key` INT NOT NULL,
    `category_id` INT NOT NULL,
    `name` VARCHAR(160) NOT NULL,
    PRIMARY KEY (`category_key`),
    UNIQUE (`category_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS `dim_inventory` (
    `inventory_key` INT NOT NULL,
    `inventory_id` INT NOT NULL,
    PRIMARY KEY (`inventory_key`),
    UNIQUE (`inventory_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS `bridge_film_category` (
    `film_key` INT NOT NULL,
    `category_key` INT NOT NULL,
    `allocation_weight` DOUBLE NOT NULL,
    PRIMARY KEY (`film_key`, `category_key`),
    FOREIGN KEY (`film_key`) REFERENCES `dim_film` (`film_key`),
    FOREIGN KEY (`category_key`) REFERENCES `dim_category` (`category_key`),
    CHECK (`allocation_weight` > 0 AND `allocation_weight` <= 1)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS `fact_rental` (
    `rental_id` INT NOT NULL,
    `rental_date_key` INT NOT NULL,
    `return_date_key` INT NULL,
    `inventory_key` INT NOT NULL,
    `customer_key` INT NOT NULL,
    `staff_key` INT NOT NULL,
    `store_key` INT NOT NULL,
    `film_key` INT NOT NULL,
    `rental_count` TINYINT NOT NULL,
    `returned_count` TINYINT NOT NULL,
    `actual_days` DOUBLE NULL,
    `expected_days` INT NOT NULL,
    `late_days` DOUBLE NULL,
    `late_return_flag` TINYINT NULL,
    PRIMARY KEY (`rental_id`),
    FOREIGN KEY (`rental_date_key`) REFERENCES `dim_date` (`date_key`),
    FOREIGN KEY (`return_date_key`) REFERENCES `dim_date` (`date_key`),
    FOREIGN KEY (`inventory_key`) REFERENCES `dim_inventory` (`inventory_key`),
    FOREIGN KEY (`customer_key`) REFERENCES `dim_customer` (`customer_key`),
    FOREIGN KEY (`staff_key`) REFERENCES `dim_staff` (`staff_key`),
    FOREIGN KEY (`store_key`) REFERENCES `dim_store` (`store_key`),
    FOREIGN KEY (`film_key`) REFERENCES `dim_film` (`film_key`),
    CHECK (`return_date_key` IS NULL OR `return_date_key` >= `rental_date_key`),
    CHECK (`returned_count` IN (0, 1) AND `rental_count` = 1)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS `fact_payment` (
    `payment_id` INT NOT NULL,
    `rental_id` INT NOT NULL,
    `payment_date_key` INT NOT NULL,
    `customer_key` INT NOT NULL,
    `staff_key` INT NOT NULL,
    `store_key` INT NOT NULL,
    `film_key` INT NOT NULL,
    `amount_cents` INT NOT NULL,
    `payment_count` TINYINT NOT NULL,
    PRIMARY KEY (`payment_id`),
    FOREIGN KEY (`payment_date_key`) REFERENCES `dim_date` (`date_key`),
    FOREIGN KEY (`customer_key`) REFERENCES `dim_customer` (`customer_key`),
    FOREIGN KEY (`staff_key`) REFERENCES `dim_staff` (`staff_key`),
    FOREIGN KEY (`store_key`) REFERENCES `dim_store` (`store_key`),
    FOREIGN KEY (`film_key`) REFERENCES `dim_film` (`film_key`),
    CHECK (`amount_cents` >= 0 AND `payment_count` = 1)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS `fact_inventory` (
    `snapshot_date_key` INT NOT NULL,
    `inventory_key` INT NOT NULL,
    `film_key` INT NOT NULL,
    `store_key` INT NOT NULL,
    `inventory_count` TINYINT NOT NULL,
    `rented_count` TINYINT NOT NULL,
    `available_count` TINYINT NOT NULL,
    PRIMARY KEY (`snapshot_date_key`, `inventory_key`),
    FOREIGN KEY (`snapshot_date_key`) REFERENCES `dim_date` (`date_key`),
    FOREIGN KEY (`inventory_key`) REFERENCES `dim_inventory` (`inventory_key`),
    FOREIGN KEY (`film_key`) REFERENCES `dim_film` (`film_key`),
    FOREIGN KEY (`store_key`) REFERENCES `dim_store` (`store_key`),
    CHECK (`inventory_count` = 1 AND `rented_count` IN (0, 1) AND `available_count` = 1 - `rented_count`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE `Users` (
    `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
    `name` VARCHAR(255) NOT NULL,
    `email` VARCHAR(255) NOT NULL,
    `password` VARCHAR(255) NOT NULL,
    `phone` VARCHAR(255) NOT NULL,
    `adress` VARCHAR(255) NOT NULL,
    `photo` VARCHAR(255) NOT NULL,
    `role_id` BIGINT UNSIGNED NOT NULL,
    `created_at` BIGINT NOT NULL,
    `update_at` BIGINT NOT NULL
);

CREATE TABLE `Roles` (
    `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
    `name` VARCHAR(255) NOT NULL
);

CREATE TABLE `Categories` (
    `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
    `name` VARCHAR(255) NOT NULL,
    `description` VARCHAR(255) NOT NULL,
    `created_at` BIGINT NOT NULL,
    `update_at` BIGINT NOT NULL
);

CREATE TABLE `Products` (
    `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
    `user_id` BIGINT UNSIGNED NOT NULL,
    `name` VARCHAR(255) NOT NULL,
    `description` VARCHAR(255) NOT NULL,
    `price` DECIMAL(8, 2) NOT NULL,
    `quantity` INT NOT NULL,
    `category_id` BIGINT UNSIGNED NOT NULL,
    `status` VARCHAR(255) NOT NULL,
    `created_at` BIGINT NOT NULL,
    `update_at` BIGINT NOT NULL
);

CREATE TABLE `Customers` (
    `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
    `ruc` BIGINT NOT NULL,
    `name` VARCHAR(255) NOT NULL,
    `email` VARCHAR(255) NOT NULL,
    `phone` VARCHAR(255) NOT NULL,
    `address` VARCHAR(255) NOT NULL,
    `photo` VARCHAR(255) NOT NULL,
    `status` VARCHAR(255) NOT NULL,
    `created_at` BIGINT NOT NULL,
    `update_at` BIGINT NOT NULL
);

CREATE TABLE `Suppliers` (
    `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
    `ruc` BIGINT NOT NULL,
    `name` VARCHAR(255) NOT NULL,
    `email` VARCHAR(255) NOT NULL,
    `phone` VARCHAR(255) NOT NULL,
    `address` VARCHAR(255) NOT NULL,
    `photo` VARCHAR(255) NOT NULL,
    `status` VARCHAR(255) NOT NULL,
    `created_at` BIGINT NOT NULL,
    `update_at` BIGINT NOT NULL
);

CREATE TABLE `Compras` (
    `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
    `supplier_id` BIGINT UNSIGNED NOT NULL,
    `user_id` BIGINT UNSIGNED NOT NULL,
    `tipodocumento_id` BIGINT UNSIGNED NOT NULL,
    `total_cost` DECIMAL(8, 2) NOT NULL,
    `purchase_date` DATE NOT NULL,
    `status` BIGINT NOT NULL,
    `created_at` BIGINT NOT NULL,
    `updated_at` BIGINT NOT NULL
);

CREATE TABLE `detalle_compras` (
    `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
    `purchase_id` BIGINT UNSIGNED NOT NULL,
    `product_id` BIGINT UNSIGNED NOT NULL,
    `quantity` INT NOT NULL,
    `unit_cost` DECIMAL(8, 2) NOT NULL,
    `subtotal` DECIMAL(8, 2) NOT NULL,
    `created_at` BIGINT NOT NULL,
    `updated_at` BIGINT NOT NULL
);

CREATE TABLE `Ventas` (
    `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
    `customer_id` BIGINT UNSIGNED NOT NULL,
    `user_id` BIGINT UNSIGNED NOT NULL,
    `tipodocumento_id` BIGINT UNSIGNED NOT NULL,
    `total_price` DECIMAL(8, 2) NOT NULL,
    `sale_date` DATE NOT NULL,
    `status` VARCHAR(255) NOT NULL,
    `payment_method` VARCHAR(255) NOT NULL,
    `created_at` BIGINT NOT NULL,
    `updated_at` BIGINT NOT NULL
);

CREATE TABLE `detalle_ventas` (
    `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
    `sales_id` BIGINT UNSIGNED NOT NULL,
    `product_id` BIGINT UNSIGNED NOT NULL,
    `quantity` INT NOT NULL,
    `unit_price` DECIMAL(8, 2) NOT NULL,
    `subtotal` DECIMAL(8, 2) NOT NULL,
    `created_at` BIGINT NOT NULL,
    `update_at` BIGINT NOT NULL
);

CREATE TABLE `Inventories` (
    `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
    `product_id` BIGINT UNSIGNED NOT NULL,
    `type` VARCHAR(255) NOT NULL,
    `quantity` BIGINT NOT NULL,
    `reason` VARCHAR(255) NOT NULL,
    `user_id` BIGINT UNSIGNED NOT NULL,
    `created_at` BIGINT NOT NULL,
    `updated_at` BIGINT NOT NULL
);

CREATE TABLE `Transactions` (
    `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
    `type` VARCHAR(255) NOT NULL,
    `amount` DECIMAL(8, 2) NOT NULL,
    `reference_id` BIGINT NOT NULL,
    `description` VARCHAR(255) NOT NULL,
    `user_id` BIGINT UNSIGNED NOT NULL,
    `created_at` BIGINT NOT NULL,
    `update_at` BIGINT NOT NULL
);

CREATE TABLE `product_image` (
    `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
    `product_id` BIGINT UNSIGNED NOT NULL,
    `image_path` VARCHAR(255) NOT NULL,
    `created_at` BIGINT NOT NULL,
    `update_at` BIGINT NOT NULL
);

CREATE TABLE `tipodocumento` (
    `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
    `name` BIGINT NOT NULL,
    `description` VARCHAR(255) NOT NULL,
    `type` VARCHAR(255) NOT NULL,
    `created_at` BIGINT NOT NULL,
    `update_at` BIGINT NOT NULL
);

ALTER TABLE `Compras` ADD CONSTRAINT `compras_user_id_foreign` FOREIGN KEY(`user_id`) REFERENCES `Users`(`id`);
ALTER TABLE `Compras` ADD CONSTRAINT `compras_supplier_id_foreign` FOREIGN KEY(`supplier_id`) REFERENCES `Suppliers`(`id`);
ALTER TABLE `detalle_compras` ADD CONSTRAINT `detalle_compras_product_id_foreign` FOREIGN KEY(`product_id`) REFERENCES `Products`(`id`);
ALTER TABLE `Ventas` ADD CONSTRAINT `ventas_user_id_foreign` FOREIGN KEY(`user_id`) REFERENCES `Users`(`id`);
ALTER TABLE `Products` ADD CONSTRAINT `products_category_id_foreign` FOREIGN KEY(`category_id`) REFERENCES `Categories`(`id`);
ALTER TABLE `Ventas` ADD CONSTRAINT `ventas_tipodocumento_id_foreign` FOREIGN KEY(`tipodocumento_id`) REFERENCES `tipodocumento`(`id`);
ALTER TABLE `Inventories` ADD CONSTRAINT `inventories_product_id_foreign` FOREIGN KEY(`product_id`) REFERENCES `Products`(`id`);
ALTER TABLE `detalle_compras` ADD CONSTRAINT `detalle_compras_purchase_id_foreign` FOREIGN KEY(`purchase_id`) REFERENCES `Compras`(`id`);
ALTER TABLE `product_image` ADD CONSTRAINT `product_image_product_id_foreign` FOREIGN KEY(`product_id`) REFERENCES `Products`(`id`);
ALTER TABLE `Ventas` ADD CONSTRAINT `ventas_customer_id_foreign` FOREIGN KEY(`customer_id`) REFERENCES `Customers`(`id`);
ALTER TABLE `Users` ADD CONSTRAINT `users_role_id_foreign` FOREIGN KEY(`role_id`) REFERENCES `Roles`(`id`);
ALTER TABLE `Transactions` ADD CONSTRAINT `transactions_user_id_foreign` FOREIGN KEY(`user_id`) REFERENCES `Users`(`id`);
ALTER TABLE `Inventories` ADD CONSTRAINT `inventories_user_id_foreign` FOREIGN KEY(`user_id`) REFERENCES `Users`(`id`);
ALTER TABLE `detalle_ventas` ADD CONSTRAINT `detalle_ventas_product_id_foreign` FOREIGN KEY(`product_id`) REFERENCES `Products`(`id`);
ALTER TABLE `Compras` ADD CONSTRAINT `compras_tipodocumento_id_foreign` FOREIGN KEY(`tipodocumento_id`) REFERENCES `tipodocumento`(`id`);
ALTER TABLE `detalle_ventas` ADD CONSTRAINT `detalle_ventas_sales_id_foreign` FOREIGN KEY(`sales_id`) REFERENCES `Ventas`(`id`);
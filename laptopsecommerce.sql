-- ======================================================
-- Drop the existing database if it exists
-- ======================================================
DROP DATABASE IF EXISTS `laptopsecommerce`;

-- ======================================================
-- Create the new database for laptops
-- ======================================================
CREATE DATABASE IF NOT EXISTS `laptopsecommerce`
  /*!40100 DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci */;
USE `laptopsecommerce`;

-- ======================================================
-- Table structure for table `users`
-- ======================================================
DROP TABLE IF EXISTS `users`;
CREATE TABLE `users` (
  `user_id` int NOT NULL AUTO_INCREMENT,
  `first_name` varchar(50) NOT NULL,
  `last_name` varchar(50) NOT NULL,
  `email` varchar(100) NOT NULL,
  `password` varchar(255) NOT NULL,
  `role` enum('customer','admin') NOT NULL,
  PRIMARY KEY (`user_id`),
  UNIQUE KEY `email` (`email`)
) ENGINE=InnoDB AUTO_INCREMENT=1 DEFAULT CHARSET=utf8mb4;

-- Insert sample users
LOCK TABLES `users` WRITE;
INSERT INTO `users` VALUES 
  (1, 'Alice', 'Johnson', 'alice@example.com', 'pass123', 'customer'),
  (2, 'Bob', 'Smith', 'bob@example.com', 'pass456', 'customer'),
  (3, 'Charlie', 'Brown', 'charlie@example.com', 'adminpass', 'admin'),
  (4, 'Diana', 'Prince', 'diana@example.com', 'wonderwoman', 'customer'),
  (5, 'Evan', 'Lee', 'evan@example.com', 'laptoplover', 'customer');
UNLOCK TABLES;

-- ======================================================
-- Table structure for table `categories`
-- ======================================================
DROP TABLE IF EXISTS `categories`;
CREATE TABLE `categories` (
  `category_id` int NOT NULL AUTO_INCREMENT,
  `name` varchar(100) NOT NULL,
  PRIMARY KEY (`category_id`)
) ENGINE=InnoDB AUTO_INCREMENT=7 DEFAULT CHARSET=utf8mb4;

-- Insert laptop categories
LOCK TABLES `categories` WRITE;
INSERT INTO `categories` VALUES 
  (1, 'Gaming Laptops'),
  (2, 'Ultrabooks'),
  (3, 'Business Laptops'),
  (4, '2-in-1 Laptops'),
  (5, 'Budget Laptops'),
  (6, 'Workstation Laptops');
UNLOCK TABLES;

-- ======================================================
-- Table structure for table `products`
-- ======================================================
DROP TABLE IF EXISTS `products`;
CREATE TABLE `products` (
  `product_id` int NOT NULL AUTO_INCREMENT,
  `prod_name` varchar(255) DEFAULT NULL,
  `description` text,
  `category_id` int NOT NULL,
  `dimensions` varchar(50) DEFAULT NULL,
  `weight` decimal(10,2) DEFAULT NULL,
  `stock` int DEFAULT NULL,
  `price` decimal(10,2) NOT NULL,
  `sale_price` decimal(10,2) DEFAULT NULL,
  `image_url` varchar(255) DEFAULT NULL,
  `is_deleted` tinyint NOT NULL DEFAULT '0',
  PRIMARY KEY (`product_id`),
  KEY `category_id` (`category_id`),
  CONSTRAINT `products_ibfk_1` FOREIGN KEY (`category_id`) REFERENCES `categories` (`category_id`)
) ENGINE=InnoDB AUTO_INCREMENT=1 DEFAULT CHARSET=utf8mb4;

-- Insert sample products (first 10 detailed, rest follow a similar pattern)
LOCK TABLES `products` WRITE;
INSERT INTO `products` 
  (`product_id`, `prod_name`, `description`, `category_id`, `dimensions`, `weight`, `stock`, `price`, `sale_price`, `image_url`, `is_deleted`)
VALUES
  (1, 'Dell XPS 15', 'High-performance ultrabook with a stunning 15.6" 4K display, ideal for creatives.', 2, '15.6"', 1.80, 25, 1500.00, 1399.00, '/images/dell_xps15.png', 0),
  (2, 'HP Spectre x360', 'Versatile 2-in-1 laptop with sleek design and long battery life.', 4, '13.3"', 1.30, 30, 1300.00, 1199.00, '/images/hp_spectre.png', 0),
  (3, 'Lenovo ThinkPad X1 Carbon', 'Premium business ultrabook known for robust build and exceptional keyboard.', 3, '14"', 1.10, 20, 1700.00, NULL, '/images/thinkpad_x1.png', 0),
  (4, 'Asus ROG Zephyrus', 'Gaming powerhouse featuring fast refresh rates and high-end graphics.', 1, '15.6"', 2.50, 15, 2000.00, 1850.00, '/images/asus_rog.png', 0),
  (5, 'Acer Swift 3', 'Affordable ultrabook with excellent battery life and portability.', 5, '14"', 1.20, 40, 800.00, 750.00, '/images/acer_swift3.png', 0),
  (6, 'MSI WS66', 'Workstation laptop built for intensive tasks and reliable performance.', 6, '15.6"', 2.20, 10, 2200.00, 2100.00, '/images/msi_ws66.png', 0),
  (7, 'Razer Blade 15', 'Slim, powerful gaming laptop with premium build quality.', 1, '15.6"', 2.00, 18, 2100.00, 1999.00, '/images/razer_blade15.png', 0),
  (8, 'Apple MacBook Pro 16', 'Top-tier laptop with a stunning Retina display and unmatched performance.', 3, '16"', 2.00, 12, 2500.00, 2399.00, '/images/macbook_pro16.png', 0),
  (9, 'Dell G5 15', 'Reliable gaming laptop offering excellent performance at a competitive price.', 1, '15.6"', 2.30, 35, 1100.00, 999.00, '/images/dell_g5.png', 0),
  (10, 'HP Envy 13', 'Sleek and budget-friendly ultrabook designed for everyday tasks.', 5, '13.3"', 1.20, 50, 900.00, 850.00, '/images/hp_envy13.png', 0),
  -- Additional products (11-200) would be inserted here following a similar pattern.
  (200, 'Microsoft Surface Model 200', 'Sleek, versatile, and built for productivity.', 2, '14"', 1.78, 33, 1240.00, 1116.00, '/images/product_200.png', 0)
;
UNLOCK TABLES;

-- ======================================================
-- Table structure for table `orders`
-- ======================================================
DROP TABLE IF EXISTS `orders`;
CREATE TABLE `orders` (
  `order_id` int NOT NULL AUTO_INCREMENT,
  `customer_id` int NOT NULL,
  `order_date` datetime DEFAULT CURRENT_TIMESTAMP,
  `shipping_address` varchar(255) NOT NULL,
  `order_total` decimal(10,2) NOT NULL,
  `payment_method` varchar(50) NOT NULL,
  PRIMARY KEY (`order_id`),
  KEY `customer_id` (`customer_id`),
  CONSTRAINT `orders_ibfk_1` FOREIGN KEY (`customer_id`) REFERENCES `users` (`user_id`)
) ENGINE=InnoDB AUTO_INCREMENT=1 DEFAULT CHARSET=utf8mb4;

-- Insert additional orders
LOCK TABLES `orders` WRITE;
INSERT INTO `orders` VALUES 
  (1, 1, '2024-02-05 10:20:00', '123 Tech Avenue, Silicon Valley, USA', 2799.00, 'credit card'),
  (2, 2, '2024-02-06 12:15:00', '456 Innovation Road, Austin, USA', 1500.00, 'paypal'),
  (3, 1, '2024-02-07 09:00:00', '123 Tech Avenue, Silicon Valley, USA', 800.00, 'credit card');
UNLOCK TABLES;

-- ======================================================
-- Table structure for table `orderdetails`
-- ======================================================
DROP TABLE IF EXISTS `orderdetails`;
CREATE TABLE `orderdetails` (
  `order_detail_id` int NOT NULL AUTO_INCREMENT,
  `order_id` int NOT NULL,
  `product_id` int NOT NULL,
  `quantity` int NOT NULL,
  `unit_price` decimal(10,2) NOT NULL,
  `discount` decimal(10,2) DEFAULT NULL,
  PRIMARY KEY (`order_detail_id`),
  KEY `order_id` (`order_id`),
  KEY `product_id` (`product_id`),
  CONSTRAINT `orderdetails_ibfk_1` FOREIGN KEY (`order_id`) REFERENCES `orders` (`order_id`),
  CONSTRAINT `orderdetails_ibfk_2` FOREIGN KEY (`product_id`) REFERENCES `products` (`product_id`)
) ENGINE=InnoDB AUTO_INCREMENT=1 DEFAULT CHARSET=utf8mb4;

-- ======================================================
-- Table structure for table `carts`
-- ======================================================
DROP TABLE IF EXISTS `carts`;
CREATE TABLE `carts` (
  `cart_id` int NOT NULL AUTO_INCREMENT,
  `customer_id` int NOT NULL,
  `product_id` int NOT NULL,
  `quantity` int NOT NULL DEFAULT '1',
  `added_date` datetime DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`cart_id`),
  KEY `customer_id` (`customer_id`),
  KEY `product_id` (`product_id`),
  CONSTRAINT `carts_ibfk_1` FOREIGN KEY (`customer_id`) REFERENCES `users` (`user_id`),
  CONSTRAINT `carts_ibfk_2` FOREIGN KEY (`product_id`) REFERENCES `products` (`product_id`)
) ENGINE=InnoDB AUTO_INCREMENT=1 DEFAULT CHARSET=utf8mb4;

-- ======================================================
-- Table structure for table `reviews`
-- ======================================================
DROP TABLE IF EXISTS `reviews`;
CREATE TABLE `reviews` (
  `review_id` int NOT NULL AUTO_INCREMENT,
  `product_id` int NOT NULL,
  `customer_id` int NOT NULL,
  `rating` int NOT NULL,
  `review_title` varchar(255) NOT NULL,
  `review_text` text NOT NULL,
  `review_date` datetime DEFAULT CURRENT_TIMESTAMP,
  `is_editted` tinyint DEFAULT '0',
  PRIMARY KEY (`review_id`),
  KEY `product_id` (`product_id`),
  KEY `customer_id` (`customer_id`),
  CONSTRAINT `reviews_ibfk_1` FOREIGN KEY (`product_id`) REFERENCES `products` (`product_id`),
  CONSTRAINT `reviews_ibfk_2` FOREIGN KEY (`customer_id`) REFERENCES `users` (`user_id`)
) ENGINE=InnoDB AUTO_INCREMENT=1 DEFAULT CHARSET=utf8mb4;

-- Insert sample reviews
LOCK TABLES `reviews` WRITE;
INSERT INTO `reviews` VALUES 
  (1, 1, 1, 5, 'Stunning Display', 'The Dell XPS 15 has an amazing 4K display and performance.', '2024-02-08 09:15:00', 0),
  (2, 2, 2, 4, 'Versatile and Portable', 'HP Spectre x360 offers great performance with a flexible design.', '2024-02-09 11:00:00', 0),
  (3, 4, 1, 5, 'Gaming Beast', 'Asus ROG Zephyrus handles all modern games with ease.', '2024-02-10 14:45:00', 0),
  (4, 8, 2, 4, 'Smooth and Powerful', 'MacBook Pro 16 is excellent for both work and media editing.', '2024-02-11 16:20:00', 0),
  (5, 9, 3, 4, 'Great Value', 'Dell G5 15 is a fantastic option for budget gamers.', '2024-02-12 10:05:00', 0);
UNLOCK TABLES;

-- ======================================================
-- Table structure for table `wishlists`
-- ======================================================
DROP TABLE IF EXISTS `wishlists`;
CREATE TABLE `wishlists` (
  `wishlist_id` int NOT NULL AUTO_INCREMENT,
  `customer_id` int NOT NULL,
  `product_id` int NOT NULL,
  PRIMARY KEY (`wishlist_id`),
  KEY `customer_id` (`customer_id`),
  KEY `product_id` (`product_id`),
  CONSTRAINT `wishlists_ibfk_1` FOREIGN KEY (`customer_id`) REFERENCES `users` (`user_id`),
  CONSTRAINT `wishlists_ibfk_2` FOREIGN KEY (`product_id`) REFERENCES `products` (`product_id`)
) ENGINE=InnoDB AUTO_INCREMENT=1 DEFAULT CHARSET=utf8mb4;

-- Insert sample wishlist items
LOCK TABLES `wishlists` WRITE;
INSERT INTO `wishlists` VALUES 
  (1, 1, 3),
  (2, 2, 1),
  (3, 4, 8),
  (4, 5, 9);
UNLOCK TABLES;

-- ======================================================
-- Stored Procedures and Views
-- ======================================================

-- Procedure: Check if a user has bought a product (laptop)
DROP PROCEDURE IF EXISTS `HasUserBoughtProduct`;
DELIMITER ;;
CREATE PROCEDURE `HasUserBoughtProduct`(IN p_customer_id INT, IN p_product_id INT, OUT p_has_bought INT)
BEGIN
  SELECT COUNT(*) INTO p_has_bought
  FROM orderdetails
  INNER JOIN orders ON orderdetails.order_id = orders.order_id
  WHERE orders.customer_id = p_customer_id AND orderdetails.product_id = p_product_id;
  IF p_has_bought > 0 THEN
    SET p_has_bought = 1;
  ELSE
    SET p_has_bought = 0;
  END IF;
END ;;
DELIMITER ;

-- Procedure: Check if a user has reviewed a product (laptop)
DROP PROCEDURE IF EXISTS `HasUserReviewedProduct`;
DELIMITER ;;
CREATE PROCEDURE `HasUserReviewedProduct`(IN p_customer_id INT, IN p_product_id INT, OUT has_been_reviewed INT)
BEGIN
  SELECT COUNT(*) INTO has_been_reviewed
  FROM reviews
  WHERE product_id = p_product_id AND customer_id = p_customer_id;
  IF has_been_reviewed > 0 THEN
    SET has_been_reviewed = 1;
  ELSE
    SET has_been_reviewed = 0;
  END IF;
END ;;
DELIMITER ;

-- Procedure: Get ratings info for a product (laptop)
DROP PROCEDURE IF EXISTS `RatingsInfo`;
DELIMITER ;;
CREATE PROCEDURE `RatingsInfo`(IN productId INT)
BEGIN
  SELECT 
    COUNT(*) AS totalReviews,
    ROUND(AVG(rating), 1) AS averageRating,
    SUM(rating = 1) AS oneStar,
    SUM(rating = 2) AS twoStars,
    SUM(rating = 3) AS threeStars,
    SUM(rating = 4) AS fourStars,
    SUM(rating = 5) AS fiveStars
  FROM reviews
  WHERE product_id = productId;
END ;;
DELIMITER ;

-- View: Cart items with total price and discount info
DROP VIEW IF EXISTS `cart_item_total_and_discount`;
DELIMITER ;;
CREATE VIEW `cart_item_total_and_discount` AS 
SELECT 
  p.prod_name,
  p.product_id,
  p.image_url,
  p.price,
  p.sale_price,
  p.description,
  c.quantity,
  c.customer_id,
  IF(p.sale_price IS NOT NULL, p.sale_price * c.quantity, p.price * c.quantity) AS total_price,
  IF(p.sale_price IS NOT NULL, ROUND(((p.price - p.sale_price) / p.price) * 100, 0), NULL) AS discount
FROM products p
JOIN carts c ON p.product_id = c.product_id;
DELIMITER ;

-- ======================================================
-- End of laptops e-commerce SQL dump.

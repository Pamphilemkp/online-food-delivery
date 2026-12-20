-- phpMyAdmin SQL Dump
-- version 5.2.0
-- https://www.phpmyadmin.net/
--
-- Host: 127.0.0.1
-- Generation Time: Dec 19, 2026 at 12:31 PM
-- Server version: 10.4.24-MariaDB
-- PHP Version: 7.4.29

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Database: `delivery`
--

-- --------------------------------------------------------

--
-- Table structure for table `couriers`
--

CREATE TABLE `couriers` (
  `courier_id` int(11) NOT NULL,
  `name` varchar(60) NOT NULL,
  `vehicle` varchar(20) DEFAULT NULL,
  `salary` decimal(10,2) DEFAULT 30000.00,
  `hire_date` date NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

--
-- Dumping data for table `couriers`
--

INSERT INTO `couriers` (`courier_id`, `name`, `vehicle`, `salary`, `hire_date`) VALUES
(1, 'Musa Cetin', 'motorcycle', '36000.00', '2022-04-01'),
(2, 'Lena Braun', 'bicycle', '28000.00', '2023-06-15'),
(3, 'Karl Rossi', 'car', '42000.00', '2021-01-10');

-- --------------------------------------------------------

--
-- Table structure for table `customers`
--

CREATE TABLE `customers` (
  `customer_id` int(11) NOT NULL,
  `name` varchar(60) NOT NULL,
  `birth_date` date NOT NULL,
  `phone` varchar(15) DEFAULT 'Unknown',
  `address` varchar(100) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

--
-- Dumping data for table `customers`
--

INSERT INTO `customers` (`customer_id`, `name`, `birth_date`, `phone`, `address`) VALUES
(1, 'John Smith', '1990-05-14', '05338521456', '12 Ledra Street'),
(2, 'Mary Jones', '1995-11-02', '05338521457', '5 Dereboyu Avenue'),
(3, 'Ahmet Yilmaz', '1988-02-20', '05338521458', '33 Ataturk Street'),
(4, 'Elif Demir', '2000-07-30', '05338521459', '7 Kyrenia Road');

-- --------------------------------------------------------

--
-- Table structure for table `menu_items`
--

CREATE TABLE `menu_items` (
  `item_id` int(11) NOT NULL,
  `restaurant_id` int(11) NOT NULL,
  `item_name` varchar(60) NOT NULL,
  `category` varchar(30) DEFAULT NULL,
  `price` decimal(8,2) NOT NULL,
  `is_available` tinyint(1) DEFAULT 1
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

--
-- Dumping data for table `menu_items`
--

INSERT INTO `menu_items` (`item_id`, `restaurant_id`, `item_name`, `category`, `price`, `is_available`) VALUES
(1, 1, 'Margherita Pizza', 'Main', '95.00', 1),
(2, 1, 'Pepperoni Pizza', 'Main', '120.00', 1),
(3, 1, 'Garlic Bread', 'Starter', '40.00', 1),
(4, 2, 'Chicken Kebab', 'Main', '110.00', 1),
(5, 2, 'Adana Kebab', 'Main', '135.00', 1),
(6, 2, 'Ayran', 'Drink', '20.00', 1),
(7, 3, 'Salmon Sushi Roll', 'Main', '180.00', 1),
(8, 3, 'Green Tea', 'Drink', '30.00', 1),
(9, 4, 'Chocolate Cake', 'Dessert', '75.00', 1),
(10, 4, 'Cheesecake', 'Dessert', '80.00', 1);

-- --------------------------------------------------------

--
-- Table structure for table `orders`
--

CREATE TABLE `orders` (
  `order_id` int(11) NOT NULL,
  `customer_id` int(11) NOT NULL,
  `restaurant_id` int(11) NOT NULL,
  `courier_id` int(11) DEFAULT NULL,
  `order_date` datetime NOT NULL DEFAULT current_timestamp(),
  `delivered_date` datetime DEFAULT NULL,
  `delivery_fee` decimal(6,2) NOT NULL DEFAULT 15.00,
  `status` varchar(15) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

--
-- Dumping data for table `orders`
--

INSERT INTO `orders` (`order_id`, `customer_id`, `restaurant_id`, `courier_id`, `order_date`, `delivered_date`, `delivery_fee`, `status`) VALUES
(1, 1, 1, 1, '2026-12-05 19:15:00', '2026-12-05 19:55:00', '15.00', 'delivered'),
(2, 2, 2, 2, '2026-12-10 12:30:00', '2026-12-10 13:10:00', '15.00', 'delivered'),
(3, 3, 3, 1, '2026-12-15 20:00:00', NULL, '20.00', 'on_the_way'),
(4, 1, 4, NULL, '2026-12-18 21:45:00', NULL, '15.00', 'pending');

-- --------------------------------------------------------

--
-- Table structure for table `order_details`
--

CREATE TABLE `order_details` (
  `detail_id` int(11) NOT NULL,
  `order_id` int(11) NOT NULL,
  `item_id` int(11) NOT NULL,
  `quantity` int(11) NOT NULL,
  `unit_price` decimal(8,2) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

--
-- Dumping data for table `order_details`
--

INSERT INTO `order_details` (`detail_id`, `order_id`, `item_id`, `quantity`, `unit_price`) VALUES
(1, 1, 1, 2, '95.00'),
(2, 1, 3, 1, '40.00'),
(3, 2, 5, 1, '135.00'),
(4, 2, 6, 2, '20.00'),
(5, 3, 7, 1, '180.00'),
(6, 3, 8, 1, '30.00'),
(7, 4, 9, 2, '75.00');

-- --------------------------------------------------------

--
-- Table structure for table `restaurants`
--

CREATE TABLE `restaurants` (
  `restaurant_id` int(11) NOT NULL,
  `name` varchar(60) NOT NULL,
  `cuisine_type` varchar(30) DEFAULT NULL,
  `rating` decimal(2,1) DEFAULT 3.5,
  `city` varchar(40) NOT NULL DEFAULT 'Nicosia'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

--
-- Dumping data for table `restaurants`
--

INSERT INTO `restaurants` (`restaurant_id`, `name`, `cuisine_type`, `rating`, `city`) VALUES
(1, 'Pizza Palace', 'Italian', '4.6', 'Nicosia'),
(2, 'Kebab House', 'Turkish', '4.8', 'Nicosia'),
(3, 'Sushi World', 'Asian', '4.2', 'Famagusta'),
(4, 'Sweet Tooth', 'Dessert', '4.0', 'Nicosia');

--
-- Indexes for dumped tables
--

--
-- Indexes for table `couriers`
--
ALTER TABLE `couriers`
  ADD PRIMARY KEY (`courier_id`);

--
-- Indexes for table `customers`
--
ALTER TABLE `customers`
  ADD PRIMARY KEY (`customer_id`);

--
-- Indexes for table `menu_items`
--
ALTER TABLE `menu_items`
  ADD PRIMARY KEY (`item_id`),
  ADD KEY `restaurant_id` (`restaurant_id`);

--
-- Indexes for table `orders`
--
ALTER TABLE `orders`
  ADD PRIMARY KEY (`order_id`),
  ADD KEY `customer_id` (`customer_id`),
  ADD KEY `restaurant_id` (`restaurant_id`),
  ADD KEY `courier_id` (`courier_id`);

--
-- Indexes for table `order_details`
--
ALTER TABLE `order_details`
  ADD PRIMARY KEY (`detail_id`),
  ADD KEY `order_id` (`order_id`),
  ADD KEY `item_id` (`item_id`);

--
-- Indexes for table `restaurants`
--
ALTER TABLE `restaurants`
  ADD PRIMARY KEY (`restaurant_id`);

--
-- AUTO_INCREMENT for dumped tables
--

--
-- AUTO_INCREMENT for table `couriers`
--
ALTER TABLE `couriers`
  MODIFY `courier_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=4;

--
-- AUTO_INCREMENT for table `customers`
--
ALTER TABLE `customers`
  MODIFY `customer_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=5;

--
-- AUTO_INCREMENT for table `menu_items`
--
ALTER TABLE `menu_items`
  MODIFY `item_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=11;

--
-- AUTO_INCREMENT for table `orders`
--
ALTER TABLE `orders`
  MODIFY `order_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=5;

--
-- AUTO_INCREMENT for table `order_details`
--
ALTER TABLE `order_details`
  MODIFY `detail_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=8;

--
-- AUTO_INCREMENT for table `restaurants`
--
ALTER TABLE `restaurants`
  MODIFY `restaurant_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=5;

--
-- Constraints for dumped tables
--

--
-- Constraints for table `menu_items`
--
ALTER TABLE `menu_items`
  ADD CONSTRAINT `menu_items_ibfk_1` FOREIGN KEY (`restaurant_id`) REFERENCES `restaurants` (`restaurant_id`) ON DELETE CASCADE;

--
-- Constraints for table `orders`
--
ALTER TABLE `orders`
  ADD CONSTRAINT `orders_ibfk_1` FOREIGN KEY (`customer_id`) REFERENCES `customers` (`customer_id`) ON DELETE CASCADE,
  ADD CONSTRAINT `orders_ibfk_2` FOREIGN KEY (`restaurant_id`) REFERENCES `restaurants` (`restaurant_id`) ON DELETE CASCADE,
  ADD CONSTRAINT `orders_ibfk_3` FOREIGN KEY (`courier_id`) REFERENCES `couriers` (`courier_id`) ON DELETE SET NULL;

--
-- Constraints for table `order_details`
--
ALTER TABLE `order_details`
  ADD CONSTRAINT `order_details_ibfk_1` FOREIGN KEY (`order_id`) REFERENCES `orders` (`order_id`) ON DELETE CASCADE,
  ADD CONSTRAINT `order_details_ibfk_2` FOREIGN KEY (`item_id`) REFERENCES `menu_items` (`item_id`) ON DELETE CASCADE;
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;

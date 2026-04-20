-- phpMyAdmin SQL Dump
-- version 5.2.1
-- https://www.phpmyadmin.net/
--
-- Gép: 127.0.0.1
-- Létrehozás ideje: 2026. Ápr 20. 14:25
-- Kiszolgáló verziója: 10.4.32-MariaDB
-- PHP verzió: 8.2.12

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Adatbázis: `v2shop`
--

-- --------------------------------------------------------

--
-- Tábla szerkezet ehhez a táblához `carts`
--

CREATE TABLE `carts` (
  `id` int(11) NOT NULL,
  `serial` text NOT NULL,
  `shop` int(11) NOT NULL,
  `status` tinyint(1) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- A tábla adatainak kiíratása `carts`
--

INSERT INTO `carts` (`id`, `serial`, `shop`, `status`) VALUES
(1, 'A0A9D08BC8D3F2CA2649E157B719D5F4', 2, 1),
(2, 'A0A9D08BC8D3F2CA2649E157B719D5F4', 2, 1),
(3, 'A0A9D08BC8D3F2CA2649E157B719D5F4', 2, 1),
(4, 'A0A9D08BC8D3F2CA2649E157B719D5F4', 2, 1),
(5, 'A0A9D08BC8D3F2CA2649E157B719D5F4', 2, 1),
(6, 'A0A9D08BC8D3F2CA2649E157B719D5F4', 2, 1),
(7, 'A0A9D08BC8D3F2CA2649E157B719D5F4', 2, 1),
(8, 'A0A9D08BC8D3F2CA2649E157B719D5F4', 2, 1),
(9, 'A0A9D08BC8D3F2CA2649E157B719D5F4', 2, 1),
(10, 'A0A9D08BC8D3F2CA2649E157B719D5F4', 8, 1);

-- --------------------------------------------------------

--
-- Tábla szerkezet ehhez a táblához `items`
--

CREATE TABLE `items` (
  `id` int(11) NOT NULL,
  `cartId` int(11) NOT NULL,
  `shopItemId` int(11) NOT NULL,
  `quantity` int(11) NOT NULL,
  `serial` text NOT NULL,
  `status` tinyint(1) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- A tábla adatainak kiíratása `items`
--

INSERT INTO `items` (`id`, `cartId`, `shopItemId`, `quantity`, `serial`, `status`) VALUES
(6, 1, 2, 2, 'A0A9D08BC8D3F2CA2649E157B719D5F4', 1),
(7, 2, 2, 1, 'A0A9D08BC8D3F2CA2649E157B719D5F4', 1),
(8, 3, 3, 2, 'A0A9D08BC8D3F2CA2649E157B719D5F4', 1),
(9, 4, 3, 3, 'A0A9D08BC8D3F2CA2649E157B719D5F4', 1),
(10, 5, 3, 2, 'A0A9D08BC8D3F2CA2649E157B719D5F4', 1),
(11, 6, 3, 1, 'A0A9D08BC8D3F2CA2649E157B719D5F4', 1),
(12, 6, 10, 1, 'A0A9D08BC8D3F2CA2649E157B719D5F4', 1),
(13, 6, 7, 1, 'A0A9D08BC8D3F2CA2649E157B719D5F4', 1),
(14, 6, 15, 2, 'A0A9D08BC8D3F2CA2649E157B719D5F4', 1),
(15, 6, 8, 1, 'A0A9D08BC8D3F2CA2649E157B719D5F4', 1),
(16, 6, 5, 1, 'A0A9D08BC8D3F2CA2649E157B719D5F4', 1),
(17, 6, 9, 2, 'A0A9D08BC8D3F2CA2649E157B719D5F4', 1),
(18, 7, 5, 1, 'A0A9D08BC8D3F2CA2649E157B719D5F4', 1),
(19, 7, 4, 2, 'A0A9D08BC8D3F2CA2649E157B719D5F4', 1),
(20, 8, 23, 2, 'A0A9D08BC8D3F2CA2649E157B719D5F4', 1),
(21, 9, 24, 2, 'A0A9D08BC8D3F2CA2649E157B719D5F4', 1),
(22, 9, 14, 1, 'A0A9D08BC8D3F2CA2649E157B719D5F4', 1),
(23, 10, 30, 2, 'A0A9D08BC8D3F2CA2649E157B719D5F4', 1);

-- --------------------------------------------------------

--
-- Tábla szerkezet ehhez a táblához `shopitems`
--

CREATE TABLE `shopitems` (
  `id` int(11) NOT NULL,
  `shopId` int(11) NOT NULL,
  `itemIndex` text NOT NULL,
  `count` int(11) NOT NULL,
  `price` int(11) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- A tábla adatainak kiíratása `shopitems`
--

INSERT INTO `shopitems` (`id`, `shopId`, `itemIndex`, `count`, `price`) VALUES
(2, 2, 'cola', 0, 3),
(3, 2, 'pepsi', 0, 2),
(4, 2, 'fanta', 8, 2),
(5, 2, 'hell', 8, 2),
(6, 2, 'monster', 10, 2),
(7, 2, 'burns', 10, 2),
(8, 2, 'sprite', 9, 2),
(9, 2, 'sparklingwater', 8, 2),
(10, 2, 'stillwater', 10, 2),
(11, 2, 'coffee', 10, 2),
(12, 2, 'milk', 10, 2),
(13, 2, 'orangejuice', 10, 2),
(14, 2, 'sandwich', 9, 2),
(15, 2, 'hamburger', 10, 2),
(16, 2, 'hotdog', 10, 2),
(17, 2, 'pizza', 10, 2),
(18, 2, 'donut', 10, 2),
(19, 2, 'bread', 10, 2),
(20, 2, 'chips', 10, 2),
(21, 2, 'chocolate', 10, 2),
(22, 2, 'gum', 10, 2),
(23, 2, 'chocolate', 8, 2),
(24, 2, 'peanuts', 8, 2),
(25, 2, 'biscuit', 10, 2),
(26, 2, 'monster', 10, 2),
(27, 6, 'monster', 10, 2),
(28, 6, 'monster', 10, 2),
(29, 7, 'monster', 10, 2),
(30, 8, 'monster', 8, 2);

-- --------------------------------------------------------

--
-- Tábla szerkezet ehhez a táblához `shops`
--

CREATE TABLE `shops` (
  `id` int(11) NOT NULL,
  `posX` double NOT NULL,
  `posY` double NOT NULL,
  `posZ` double NOT NULL,
  `rotX` double NOT NULL,
  `rotY` double NOT NULL,
  `rotZ` double NOT NULL,
  `interior` int(11) NOT NULL,
  `dimension` int(11) NOT NULL,
  `name` text NOT NULL,
  `skin` int(11) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- A tábla adatainak kiíratása `shops`
--

INSERT INTO `shops` (`id`, `posX`, `posY`, `posZ`, `rotX`, `rotY`, `rotZ`, `interior`, `dimension`, `name`, `skin`) VALUES
(2, 2028.758789, 1540.506836, 10.820312, 0, 0, 270.611115, 0, 0, 'asd', 1),
(8, 2032.911133, 1544.453125, 10.820312, 0, 0, 319.594421, 0, 0, 'Teszt Shop', 200);

--
-- Indexek a kiírt táblákhoz
--

--
-- A tábla indexei `carts`
--
ALTER TABLE `carts`
  ADD PRIMARY KEY (`id`);

--
-- A tábla indexei `items`
--
ALTER TABLE `items`
  ADD PRIMARY KEY (`id`);

--
-- A tábla indexei `shopitems`
--
ALTER TABLE `shopitems`
  ADD PRIMARY KEY (`id`);

--
-- A tábla indexei `shops`
--
ALTER TABLE `shops`
  ADD PRIMARY KEY (`id`);

--
-- A kiírt táblák AUTO_INCREMENT értéke
--

--
-- AUTO_INCREMENT a táblához `carts`
--
ALTER TABLE `carts`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=11;

--
-- AUTO_INCREMENT a táblához `items`
--
ALTER TABLE `items`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=24;

--
-- AUTO_INCREMENT a táblához `shopitems`
--
ALTER TABLE `shopitems`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=31;

--
-- AUTO_INCREMENT a táblához `shops`
--
ALTER TABLE `shops`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=9;
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;

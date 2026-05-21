part of '../app/earth_sweets_app.dart';

const categories = [
  CategoryItem('Jaggery & Gur', Assets.catJaggery),
  CategoryItem('Gur Powder', Assets.catPowder),
  CategoryItem('Gur Balls', Assets.catBalls),
  CategoryItem('Sugarcane', Assets.catCane),
  CategoryItem('Flours', Assets.catFlour),
  CategoryItem('Nuts & Seeds', Assets.catNuts),
  CategoryItem('Snacks', Assets.catSnacks),
];

const products = [
  Product(
    name: 'Gur Cube (Jaggery Cube)',
    price: 180,
    rating: 4.5,
    reviews: 25,
    image: Assets.pCube,
    badge: 'Best Seller',
  ),
  Product(
    name: 'Gur Powder',
    price: 140,
    rating: 4.6,
    reviews: 22,
    image: Assets.pPowder,
  ),
  Product(
    name: 'Gur Balls (Jaggery Balls)',
    price: 150,
    rating: 4.4,
    reviews: 18,
    image: Assets.pBalls,
  ),
  Product(
    name: 'Gur Pack (Jaggery Chunks)',
    price: 160,
    rating: 4.5,
    reviews: 10,
    image: Assets.pPack,
  ),
  Product(
    name: 'Sugarcane Sticks',
    price: 60,
    rating: 4.7,
    reviews: 12,
    image: Assets.pCane,
  ),
];

const storeFeatures = [
  Feature(
    Icons.local_shipping_outlined,
    'Free Shipping',
    'On orders over Rs. 2,000',
  ),
  Feature(
    Icons.account_balance_wallet_outlined,
    'Cash on Delivery',
    'Available',
  ),
  Feature(Icons.restart_alt_outlined, '7 Days Returns', 'Easy Returns'),
  Feature(Icons.verified_user_outlined, 'Secure Payment', '100% Secure'),
];

const promiseFeatures = [
  Feature(Icons.grass_outlined, '100% Natural', 'No Chemicals'),
  Feature(Icons.eco_outlined, 'Traditional', 'Hygienically Made'),
  Feature(Icons.science_outlined, 'Rich in Nutrients', 'Boosts Energy'),
  Feature(Icons.favorite_border, 'Healthy Choice', 'For Your Family'),
];

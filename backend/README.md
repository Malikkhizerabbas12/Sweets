# 🌿 EarthSweet Backend — Setup Guide

## Step 1 — XAMPP chalao
- XAMPP Control Panel kholo
- Apache → Start
- MySQL → Start

## Step 2 — Database banao
Browser mein jao: http://localhost/phpmyadmin
- New → earthsweet_db → Create
- earthsweet_db click karo → Import tab
- database/schema.sql file choose karo → Go

## Step 3 — Dependencies install karo
```
npm install
```

## Step 4 — Server chalao
```
npm run dev
```

## Step 5 — Test karo
Browser mein: http://localhost:5000/api/health

## Admin Login
- URL: POST http://localhost:5000/api/admin/login
- Username: earthsweet_admin  
- Password: Admin@123

Agar password kaam na kare:
```
node fix-admin.js
```

## Flutter mein connect karo
api_service.dart mein:
```dart
static const String baseUrl = 'http://localhost:5000/api';
// Web browser ke liye
// Android emulator ke liye: http://10.0.2.2:5000/api
// Real phone ke liye: http://192.168.x.x:5000/api
```

# 🍰 Sweet Bliss Café – Restaurant Waiter Order System

**Name:** Gui Kah Sin

**Matric No:** A23CS0080

## 📌 Course Information

**Course:** Application Development

**Assignment:** Individual Test – Restaurant Waiter Order System

**Backend:** Firebase Cloud Firestore

---

## 📖 Project Overview

A Flutter-based Restaurant Waiter Order System developed as an individual assignment for the **Application Development** course. The application allows restaurant waiters to manage dessert menu items, create customer orders, and track the order lifecycle using **Firebase Cloud Firestore**.

This application simulates a restaurant waiter ordering system for **Sweet Bliss Café**. It enables waiters to maintain the restaurant menu, create customer orders for different tables, and update each order until payment is completed.

The project demonstrates Flutter CRUD operations, Firebase integration, and real-time database synchronization.

---

## ✨ Features

### 🍰 Menu Management
- View dessert menu items
- Add new menu items
- Edit existing menu items
- Delete menu items
- Toggle menu availability
- Real-time updates using Firestore

### 🧾 Order Management
- Create new customer orders
- Select table number
- Add multiple menu items with quantities
- Automatic total price calculation
- View all orders
- Filter orders by status
- View complete order details

### 🔄 Order Lifecycle

Orders progress through four statuses:

```
Pending
   ↓
Preparing
   ↓
Served
   ↓
Paid
```

- Confirmation dialog before changing status
- Pending orders can be cancelled
- Item quantities can be adjusted while the order is still Pending

---

## 🗄️ Database Design

The project uses **Firebase Cloud Firestore** with three collections:

### menu_items
Stores dessert menu information.

Fields:
- name
- price
- category
- available

---

### orders

Stores customer order information.

Fields:
- table_no
- status
- total
- created_at

---

### order_items

Stores every ordered menu item.

Fields:
- order_id
- menu_item_id
- name_snapshot
- price_snapshot
- quantity

Snapshots are stored to preserve historical order information even if menu prices change later.

---

## 🛠️ Technologies Used

- Flutter
- Dart
- Firebase
- Cloud Firestore
- Material 3
- Visual Studio Code
- Git
- GitHub

---

## 📂 Project Structure

```
lib/
│
├── firebase_options.dart
│
├── screens/
│   ├── home_screen.dart
│   ├── menu_screen.dart
│   ├── menu_form_screen.dart
│   ├── orders_screen.dart
│   ├── new_order_screen.dart
│   └── order_detail_screen.dart
│
└── utils/
    └── icon_helper.dart
```

---

## 📱 System Screens

- 🍰 Dessert Menu
- ➕ Add / Edit Menu
- 🧾 Orders List
- 🛒 New Order
- 📄 Order Detail

---

## 🚀 Getting Started

1. Clone the repository

```bash
git clone https://github.com/GUIKAHSIN/resto_order.git
```

2. Install dependencies

```bash
flutter pub get
```

3. Run the application

```bash
flutter run
```

---

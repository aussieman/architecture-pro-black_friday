# ADR: Проектирование схем коллекций для шардирования данных в MongoDB

## Статус
Принято

## Контекст
Онлайн-магазин «Мобильный мир» вырос и теперь продаёт электронику, аксессуары, аудио- и бытовую технику. Бэкенд использует микросервисы с MongoDB для хранения заказов, товаров и корзин. С ростом данных необходимо шардирование для масштабируемости и производительности.

Коллекции:
- **products**: Товары с остатками по геозонам.
- **orders**: Заказы клиентов.
- **carts**: Корзины (пользовательские и гостевые).

Основные операции: создание заказов с обновлением остатков, поиск истории, управление корзинами.

## Решение

### 1. Анализ требований и выбор шард-ключей
Для каждой коллекции выбран шард-ключ на основе частых операций (чтение/запись) и равномерности распределения.

#### Коллекция Products
- **Атрибуты:** _id, name, category, price, stock (объект), attributes.
- **Операции:** Частые обновления остатков (writes), поиск по категориям/ценам (reads).
- **Шард-ключ:** product_id (hashed) — обеспечивает равномерность и локальность для updates.
- **Стратегия:** Хэшированное шардирование.

#### Коллекция Orders
- **Атрибуты:** _id, customer_id, order_datetime, items (массив), status, total_amount, geo_zone.
- **Операции:** Поиск истории пользователя, создание заказов.
- **Шард-ключ:** customer_id (hashed) — локальность данных пользователя.
- **Стратегия:** Хэшированное шардирование.

#### Коллекция Carts
- **Атрибуты:** _id, user_id, session_id, items (массив), status, created_at, updated_at, expires_at.
- **Операции:** CRUD по пользователю, слияние корзин.
- **Шард-ключ:** user_id (hashed) — локальность для пользователя.
- **Стратегия:** Хэшированное шардирование.

### 2. Схемы коллекций

#### Products
```javascript
{
  _id: ObjectId,
  name: String,
  category: String,
  price: Number,
  stock: {
    msk: Number,
    spb: Number,
    ekb: Number
  },
  attributes: {
    color: String,
    size: String
  }
}
```

#### Orders
```javascript
{
  _id: ObjectId,
  customer_id: String,
  order_datetime: Date,
  items: [
    {
      product_id: String,
      quantity: Number,
      price: Number
    }
  ],
  status: String, // "pending", "completed", etc.
  total_amount: Number,
  geo_zone: String
}
```

#### Carts
```javascript
{
  _id: ObjectId,
  user_id: String,
  session_id: String,
  items: [
    {
      product_id: String,
      quantity: Number
    }
  ],
  status: String, // "active", "ordered", "abandoned"
  created_at: Date,
  updated_at: Date,
  expires_at: Date
}
```

### 3. Примеры команд MongoDB

#### Настройка шардирования (выполнить на mongos)
```bash
# Включить шардирование для базы
sh.enableSharding("somedb")

# Products: шардирование по product_id
db.adminCommand({shardCollection: "somedb.products", key: {product_id: "hashed"}})

# Orders: шардирование по customer_id
db.adminCommand({shardCollection: "somedb.orders", key: {customer_id: "hashed"}})

# Carts: шардирование по user_id
db.adminCommand({shardCollection: "somedb.carts", key: {user_id: "hashed"}})
```

#### Создание индексов
```bash
# Products: индекс для поиска по category и price
db.products.createIndex({category: 1, price: 1})

# Orders: индекс для поиска по customer_id и geo_zone
db.orders.createIndex({customer_id: 1, geo_zone: 1})

# Carts: индекс для поиска по session_id (для гостей)
db.carts.createIndex({session_id: 1, status: 1})

# TTL-индекс для carts
db.carts.createIndex({expires_at: 1}, {expireAfterSeconds: 0})
```

#### Примеры операций
```bash
# Вставка товара
db.products.insertOne({
  name: "Смартфон X",
  category: "Электроника",
  price: 50000,
  stock: {msk: 50, spb: 30},
  attributes: {color: "Черный", size: "6.5"}
})

# Обновление остатка
db.products.updateOne(
  {_id: ObjectId("...")},
  {$inc: {"stock.msk": -1}}
)

# Поиск заказов пользователя
db.orders.find({customer_id: "user123"})

# Слияние корзин
db.carts.updateOne(
  {user_id: "user123", status: "active"},
  {$push: {items: {$each: guestItems}}}
)
```

## Обоснование
- **Шард-ключи:** Выбраны для баланса между локальностью (минимизация cross-shard) и равномерностью (hashed).
- **Преимущества:** Масштабируемость, высокая производительность для основных операций.
- **Риски:** Возможные "hot spots" при неравномерных данных; необходимость мониторинга баланса шардов.
- **Альтернативы:** Ranged шардирование (менее равномерное), но hashed лучше для динамичных данных.

## Последствия
- Реализовать в продакшене с тестированием нагрузки.
- Мониторить с помощью `sh.status()` и `db.stats()`.
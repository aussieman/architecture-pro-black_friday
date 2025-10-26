#!/bin/bash

set -e // Exit immediately if a command exits with a non-zero status

# Инициализируем config сервер
echo "Initializing config server..."
docker compose exec config_srv mongosh --port 27017 --eval 'rs.initiate({_id: "configReplSet", configsvr: true, members: [{ _id: 0, host: "config_srv:27017" }]})'
echo "Waiting for config server to be ready..."
sleep 5

# Инициализируем shard1 replSet
echo "Initializing shard1 replica set..."
docker compose exec mongodb_shard1 mongosh --port 27018 --eval 'rs.initiate({_id: "shard1ReplSet", members: [{ _id: 0, host: "mongodb_shard1:27018" }]})'
echo "Waiting for shard1 to be ready..."
sleep 5

# Инициализируем shard2 replSet
echo "Initializing shard2 replica set..."
docker compose exec mongodb_shard2 mongosh --port 27019 --eval 'rs.initiate({_id: "shard2ReplSet", members: [{ _id: 0, host: "mongodb_shard2:27019" }]})'
echo "Waiting for shard2 to be ready..."
sleep 5

# Инициализируем mongos роутер и добавляем шарды
echo "Initializing mongos router and adding shards..."
echo "Waiting for mongos to be ready..."
sleep 5
docker compose exec mongos_router mongosh --port 27020 --eval 'sh.addShard("shard1ReplSet/mongodb_shard1:27018"); sh.addShard("shard2ReplSet/mongodb_shard2:27019"); sh.enableSharding("somedb");'

# Инициализируем тестовые данные
echo "Initializing MongoDB test data..."

docker compose exec -T mongos_router mongosh --port 27020 <<EOF
use somedb
db.createCollection("helloDoc"); // Создаем коллекцию
sh.enableSharding("somedb"); // Включаем шардирование для базы данных
sh.shardCollection("somedb.helloDoc", { "name": "hashed" }); // Включаем шардирование для коллекции (по полю name) 
// Добавляем тестовые данные
for(var i = 0; i < 1000; i++) db.helloDoc.insertOne({age:i, name:"user"+i})

print("Документов: " + db.helloDoc.countDocuments());
db.helloDoc.getShardDistribution();

EOF

echo "MongoDB sharding initialized."

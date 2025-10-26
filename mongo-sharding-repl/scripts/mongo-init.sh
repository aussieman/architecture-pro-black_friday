#!/bin/bash

set -e // Exit immediately if a command exits with a non-zero status

# Инициализируем config сервер
echo "Initializing config server..."
docker compose exec config_srv mongosh --port 27017 --eval 'rs.initiate({_id: "configReplSet", configsvr: true, members: [{ _id: 0, host: "config_srv:27017" }]})'
echo "Waiting for config server to be ready..."
sleep 5

# Инициализируем masterA replSet
echo "Initializing masterA replica set..."
docker compose exec -T mongodb_masterA mongosh --port 27019 <<EOF 
rs.initiate(
  {_id: "masterAReplSet", 
    members: [
        { _id: 0, host: "mongodb_masterA:27019" },
        { _id: 1, host: "mongodb_slaveA1:27021" },
        { _id: 2, host: "mongodb_slaveA2:27022" }
    ]
  }
)
EOF

echo "Waiting for masterA to be ready..."
sleep 3

# Инициализируем masterB replSet
echo "Initializing masterB replica set..."
docker compose exec -T mongodb_masterB mongosh --port 27020 <<EOF
rs.initiate(
  {_id: "masterBReplSet", 
    members: [
        { _id: 0, host: "mongodb_masterB:27020" },
        { _id: 1, host: "mongodb_slaveB1:27023" },
        { _id: 2, host: "mongodb_slaveB2:27024" }
    ]
  }
)
EOF

echo "Waiting for masterB to be ready..."
sleep 3

# Инициализируем mongos роутер и добавляем шарды
echo "Initializing mongos router and adding shards..."
echo "Waiting for mongos to be ready..."
sleep 5
docker compose exec -T mongos_router mongosh --port 27018 <<EOF
  sh.addShard("masterAReplSet/mongodb_masterA:27019,mongodb_slaveA1:27021,mongodb_slaveA2:27022"); 
  sh.addShard("masterBReplSet/mongodb_masterB:27020,mongodb_slaveB1:27023,mongodb_slaveB2:27024"); 
EOF

# Инициализируем тестовые данные
echo "Initializing MongoDB test data..."

docker compose exec -T mongos_router mongosh --port 27018 <<EOF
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

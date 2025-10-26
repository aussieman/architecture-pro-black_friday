#!/bin/bash
set -e

REPLICAS=(mongodb_masterA mongodb_masterB mongodb_slaveA1 mongodb_slaveA2 mongodb_slaveB1 mongodb_slaveB2)
PORTS=(27019 27020 27021 27022 27023 27024)

echo "Checking document count in somedb.helloDoc for all shard replicas..."

for i in "${!REPLICAS[@]}"; do
  REPLICA=${REPLICAS[$i]}
  PORT=${PORTS[$i]}
  COUNT=$(docker compose exec -T $REPLICA mongosh --port $PORT --quiet --eval '
    db = db.getSiblingDB("somedb");
    print(db.helloDoc.countDocuments());
  ')
  echo "Replica: $REPLICA | somedb.helloDoc documents: $COUNT"
done
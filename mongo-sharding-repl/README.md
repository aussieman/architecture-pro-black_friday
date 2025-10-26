# pymongo-api

## Как запустить

Запускаем mongodb и приложение

```shell
docker compose up -d
```

Заполняем mongodb данными

```shell
./scripts/mongo-init.sh
```

Пример вывода
```bash
[direct: mongos] somedb> Документов: 1000

[direct: mongos] somedb> Shard masterAReplSet at masterAReplSet/mongodb_masterA:27019,mongodb_slaveA1:27021,mongodb_slaveA2:27022
{
  data: '23KiB',
  docs: 482,
  chunks: 1,
  'estimated data per chunk': '23KiB',
  'estimated docs per chunk': 482
}
---
Shard masterBReplSet at masterBReplSet/mongodb_masterB:27020,mongodb_slaveB1:27023,mongodb_slaveB2:27024
{
  data: '24KiB',
  docs: 518,
  chunks: 1,
  'estimated data per chunk': '24KiB',
  'estimated docs per chunk': 518
}
---
Totals
{
  data: '47KiB',
  docs: 1000,
  chunks: 2,
  'Shard masterAReplSet': [
    '48.2 % data',
    '48.2 % docs in cluster',
    '48B avg obj size on shard'
  ],
  'Shard masterBReplSet': [
    '51.79 % data',
    '51.8 % docs in cluster',
    '48B avg obj size on shard'
  ]
}
[direct: mongos] somedb> 
[direct: mongos] somedb> MongoDB sharding initialized.
```

## Как проверить

### Если вы запускаете проект на локальной машине

Откройте в браузере http://localhost:8080

### Если вы запускаете проект на предоставленной виртуальной машине

Узнать белый ip виртуальной машины

```shell
curl --silent http://ifconfig.me
```

Откройте в браузере http://<ip виртуальной машины>:8080

## Доступные эндпоинты

Список доступных эндпоинтов, swagger http://<ip виртуальной машины>:8080/docs

## Проверка распределения по шардам

```shell
./scripts/check_shards.sh
```

пример вывода

```bash
Checking document count in somedb.helloDoc for all shard replicas...
Replica: mongodb_masterA | somedb.helloDoc documents: 482
Replica: mongodb_masterB | somedb.helloDoc documents: 518
Replica: mongodb_slaveA1 | somedb.helloDoc documents: 482
Replica: mongodb_slaveA2 | somedb.helloDoc documents: 482
Replica: mongodb_slaveB1 | somedb.helloDoc documents: 518
Replica: mongodb_slaveB2 | somedb.helloDoc documents: 518
```

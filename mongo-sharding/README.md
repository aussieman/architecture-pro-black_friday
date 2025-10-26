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

[direct: mongos] somedb> Shard shard1ReplSet at shard1ReplSet/mongodb_shard1:27018
{
  data: '23KiB',
  docs: 482,
  chunks: 1,
  'estimated data per chunk': '23KiB',
  'estimated docs per chunk': 482
}
---
Shard shard2ReplSet at shard2ReplSet/mongodb_shard2:27019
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
  'Shard shard1ReplSet': [
    '48.2 % data',
    '48.2 % docs in cluster',
    '48B avg obj size on shard'
  ],
  'Shard shard2ReplSet': [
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
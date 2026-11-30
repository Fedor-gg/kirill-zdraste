# ПР19. Файл проекта базы данных

СУБД: SQLite (клиент sqlite3).

## Файлы
- pr19.sql — проект целиком (ЧИСТКА → СХЕМА → ДАННЫЕ → ПРОВЕРКИ)
- pr19_1_clean.sql, pr19_2_schema.sql, pr19_3_data.sql, pr19_4_checks.sql — секции для запуска по частям

## Запуск целиком (дважды подряд, счётчики совпадают)
```
sqlite3 pr19.db < pr19.sql
```

| Проверка | 1-й | 2-й |
|---|---|---|
| clients | 3 | 3 |
| tools | 5 | 5 |
| rentals | 6 | 6 |
| on_hands | 2 | 2 |
| foreign_key_check | пусто | пусто |

JOIN: Ковалёва Мария / Дрель ударная / 2026-11-03; Абрамов Пётр / Шуруповёрт / 2026-11-03.

## По частям (подряд, один сеанс)
```
sqlite3 pr19.db < pr19_1_clean.sql
sqlite3 pr19.db < pr19_2_schema.sql
sqlite3 pr19.db < pr19_3_data.sql
sqlite3 pr19.db < pr19_4_checks.sql
```
Числа те же: 3 / 5 / 6 / 2, foreign_key_check пусто.

## Эксперименты (части 2) — сообщения SQLite
1. СХЕМА без ЧИСТКИ, 2-й запуск: `Error: table clients already exists`
2. Чистка в прямом порядке (DROP clients при живых rentals, FK=ON): `Error: FOREIGN KEY constraint failed`, clients осталась
3. СХЕМА в обратном порядке: CREATE молча, первый INSERT: `Error: no such table: main.clients`

FK-контроль: `PRAGMA foreign_keys=ON` в начале файла; после запуска foreign_key_check пусто.
INSERT client_id=99 при отсутствии клиента: `FOREIGN KEY constraint failed`.

## Сбой в середине файла
Файл не в транзакции: применённое до сбоя остаётся. Дубль id (1,'Дубль'):
`Error: UNIQUE constraint failed: clients.id` — clients есть, 1 строка, дальше не выполнилось.
Лечение: перезапуск целиком.

## Вход (часть 3) — SQLite, режим только чтения
Пользователей/ролей нет; доступ — файловая система.
- `sqlite3 -readonly pr19.db` — SELECT читает, INSERT: `Error: attempt to write a readonly database`
- URI `file:pr19.db?mode=ro` — то же
- `PRAGMA query_only=ON` — блокирует CREATE и UPDATE тем же сообщением

Возврат в обычный режим — открыть без флага / без mode=ro.

## Типичные ошибки
- CREATE без чистки → table clients already exists
- Чистка в прямом порядке → FOREIGN KEY constraint failed, родитель на месте
- FK выключен (SQLite по умолчанию) → INSERT client_id=99 молча, разрыв находит foreign_key_check (rentals · 7 · clients · 1)
- Схема в обратном порядке → молчит при CREATE, падает на первом INSERT; серверные СУБД падают при CREATE
- Сбой не откатывает → применённое остаётся; перезапуск целиком
- SOURCE в SQLite → near "SOURCE": syntax error (команда клиента MySQL)
- Запуск поверх рабочей базы до заполнения ДАННЫХ → ЧИСТКА удалит таблицы, данные потеряются; работать на копии
- GRANT SELECT ON *.* (MySQL) → права на все базы; ограничивать одной базой

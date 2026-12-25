# AXO Sweep

Проверка диска и памяти Mac без удаления файлов. Нативное приложение на SwiftUI для macOS 13+. Интерфейс на русском и английском.

![AXO Sweep · синтетические данные / synthetic demo](Docs/demo.png)

## Запуск / Build

Нужны Swift 6 и инструменты разработчика Apple. Сторонних зависимостей нет.
Requires Swift 6 and Apple developer tools. No third-party dependencies.

```sh
swift test
./build_app.sh
open "AXO Sweep.app"
```

## Русский

Панель показывает доступное место на томе домашней папки, нагрузку на память по данным macOS, физическую память и время работы. Данные обновляются каждые пять секунд. Если показатель недоступен, приложение сообщает об этом.

Нажмите **Проверить кэши** или ⌘R. Повторное нажатие остановит проверку. Выберите категорию или найдите файл по имени. Нажмите строку, чтобы увидеть путь и точный размер. Сумма отражает логический размер файлов. Реально освободившееся место может отличаться. Режим **Демо** использует вымышленные данные.

Только чтение метаданных в трёх папках ниже. Приложение не удаляет файлы, не выгружает память, не отправляет данные и не устанавливает фоновую службу. Лимиты проверки составляют 12 000 записей, 1 000 результатов и 5 секунд. Время проверяется между файловыми операциями. Неполные результаты отмечены.

## English

See available space on your home volume, macOS memory pressure, physical RAM and uptime. Readings refresh every five seconds. Missing metrics are labeled unavailable.

Choose **Scan caches** or press ⌘R. Press again to stop. Filter by category, search by filename, then expand a row for its exact byte count and path. Totals represent logical sizes. Actual recoverable space can differ. **Demo** uses synthetic data. Run `swift run RenderDemo` to recreate the screenshot.

Only these locations and file patterns are considered.

| Path | Scope |
| --- | --- |
| `~/Library/Caches/Homebrew/downloads` | Hash-prefixed package archives |
| `~/Library/Caches/pip/wheels` | Wheel files in pip hash buckets |
| `~/Library/Caches/go-build` | Hashed build objects ending in `-d` |

Sweep reads metadata only. It skips symbolic links, multiply linked files and files owned by other users. Each scan stops at 12,000 entries, 1,000 matches or a five-second budget checked between filesystem calls. Inaccessible paths and partial scans are flagged. Missing directories count as empty.

No cleanup, RAM flushing, telemetry, privileged helper or background service. The build script signs locally with an ad-hoc signature. No notarized binary is distributed.

[MIT](LICENSE)

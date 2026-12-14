# MSI MAG401QR KVM

M1 на Bloody B338 переключает изображение и USB между ПК и Mac. В KeyDominator3 выберите профиль 1 Standard → M1 → Keyboard Emulation → Ctrl+Shift+F12 → Apply.

Подключите ПК через DP и USB-B Upstream, Mac через USB-C с видео и данными, клавиатуру через USB-A монитора. В меню монитора выберите KVM → Auto. Для ручного возврата используйте джойстик.

Для проверенного монитора VCP 0x60 принимает 15 (DP) и 19 (USB-C). Каждый компьютер обрабатывает M1, пока клавиатура подключена к нему.

## Windows

Нужен Python 3 с pythonw.exe в PATH. В PowerShell из корня репозитория выполните:

~~~powershell
python .\KVM\windows\kvm.py --test
.\KVM\windows\install.ps1
~~~

Первая команда читает вход без переключения. Вторая создаёт задачу MSI MAG401QR KVM для текущего пользователя и запускает её. При сбое предусмотрено пять повторных запусков с интервалом в минуту. Журнал находится в KVM/windows/kvm.log. Для отключения остановите и отключите задачу в Планировщике заданий.

## macOS

В [mac](mac/) хранится конфигурация конкретного Mac. [msi.m](mac/msi.m) обрабатывает сочетание, [start-msi](mac/start-msi) запускает BetterDisplay и обработчик. Для возврата на DP используется [MSI-Mac.command](mac/MSI-Mac.command).

На настроенном Mac прочитать вход можно командой `/bin/zsh ~/MSI-Mac.command check`. В рабочем режиме нужен файл live в ~/Library/Application Support/MacMiniSetup. Перед переносом на другой Mac проверьте пути пользователя, UID, tagID дисплея и существующий LaunchAgent. Скрипт build.zsh обновляет уже установленную службу.

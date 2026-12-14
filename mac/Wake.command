#!/bin/zsh
echo 'Отключить запрос пароля после сна. Введите пароль Mac в скрытом приглашении macOS.'
/usr/sbin/sysadminctl -screenLock off -password -
/usr/sbin/sysadminctl -screenLock status

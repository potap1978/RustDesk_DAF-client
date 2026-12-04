# RustDesk self-hosted server — General Trucks

Этот репозиторий содержит конфигурацию и клиентские установщики для локального RustDesk-сервера **192.168.10.2**.

## Состав

```
server/
  index.html                  # веб-страница раздачи клиентов
  UdalenkaGT.bat              # установщик 64-bit клиента
  UdalenkaGT32.bat            # установщик 32-bit клиента
  RustDesk2.toml              # конфиг клиента (сервер + ключ)
  cert.crt                    # самоподписанный сертификат для HTTPS
  web_ssl.py                  # HTTPS-сервер на Python (порт 443)
  rustdesksignal.service      # systemd: hbbs (21115-21116, 21118-21119)
  rustdeskrelay.service       # systemd: hbbr (21117, 21119)
  rustdeskweb.service         # systemd: HTTP-раздача (порт 80)
  rustdeskwebssl.service      # systemd: HTTPS-раздача (порт 443)
```

## Параметры сервера

- **Rendezvous / Relay:** `192.168.10.2`
- **Публичный ключ:** `gmkue8rIwyinZSt3tgkJP7bgastdoxhuIOtz0L7UiVU=`
- **Пароль полного доступа:** `1478963`

## Развёртывание на новом Ubuntu-сервере

1. Установите RustDesk Server (hbbs/hbbr) в `/opt/rustdesk/bin`.
2. Создайте `/opt/rustdesk/data` и сгенерируйте ключи (`id_ed25519`, `id_ed25519.pub`).
3. Скопируйте unit-файлы из `server/` в `/etc/systemd/system/`:
   ```
   sudo cp server/rustdesk*.service /etc/systemd/system/
   sudo systemctl daemon-reload
   sudo systemctl enable --now rustdesksignal rustdeskrelay rustdeskweb rustdeskwebssl
   ```
4. Откройте порты UFW:
   ```
   sudo ufw allow 22/tcp
   sudo ufw allow 80/tcp
   sudo ufw allow 443/tcp
   sudo ufw allow 21114:21119/tcp
   sudo ufw allow 21116/udp
   ```
5. Для HTTPS положите `cert.pem` и `key.pem` в `/opt/rustdesk/ssl/` (не коммитьте приватный ключ в Git).
6. Скопируйте содержимое `server/` (index.html, bat, toml, cert.crt) в `/opt/rustdesk/www/`.
7. Проверьте:
   ```
   systemctl status rustdesksignal rustdeskrelay rustdeskweb rustdeskwebssl
   ss -tlnp | grep -E '2111|:80 |:443 '
   ```

## Клиенты

- 64-bit: `UdalenkaGT.bat` → скачивает `RustDeskClientInstaller.exe`.
- 32-bit: `UdalenkaGT32.bat` → скачивает `RustDeskClientInstaller32.exe`.

Оба скрипта:
- устанавливают клиент,
- прописывают сервер и ключ,
- задают пароль полного доступа `1478963`,
- создают `RustDesk2.toml`,
- ставят службу.

32-битная версия использует legacy Sciter-сборку RustDesk 1.5.0 и путь `C:\Program Files\RustDesk`.

## Важно

- Приватные ключи (`id_ed25519`, `key.pem`) и пароли не должны попадать в публичный Git.
- `cert.crt` — только публичная часть самоподписанного сертификата.

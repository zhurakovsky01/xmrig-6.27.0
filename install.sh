#!/bin/bash
# xmrig 6.27.0 (0% комиссии) вместо xmrig-new 6.26.0 в HiveOS. alex_kodiaq
# HiveOS не перезапишет файл при обновлении пакета (dpkg-divert).
URL=https://raw.githubusercontent.com/zhurakovsky01/xmrig-6.27.0/main/xmrig-6.27.0-0fee-linux-static-x64.tar.gz
SUM=60ef193a6ac4b3ade99b63fce01e287b7cc774ad0ce49167b25033e77316ea44
D=/hive/miners/xmrig-new/xmrig/6.26.0
PKG=hive-miners-xmrig-new-xmrig-6.26.0

if [ ! -d "$D" ]; then
    echo "Нет папки $D"
    echo "Сначала запусти xmrig-new версии 6.26.0 через полётник, потом повтори."
    exit 1
fi

T=$(mktemp -d)
trap 'rm -rf "$T"' EXIT

echo "Скачиваю xmrig 6.27.0 ..."
if ! wget -q -O "$T/x.tar.gz" "$URL"; then
    echo "Не удалось скачать архив"
    exit 1
fi

if ! echo "$SUM  $T/x.tar.gz" | sha256sum -c --quiet; then
    echo "Контрольная сумма не совпала, ничего не меняю"
    exit 1
fi

tar -xzf "$T/x.tar.gz" -C "$T" || exit 1

if ! dpkg-divert --list "$D/xmrig" | grep -q "xmrig.hive"; then
    dpkg-divert --local --rename --divert "$D/xmrig.hive" --add "$D/xmrig" || exit 1
fi

# через временный файл, чтобы не было "Text file busy", если xmrig запущен
cp "$T/xmrig-6.27.0/xmrig" "$D/xmrig.new" && chmod 755 "$D/xmrig.new" && mv -f "$D/xmrig.new" "$D/xmrig" || exit 1

apt-mark manual "$PKG" >/dev/null 2>&1

echo
"$D/xmrig" --version | head -1
echo "Готово. Новая версия запустится после перезапуска полётника."

# NixOS Configuration

Ожидаемое расположение репозитория: **`/home/litc/Nixos`** (используется в `flake.nix`, `nh`, `chezmoi` и конфигах Noctalia).

Доступные хосты: `litc-nixos-vm`, `litc-nixos-laptop`, `litc-nixos-desktop`.

## Установка с флешки (от `root` / `sudo -i`)

1. ОБЯЗАТЕЛЬНО проверить целевой диск (`lsblk`): в `system/disko-config.nix` указан `/dev/sda` (`vm`, `laptop`), в `hosts/litc-nixos-desktop/disko-config.nix` — `/dev/nvme0n1` (`desktop`).
2. Клонировать репо во временную папку и разметить/отформатировать/смонтировать диск в `/mnt` через `disko` (ВНИМАНИЕ: ЭТО УДАЛИТ ВСЕ ДАННЫЕ НА ДИСКЕ):

```bash
git clone <url> /tmp/Nixos
nix --experimental-features "nix-command flakes" run github:nix-community/disko -- \
  --mode destroy,format,mount --flake /tmp/Nixos#<host>
```

3. Скопировать конфиг в ожидаемое местоположение на целевом диске, привязать `ccache` к `/mnt` и установить систему:

```bash
mkdir -p /mnt/home/litc
cp -r /tmp/Nixos /mnt/home/litc/Nixos
chown -R 1000:100 /mnt/home/litc

mkdir -p -m0770 /mnt/var/cache/ccache /var/cache/ccache
chown root:nixbld /mnt/var/cache/ccache
mount --bind /mnt/var/cache/ccache /var/cache/ccache

nixos-install --flake /mnt/home/litc/Nixos#<host> --option extra-sandbox-paths /var/cache/ccache
```

## Первое применение ccache на уже установленной системе

Пока `/var/cache/ccache` не создан и `extra-sandbox-paths` не записан в `/etc/nix/nix.conf`:

```bash
sudo mkdir -m0770 /var/cache/ccache
sudo chown root:nixbld /var/cache/ccache
sudo nixos-rebuild switch --flake /home/litc/Nixos --option extra-sandbox-paths /var/cache/ccache
```

Дальнейшие обновления: `nh os switch` (статистика кэша: `nix-ccache --show-stats`).

## После входа в систему (chezmoi)

Для применения изменяемых конфигов из `home/chezmoi-source`:

```bash
chezmoi apply
```

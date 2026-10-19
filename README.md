# NixOS configuration

My NixOS configuration after following [this guide](https://gist.github.com/hadilq/a491ca53076f38201a8aa48a0c6afef5) to install it.

You need to adjust the `hardware-configuration.nix` file according to the generated one after running
```
nixos-generate-config --root /mnt
```
in the above guide.

The `users.nix` files are templates but its content is something like

Also the `network.nix` files are templates as well.

And finally, run
```
nixos-install --flake .#darter
reboot
```
to finish the installation.

# Remote
In case of remote configuration run something like this
```
$ nixos-rebuild switch --flake .#mini --target-host root@minipc
```

# Local configuration
I usually do
```
git update-index --assume-unchanged mini/users.nix
git update-index --assume-unchanged mini/network.nix
git update-index --skip-worktree mini/users.nix
git update-index --skip-worktree mini/network.nix
```
to avoid committing or resetting it!


# Emergency
If you followed the above [guide](https://gist.github.com/hadilq/a491ca53076f38201a8aa48a0c6afef5) to install,
you will find below script, which is a part of script in that guide, useful.

```bash
cat > nixos-switch.sh << EOF
#! /usr/bin/env bash
set -euxo pipefail

DISK=/dev/nvme0n1
cryptsetup open "$DISK"p2 enc

sleep 2

swapon /dev/lvm/swap

# Mount the directories

mount -o subvol=root,compress=zstd,noatime /dev/lvm/root /mnt

mount -o subvol=home,compress=zstd,noatime /dev/lvm/root /mnt/home

mount -o subvol=nix,compress=zstd,noatime /dev/lvm/root /mnt/nix

mount -o subvol=persist,compress=zstd,noatime /dev/lvm/root /mnt/persist

mount -o subvol=log,compress=zstd,noatime /dev/lvm/root /mnt/var/log

# don't forget this!
mount "$DISK"p1 /mnt/boot

rm /mnt/etc/NIXOS

cd /mnt/persist/etc/nixos
nixos-install --flake .#darter
reboot
EOF

chmod +x nixos-switch.sh
./nixos-switch.sh
```


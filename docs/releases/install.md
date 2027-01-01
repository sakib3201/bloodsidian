## Which file do I need?

| Your system | Take |
|---|---|
| Ubuntu 24.04, Debian 13, Fedora 39, Arch, or newer | the line below, in a terminal |
| Any Linux with Flatpak, also an older one | `bloodsidian-@VERSION@.flatpak` |
| Fedora 45, for every user of the computer | `@RPM@` |
| You want to unpack it yourself | `bloodsidian-@VERSION@-linux-x86_64.tar.gz`, then `./install.sh` |

```sh
curl -fsSL https://github.com/sakib3201/bloodsidian/releases/latest/download/get.sh | sh
```

It needs an Intel or AMD processor (x86-64) and a Vulkan driver. `SHA256SUMS` has the checksums; `sha256sum -c --ignore-missing SHA256SUMS`
beside your download compares them. The files are not signed.
How to update and remove it is in the [README](https://github.com/sakib3201/bloodsidian#install-on-linux).

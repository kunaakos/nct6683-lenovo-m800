# nct6683-lenovo-m800

Monkey-patched, **vibe-coded** `nct6683` hwmon driver that makes `pwm1`-`pwm3` writable on the Lenovo ThinkCentre M800, so fan control tools can set fan speeds. Built and installed through DKMS, a drop-in replacement for the "stock" `nct6683` module. **I have not spent time deeply understanding the workings of it**, because I'm using it on a machine used as a sandbox/staging environment that's only on while I'm physically next to it, and **I don't recommend it for anything else**. But I am not your mother.

The LLM copied [NCT6687D Kernel module](https://github.com/Fred78290/nct6687d/tree/main) that also supports some `nct6683` boards, so this patch is an echo of that logic, which is why I trust it enough to use it.

**NOTE** that NCT6687D *coincidentally* works with this M800, too, but it reports too many headers, labels are off and it falsely reports AUX_2 and phantom headers as controllable (only the first 3 headers support PWM on this board). No surprise since that module is for beefy and cool gaming motherboards, not this abomination of an OEM board.

I did put effort into cleaning the project itself up and making it easy to work with, but it targets a Debian 13 environment on a Lenovo M800 Tower with **ICE Performance Mode** in the BIOS set to "Full Speed", a.k.a. "my machine". *It works on my machine*, and I have made this project friendly for you to fix for *your machine*, if you need it.

Why I need it is because I chopped up my machine and repurposed the external thermal sensor this M800 config has to monitor the temperature of an HBA and control fans placed next to it.

## Prerequisites

- `build-essential`
- `dkms`
- `linux-headers-amd64`
- `curl`

## Notes

To be on the safe side, **make sure fan control software is disabled while loading/unloading modules**, this or the stock one.

If **secure boot** is enabled, make sure your DKMS key is enrolled.

## Installing

This is a DKMS install, so it should rebuild itself after kernel updates.

1. `make install`
2. `sudo modprobe -r nct6683 && sudo modprobe nct6683`

## Removing

1. `make uninstall`
2. `sudo modprobe -r nct6683 && sudo modprobe nct6683`

## Development Workflow

Fetching the current version of the upstream module source and applying/extracting the patch are scripted, so you only need to work on `patched/nct6683.c` - this gets installed through DKMS.

1. `make get-upstream`
2. `make apply-patch`
3. edit `patched/nct6683.c`
4. build, test, `make install` (use `tools/selftest.sh` for a quick test)
5. `modprobe -r nct6683 && sudo modprobe nct6683`
6. `make extract-patch`

If you want to skip DKMS and go your own way, `make build/nct6683.ko` also works as a plain build step, with output in `build`.

### Register dump

Two ways to do this, one without the module loaded (to monitor behavior of BIOS fan control), and one with (to see effects of your changes).

#### Without the module loaded

Run `tools/dump-registers.sh`, modify as needed.

#### With the module loaded

`DEBUGFS=1` builds the module with `/sys/kernel/debug/nct6683.*/ec_regs`, a read-only dump of the fan control registers that is safe to read while fan control software is running. The **DKMS install is always built without `DEBUGFS=1`**.

1. `make clean && make DEBUGFS=1` 
2. `modprobe -r nct6683` removes any currently loaded version
3. `insmod build/nct6683.ko` loads the fresh build

## Tools

These are found in `tools/` and have `install.sh` and `uninstall.sh` scripts.

### `reboot-on-panic`

This is just a `sysctl` setting that reboots 10 seconds after a kernel panic. You can check what this setting currently is by running `sudo sysctl kernel.panic`.

### `coolercontrold-failsafe`

The reusable bit of this is `tools/coolercontrold-failsafe/nct6683-pwm-full.sh` - a script that sets all fans to *full blast*, to be used when the software controlling them fails for some reason.

For `coolercontrold` specifically, the install script adds `/etc/systemd/system/coolercontrold.service.d/nct6683-failsafe.conf`, places this script in `/usr/local/sbin` and `ExecStopPost`s it after `coolercontrold`.

### `selftest.sh`

A quick selftest that loads the last build of the module and cycles through various fan speeds. To be run **without fan control software running**.

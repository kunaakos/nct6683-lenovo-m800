KDIR ?= /lib/modules/$(shell uname -r)/build
KVER := $(shell uname -r | sed -e 's/[-+].*//' -e 's/\.0$$//')
NAME := $(shell bash -c '. dkms/dkms.conf && echo $$PACKAGE_NAME')
VERSION := $(shell bash -c '. dkms/dkms.conf && echo $$PACKAGE_VERSION')

build/nct6683.ko: patched/nct6683.c
	mkdir -p build
	echo 'obj-m := nct6683.o' > build/Kbuild
	$(if $(DEBUGFS),echo 'ccflags-y += -DNCT6683_DEBUGFS' >> build/Kbuild)
	cp patched/nct6683.c build/
	$(MAKE) -C $(KDIR) M=$(CURDIR)/build modules

get-upstream:
	curl -fsSL -o upstream/nct6683.c \
		https://git.kernel.org/pub/scm/linux/kernel/git/stable/linux.git/plain/drivers/hwmon/nct6683.c?h=v$(KVER)

apply-patch:
	patch -o patched/nct6683.c upstream/nct6683.c patches/nct6683-allow-pwm-write.patch

extract-patch:
	diff -u --label upstream/nct6683.c --label patched/nct6683.c \
		upstream/nct6683.c patched/nct6683.c > patches/nct6683-allow-pwm-write.patch || test $$? -eq 1

install: uninstall build/nct6683.ko
	mkdir -p /usr/src/$(NAME)-$(VERSION)
	cp patched/nct6683.c dkms/Makefile dkms/dkms.conf /usr/src/$(NAME)-$(VERSION)/
	dkms add $(NAME)/$(VERSION)
	dkms install $(NAME)/$(VERSION)
	echo nct6683 > /etc/modules-load.d/nct6683.conf

uninstall:
	for m in $$(dkms status -m $(NAME) | sed 's/[,:].*//' | sort -u); do dkms remove $$m --all; done
	rm -rf /usr/src/$(NAME)-*
	rm -f /etc/modules-load.d/nct6683.conf

clean:
	rm -rf build

.PHONY: get-upstream apply-patch extract-patch install uninstall clean

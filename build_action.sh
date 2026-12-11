#!/usr/bin/env bash

# add deb-src to sources.list
sed -i 's/^Types: deb$/Types: deb deb-src/' /etc/apt/sources.list.d/debian.sources

# install dep
apt update -y
apt install -y apt-utils bc bison build-essential cpio debhelper dpkg-dev flex g++-multilib gcc gcc-multilib git gpg jq kmod libelf-dev libncurses-dev libssl-dev make python3 python3-pip python3-ply rsync wget xz-utils zstd
apt build-dep -y linux

# download kernel source
wget -q https://cdn.kernel.org/pub/linux/kernel/v6.x/linux-6.12.121.tar.xz
tar -xf linux-6.12.121.tar.xz
cd linux-6.12.121 || exit

# apply patches
cp ../convert_official_linux-6.12.x_src_to_bbrplus.patch ./
patch -p1 < convert_official_linux-6.12.x_src_to_bbrplus.patch

# x86-config
cp -f ../x86/6.12.x/.config ./
make oldconfig

# disable debug info & module signing
scripts/config --disable SECURITY_LOCKDOWN_LSM
scripts/config --disable DEBUG_INFO
scripts/config --disable MODULE_SIG
scripts/config --disable CONFIG_SLUB_DEBUG

# build deb packages
CPU_CORES=$(($(grep -c processor < /proc/cpuinfo)*2))
make bindeb-pkg -j"$CPU_CORES"

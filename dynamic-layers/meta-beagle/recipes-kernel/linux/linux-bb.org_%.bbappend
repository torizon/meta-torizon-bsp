require recipes-kernel/linux/linux-torizon.inc

FILESEXTRAPATHS:prepend := "${THISDIR}/files:"

SRC_URI += "\
    file://drm.cfg \
    file://CVE-2026-43284.patch \
"
KERNEL_CONFIG_FRAGMENTS += "${UNPACKDIR}/drm.cfg"

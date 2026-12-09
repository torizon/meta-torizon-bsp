# meta-toradex-security applies the same patches (u-boot-hab-status.inc)
# when HAB/AHAB is enabled: then use its copies and add none here, as
# applying a patch twice fails do_patch
TDX_UBOOT_FUSE_HAB_STATUS = "${@'1' if d.getVar('TDX_UBOOT_HAB_STATUS_PATCHES') is not None else '0'}"
TDX_UBOOT_FUSE_FILESDIR := "${THISDIR}/u-boot-fuse"
FILESEXTRAPATHS:prepend = "${@'' if d.getVar('TDX_UBOOT_FUSE_HAB_STATUS') == '1' else d.getVar('TDX_UBOOT_FUSE_FILESDIR') + ':'}"

TDX_UBOOT_FUSE_PATCHES_COMMON = " \
    file://0001-toradex-common-add-hab-utilities-module.patch \
"

TDX_UBOOT_FUSE_PATCHES_UPSTREAM = " \
    ${TDX_UBOOT_FUSE_PATCHES_COMMON} \
    file://0001-toradex-adjust-hab_status-exit-code-behavior.patch \
"

TDX_UBOOT_FUSE_PATCHES_DOWNSTREAM = " \
    ${TDX_UBOOT_FUSE_PATCHES_COMMON} \
    file://0001-toradex-adjust-ahab_status-exit-code-behavior.patch \
"

TDX_UBOOT_FUSE_PATCHES = "${TDX_UBOOT_FUSE_PATCHES_UPSTREAM}"
TDX_UBOOT_FUSE_PATCHES:apalis-imx8 = "${TDX_UBOOT_FUSE_PATCHES_DOWNSTREAM}"
TDX_UBOOT_FUSE_PATCHES:colibri-imx8x = "${TDX_UBOOT_FUSE_PATCHES_DOWNSTREAM}"
TDX_UBOOT_FUSE_PATCHES:verdin-am62 = ""
TDX_UBOOT_FUSE_PATCHES:verdin-am62-k3r5 = ""

SRC_URI:append = " \
    ${@'' if d.getVar('TDX_UBOOT_FUSE_HAB_STATUS') == '1' else d.getVar('TDX_UBOOT_FUSE_PATCHES')} \
"

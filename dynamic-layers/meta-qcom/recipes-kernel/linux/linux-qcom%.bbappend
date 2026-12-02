# Torizon required kernel settings. linux-qcom merges .cfg fragments, not the
# .scc files the include adds, so the raw fragments are added for the machines
# here: torizon.cfg always, the composefs ones when the distro enables them.
require recipes-kernel/linux/linux-torizon.inc
SRC_URI:append:qcom = " file://torizon.cfg"
SRC_URI:append:qcom:cfs-support = " file://composefs.cfg"
SRC_URI:append:qcom:cfs-signed = " file://composefs-fsverity.cfg"

# A process killed in the middle of a FastRPC invoke (a container removed with
# docker rm -f, or one hit by the OOM killer) leaks its fastrpc user and its
# NPU mappings until the DSP restarts: later clients fail to allocate buffers.
# linux-qcom 6.18 carries v1 of the upstream fix, which does not cover this
# case: replace it with v3 (submitted, not merged yet) and a fix for a deadlock
# that v3 adds (fl->lock taken from the hard IRQ rpmsg callback). The patches
# are for linux-qcom only, not for linux-qcom-next.
FILESEXTRAPATHS:prepend := "${THISDIR}/files:"
SRC_URI:append:qcom:pn-linux-qcom = " \
    file://0001-Revert-misc-fastrpc-fix-context-leak-and-hang-on-signal-interrupted-invoke-v1.patch \
    file://0002-misc-fastrpc-fix-context-leak-and-hang-on-signal-interrupted-invoke-v3.patch \
    file://0003-misc-fastrpc-do-not-take-fl-lock-in-the-rpmsg-callback.patch \
"

# linux-qcom checks the kernel out without a branch on purpose (meta-qcom
# ef0de951: the Qualcomm kernel branches are rewritten at every tag, so the
# recipes pin tagged commits with nobranch=1). The deploy step of
# linux-torizon.inc records the branch for the OSTree metadata and fails on a
# detached checkout: give it a local branch named after the upstream one the
# tag comes from (qcom-6.18.y for 6.18). Same commit, no file changes.
LINUX_QCOM_SCMBRANCH ?= "qcom-${@'.'.join(d.getVar('PV').split('.')[:2])}.y"
linux_qcom_scmbranch() {
	git --git-dir=${S}/.git symbolic-ref -q HEAD >/dev/null ||
		git --git-dir=${S}/.git --work-tree=${S} checkout -q -B ${LINUX_QCOM_SCMBRANCH}
}
do_deploy[prefuncs] += "linux_qcom_scmbranch"

# Qualcomm UEFI (BOOT.MXF.1.0.c1-00569) can fault in its device tree fixup when
# the DTB that systemd-stub installs from the UKI carries a /__symbols__ node:
# on the VENTUNO Q about 1 in 4 cold boots ended in a DXE data abort at an
# address made of label text, and none did once the node was removed. The
# kernel build adds the node to DTBs that serve as overlay bases (lemans-evk).
# Nothing applies overlays at run time on these machines, so drop it from the
# DTBs that go into the UKI.
DEPENDS:append:qcom = " dtc-native"
do_compile:append:qcom() {
	for dtb in ${UKI_DEVICETREE}; do
		f=${B}/arch/${ARCH}/boot/dts/$dtb
		if [ -f $f ] && fdtget -l $f / | grep -qx __symbols__; then
			fdtput -r $f /__symbols__
		fi
	done
}

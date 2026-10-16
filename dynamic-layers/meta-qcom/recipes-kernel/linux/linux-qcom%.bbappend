# Torizon required kernel settings. linux-qcom merges .cfg fragments, not the
# .scc files the include adds, so the raw fragments are added for the machines
# here: torizon.cfg always, the composefs ones when the distro enables them.
require recipes-kernel/linux/linux-torizon.inc
SRC_URI:append:qcom = " file://torizon.cfg"
SRC_URI:append:qcom:cfs-support = " file://composefs.cfg"
SRC_URI:append:qcom:cfs-signed = " file://composefs-fsverity.cfg"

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

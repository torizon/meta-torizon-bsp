SUMMARY = "Select the Adreno GPU driver (msm/Mesa or KGSL) on Qualcomm machines"
DESCRIPTION = "Ships the Qualcomm KGSL kernel module and a helper that switches the \
Adreno GPU between the upstream msm driver (default, Mesa) and KGSL, which the \
proprietary Adreno user space in containers requires. The switch is a modprobe \
install hook in /etc, as on Qualcomm Linux, so it survives OTA updates."
LICENSE = "MIT"
LIC_FILES_CHKSUM = "file://${COMMON_LICENSE_DIR}/MIT;md5=0835ade698e0bcf8506ecda2f7b4f302"

SRC_URI = "file://qcom-gpu-kgsl.conf file://qcom-gpu-select"
S = "${UNPACKDIR}"

do_install() {
	install -Dm 0644 ${S}/qcom-gpu-kgsl.conf ${D}${datadir}/qcom-gpu-select/qcom-gpu-kgsl.conf
	install -Dm 0755 ${S}/qcom-gpu-select ${D}${sbindir}/qcom-gpu-select
}

# kgsl-dlkm is a kernel module package: depend on it per machine
PACKAGE_ARCH = "${MACHINE_ARCH}"
RDEPENDS:${PN} = "kgsl-dlkm"

SUMMARY = "Recovery script files for Synaptics board"

LICENSE = "MIT"
LIC_FILES_CHKSUM = "file://${COMMON_LICENSE_DIR}/MIT;md5=0835ade698e0bcf8506ecda2f7b4f302"

SRC_URI = "file://flash-image.sh file://README"

S = "${UNPACKDIR}"

inherit deploy

do_configure[noexec] = True
do_compile[noexec] = True

SYNAIMG_DEPLOY = "${DEPLOYDIR}/${BPN}"

do_deploy() {
    install -d ${SYNAIMG_DEPLOY}
    install -m 755 ${UNPACKDIR}/flash-image.sh ${SYNAIMG_DEPLOY}
    install -m 644 ${UNPACKDIR}/README ${SYNAIMG_DEPLOY}
}

addtask deploy after do_install

COMPATIBLE_MACHINE = "(sl1680|sl2619|luna-sl1680)"

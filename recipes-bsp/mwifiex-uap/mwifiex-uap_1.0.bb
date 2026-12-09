SUMMARY = "Create the uap0 access point interface of mwifiex at boot"
DESCRIPTION = "Loads mwifiex with driver_mode=0x3, so the driver creates the \
uap0 access point interface next to the station interface at boot, as \
Torizon OS did with meta-toradex-bsp's mwifiexconf (mwifiexap)."

LICENSE = "MIT"
LIC_FILES_CHKSUM = "file://${COMMON_LICENSE_DIR}/MIT;md5=0835ade698e0bcf8506ecda2f7b4f302"

inherit allarch

SRC_URI = "file://mwifiex.conf"

S = "${UNPACKDIR}"

# Same path as mwifiexconf, so devices updated from a release with it
# keep their local changes to the file
do_install () {
    install -d ${D}${sysconfdir}/modprobe.d/
    install -m 0644 ${UNPACKDIR}/mwifiex.conf ${D}${sysconfdir}/modprobe.d/mwifiex.conf
}

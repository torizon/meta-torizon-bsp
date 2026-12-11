# Torizon integration overlay for the Qualcomm IQ-8275 EVK (QCS8275, "monaco").
# Auto-included for MACHINE=iq-8275-evk via the local.conf template, on top of
# the machine from meta-qcom.

require common-qcom.inc

# Run Linux at EL1 under the Qualcomm hypervisor (xbl_config.elf) instead of at
# EL2 with KVM, as on the IQ-9075 EVK: the EL2 setup disables the GPU zap
# shader and the Iris video codec, and UEFI variables fail with I/O errors
# under the KVM boot (meta-qcom #1674).
MACHINE_FEATURES:remove = "kvm"

# Carry the device tree in the UKI so that OTA updates deliver it together with
# the kernel. systemd-stub installs it in place of the one UEFI builds from the
# dtb_a partition (the base DTB plus overlays), which OSTree does not update.
# Use the kernel composite with the SD card overlay, which UEFI applies on
# every configuration of this board. The camera overlay is not included.
KERNEL_DEVICETREE:append = " qcom/monaco-evk-sd-card.dtb"
UKI_DEVICETREE = "qcom/monaco-evk-sd-card.dtb"

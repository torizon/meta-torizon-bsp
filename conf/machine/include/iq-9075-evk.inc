# Torizon integration overlay for the Qualcomm IQ-9075 EVK (QCS9075, "lemans").
# Auto-included for MACHINE=iq-9075-evk via the local.conf template, on top of
# the machine from meta-qcom.

require common-qcom.inc

# Run Linux at EL1 under the Qualcomm hypervisor (xbl_config.elf) instead of at
# EL2 with KVM: the EL2 device tree disables the GPU zap shader and the Iris
# video codec, and UEFI variables fail with I/O errors under the KVM boot
# (meta-qcom #1674).
MACHINE_FEATURES:remove = "kvm"

# Carry the device tree in the UKI so that OTA updates deliver it together with
# the kernel. systemd-stub installs it in place of the one UEFI builds from the
# dtb_a partition (the base DTB plus overlays), which OSTree does not update.
# Use the kernel composite with the SD card overlay, which UEFI applies on
# every configuration of this board. The camera overlay is not included.
KERNEL_DEVICETREE:append = " qcom/lemans-evk-sd-card.dtb"
UKI_DEVICETREE = "qcom/lemans-evk-sd-card.dtb"

# Offer the Qualcomm KGSL GPU driver for containers that use the proprietary
# Adreno user space (e.g. the Qualcomm IM SDK). msm/Mesa stays the default;
# "qcom-gpu-select kgsl" switches at the next boot.
MACHINE_EXTRA_RRECOMMENDS:append = " qcom-gpu-select"

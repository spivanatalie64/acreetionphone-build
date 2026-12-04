# AcreetionPhone GSI board config.
#
# The GSI product's PRODUCT_DEVICE is generic_arm64, whose stock
# board config is AOSP's build/target/board/generic_arm64 -- which
# never includes LineageOS's board configs. Without them, the
# kernel variables that vendor/lineage/config/BoardConfigSoong.mk
# exports to Soong (KERNEL_BUILD_OUT_PREFIX, PATH_OVERRIDE_SOONG,
# TARGET_KERNEL_SOURCE, ...) are undefined and Soong analysis of
# vendor/lineage/build/soong/Android.bp fails with
# "unknown variable" (build run 47333447099). Real Lineage devices
# get these via their device BoardConfig including
# BoardConfigLineage.mk; a GSI has no device tree, so this shadow
# board dir (device/acreetion/generic_arm64 is found before
# build/target/board in the board-config search) does it instead:
# AOSP's generic board first, then Lineage's board config chain
# (BoardConfigKernel.mk defaults + BoardConfigSoong.mk exports).
# The GSI product sets TARGET_NO_KERNEL_OVERRIDE := true; no kernel
# is built for a GSI.
include build/target/board/generic_arm64/BoardConfig.mk
include vendor/lineage/config/BoardConfigLineage.mk

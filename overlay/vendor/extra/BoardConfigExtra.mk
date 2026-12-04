# AcreetionPhone GSI: pull LineageOS's board config chain into the
# GSI build through the build system's sanctioned extra hook
# (build/make/core/board_config.mk includes
# vendor/extra/BoardConfigExtra.mk right after the board config).
#
# Why: the GSI product's board is AOSP's generic_arm64, which never
# includes Lineage's board configs, so the kernel variables that
# vendor/lineage/config/BoardConfigSoong.mk exports to Soong
# (KERNEL_BUILD_OUT_PREFIX, PATH_OVERRIDE_SOONG, ...) stay undefined
# and Soong analysis of vendor/lineage/build/soong/Android.bp fails
# with "unknown variable" (build run 47333447099). Real devices get
# the chain from their device BoardConfig; a GSI has none. (A shadow
# device BoardConfig does NOT work -- the board search errors on
# multiple matches, run 47336801064; TARGET_DEVICE_DIR may not be
# set manually either, board_config.mk:217-220.)
include vendor/lineage/config/BoardConfigLineage.mk

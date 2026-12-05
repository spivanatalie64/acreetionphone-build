# AcreetionPhone -- GSI source-build product additions.
# This is the ONLY Acreetion product file the source build inherits.
# It carries what a vanilla LineageOS tree can honestly build:
# identity, boot animation, version props, and removals of Lineage
# modules that exist in the tree. Everything that needs staged
# prebuilt APKs or component source (suite apps, Acreetion Store,
# Acreetion Updater, Acreetion Settings, launcher source build,
# Fossify Clock, RRO overlays) is NOT here -- those land in the
# assembly stage (acreetion-rom, scripts/assemble.sh) on top of the
# base image this build produces. See acreetion-rom PIPELINE.md.

ACREETION_VERSION := 1.0

# --- Identity: AcreetionPhone, not LineageOS, in the product props ---
PRODUCT_BRAND := AcreetionPhone
PRODUCT_MANUFACTURER := AcreetionPhone
# No PRODUCT_BUILD_PROP_OVERRIDES: run 36's ninja died at
# system-build.prop with 'Key "PRIVATE_BUILD_DESC" isn't a
# valid prop override' -- Android 15's gen_build_prop only
# accepts keys that exist in the Soong product config, and
# neither PRIVATE_BUILD_DESC nor BUILD_DISPLAY_ID is one
# (the build description is derived now). Identity rides on
# PRODUCT_BRAND/MANUFACTURER and the ro.acreetion.* /
# ro.modversion system properties below instead.
PRODUCT_SYSTEM_PROPERTIES += \
    ro.acreetion.version=$(ACREETION_VERSION) \
    ro.acreetion.maintainer=Natalie \
    ro.modversion=AcreetionPhone-$(ACREETION_VERSION) \
    ro.acreetion.accent=7C3AED

# --- Boot animation (generated from Natalie's logo) ---
TARGET_BOOT_ANIMATION_RES := 1080
PRODUCT_COPY_FILES += \
    vendor/acreetion/bootanimation/bootanimation.zip:$(TARGET_COPY_OUT_SYSTEM)/media/bootanimation.zip

# --- APN config: one definition, Lineage's ---
# Runs 28-33 died in ckati, verbatim:
#   build/make/core/Makefile:161: error: overriding commands for
#   target `out/target/product/generic_arm64/system/product/etc/
#   apns-conf.xml', previously defined at
#   out/soong/installs-acreetion_gsi_arm64.mk
# Root cause (found run 33 from the banked product config):
# device/generic/common/gsi_product.mk adds the AOSP sample
# APN file via PRODUCT_COPY_FILES only when $(LINEAGE_BUILD)
# is empty; Lineage builds set LINEAGE_BUILD (env, from their
# envsetup) and install the APN config from the vendor/apn
# Soong modules instead. Our acreetion_* lunch never set it,
# so both definitions landed. The fix is the env var, set in
# build-gsi.yml's compile step (LINEAGE_BUILD=gsi_arm64) --
# NOT a filter here: two filter attempts (runs 29-33) proved
# a := filter-out in a non-root product file does not survive
# mk2rbc product-config evaluation (the entry was still in
# soong.*.variables with this file's other additions present).

# --- Removals that exist as modules in the Lineage tree ---
# (PRODUCT_PACKAGES_REMOVE of a package the product never included
# is a no-op, so this list is safe on the GSI product; the fuller
# removal set is enforced again at assembly with fail-loud checks.)
PRODUCT_PACKAGES_REMOVE += \
    Seedvault \
    LineageParts \
    Updater

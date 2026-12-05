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
PRODUCT_BUILD_PROP_OVERRIDES += \
    PRIVATE_BUILD_DESC="AcreetionPhone $(ACREETION_VERSION) userdebug" \
    BUILD_DISPLAY_ID="AcreetionPhone $(ACREETION_VERSION)"
PRODUCT_SYSTEM_PROPERTIES += \
    ro.acreetion.version=$(ACREETION_VERSION) \
    ro.acreetion.maintainer=Natalie \
    ro.modversion=AcreetionPhone-$(ACREETION_VERSION) \
    ro.acreetion.accent=7C3AED

# --- Boot animation (generated from Natalie's logo) ---
TARGET_BOOT_ANIMATION_RES := 1080
PRODUCT_COPY_FILES += \
    vendor/acreetion/bootanimation/bootanimation.zip:$(TARGET_COPY_OUT_SYSTEM)/media/bootanimation.zip

# --- APN config: keep ONLY the Soong-installed copy ---
# Build run 28 (2026-12-04) died in ckati, verbatim:
#   build/make/core/Makefile:161: error: overriding commands for
#   target `out/target/product/generic_arm64/system/product/etc/
#   apns-conf.xml', previously defined at
#   out/soong/installs-acreetion_gsi_arm64.mk
# The inherited product chain installs the APN config TWICE at
# the same path: as the Soong module "apns-full-conf.xml"
# (device/sample; the GSI product's own android_gsi package
# depends on it) and as a PRODUCT_COPY_FILES entry from an
# inherited makefile. Kati treats the duplicate rule as a hard
# error. Drop the Make-side copy here -- this file is inherited
# last, so the filter sees the complete list -- and keep the
# Soong-installed AOSP full APN database. Same destination,
# one definition.
# (First attempt, run 29-32, used pattern %apns-conf.xml:% --
# which never matches: the source file is apns-FULL-conf.xml,
# so the literal "apns-conf.xml:" appears nowhere. The patterns
# below match the destination tail and the source name; both
# forms verified against a local make harness.)
PRODUCT_COPY_FILES := $(filter-out %apns-conf.xml %apns-full-conf.xml:%,$(PRODUCT_COPY_FILES))

# --- Removals that exist as modules in the Lineage tree ---
# (PRODUCT_PACKAGES_REMOVE of a package the product never included
# is a no-op, so this list is safe on the GSI product; the fuller
# removal set is enforced again at assembly with fail-loud checks.)
PRODUCT_PACKAGES_REMOVE += \
    Seedvault \
    LineageParts \
    Updater

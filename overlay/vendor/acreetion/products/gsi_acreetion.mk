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

# --- Removals that exist as modules in the Lineage tree ---
# (PRODUCT_PACKAGES_REMOVE of a package the product never included
# is a no-op, so this list is safe on the GSI product; the fuller
# removal set is enforced again at assembly with fail-loud checks.)
PRODUCT_PACKAGES_REMOVE += \
    Seedvault \
    LineageParts \
    Updater

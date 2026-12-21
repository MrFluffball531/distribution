# SPDX-License-Identifier: GPL-2.0
# Duo dual-screen theme for the Retroid Pocket Duo (ELIZA):
#   top screen    es-theme-duo  (EmulationStation: systems and tools)
#   bottom screen duo-shelf     (games of the highlighted system)
# duo-shelf needs SDL2_ttf (text) and SDL2_image (covers, screenshots,
# backdrops, and saving the top-screen collages as JPEG).
# The generated pictures live in art.tar.gz (made by tools/gen.py).

PKG_NAME="duo-theme"
PKG_VERSION="1.0"
PKG_LICENSE="GPL"
PKG_DEPENDS_TARGET="toolchain SDL2 SDL2_image SDL2_ttf Python3"
PKG_LONGDESC="Dual-screen theme and bottom-screen game shelf for the Pocket Duo"
PKG_TOOLCHAIN="manual"

makeinstall_target() {
  mkdir -p ${INSTALL}/usr/share/themes/es-theme-duo
    cp -rf ${PKG_DIR}/es-theme-duo/* ${INSTALL}/usr/share/themes/es-theme-duo/
    tar -xzf ${PKG_DIR}/art.tar.gz -C ${INSTALL}/usr/share/themes/es-theme-duo

  mkdir -p ${INSTALL}/usr/bin
    install -m 0755 ${PKG_DIR}/duo-shelf/duo-shelf.py ${INSTALL}/usr/bin/duo-shelf

  mkdir -p ${INSTALL}/usr/share/duo-shelf
    cp -f ${PKG_DIR}/duo-shelf/palette.json ${INSTALL}/usr/share/duo-shelf/

  mkdir -p ${INSTALL}/usr/lib/autostart/common
    install -m 0755 ${PKG_DIR}/sources/060-duo-ui ${INSTALL}/usr/lib/autostart/common/

  mkdir -p ${INSTALL}/usr/lib/systemd/system
    cp -f ${PKG_DIR}/system.d/duo-shelf.service ${INSTALL}/usr/lib/systemd/system/
}

post_install() {
  enable_service duo-shelf.service
}

# pdf.js is a prebuilt web asset — nothing to compile.
set(VCPKG_BUILD_TYPE release)

vcpkg_download_distfile(ARCHIVE
    URLS "https://github.com/mozilla/pdf.js/releases/download/v${VERSION}/pdfjs-${VERSION}-dist.zip"
    FILENAME "pdfjs-${VERSION}-dist.zip"
    SHA512 708da0d1e90058bfb974991c39fa46dbd81fa1882003d05964071be753866dc2502ff21c135170b42a915ad4704f9969863f2d0ce78f55658adc4a67b776779e
)

vcpkg_extract_source_archive_ex(
    OUT_SOURCE_PATH SOURCE_PATH
    ARCHIVE "${ARCHIVE}"
    NO_REMOVE_ONE_LEVEL
)

# Integrate the viewer with Ladybird's resource URLs and PDF transport.
z_vcpkg_apply_patches(
    SOURCE_PATH "${SOURCE_PATH}"
    PATCHES 0001-ladybird-embed.patch
)

# Restore the l10n resource link removed by the embed patch and set Japanese defaults so PDF.js loads ja/viewer.ftl.
file(READ "${SOURCE_PATH}/web/viewer.html" VIEWER_HTML)
string(REPLACE
    "<html dir=\"ltr\" mozdisallowselectionprint>"
    "<html lang=\"ja\" dir=\"ltr\" mozdisallowselectionprint>"
    VIEWER_HTML "${VIEWER_HTML}"
)
string(REPLACE
    "<title>PDF.js viewer</title>"
    "<title>PDF ビューアー</title>"
    VIEWER_HTML "${VIEWER_HTML}"
)
string(REPLACE
    "<script src=\"pdfjs-ladybird-storage.mjs\" type=\"module\"></script>"
    "<link rel=\"resource\" type=\"application/l10n\" href=\"locale/locale.json\" />\n<script src=\"pdfjs-ladybird-storage.mjs\" type=\"module\"></script>"
    VIEWER_HTML "${VIEWER_HTML}"
)
file(WRITE "${SOURCE_PATH}/web/viewer.html" "${VIEWER_HTML}")

# build/: pdf.mjs, pdf.worker.mjs, pdf.renderer.mjs, pdf.sandbox.mjs (no .map files)
file(GLOB BUILD_MJS "${SOURCE_PATH}/build/*.mjs")
file(INSTALL ${BUILD_MJS} DESTINATION "${CURRENT_PACKAGES_DIR}/share/pdfjs/build")

# web/: viewer HTML, scripts and CSS
file(INSTALL
    "${SOURCE_PATH}/web/viewer.html"
    "${SOURCE_PATH}/web/viewer.mjs"
    "${SOURCE_PATH}/web/viewer.css"
    DESTINATION "${CURRENT_PACKAGES_DIR}/share/pdfjs/web"
)

# web/images/: toolbar icons
file(INSTALL "${SOURCE_PATH}/web/images/"
     DESTINATION "${CURRENT_PACKAGES_DIR}/share/pdfjs/web/images")

# web/wasm/: decoders, JavaScript fallbacks and their licenses
file(INSTALL "${SOURCE_PATH}/web/wasm/"
     DESTINATION "${CURRENT_PACKAGES_DIR}/share/pdfjs/web/wasm")

# web/locale/: Japanese primary locale and en-US fallback
file(INSTALL "${SOURCE_PATH}/web/locale/en-US/"
     DESTINATION "${CURRENT_PACKAGES_DIR}/share/pdfjs/web/locale/en-US")
file(INSTALL "${SOURCE_PATH}/web/locale/ja/"
     DESTINATION "${CURRENT_PACKAGES_DIR}/share/pdfjs/web/locale/ja")
file(WRITE "${CURRENT_PACKAGES_DIR}/share/pdfjs/web/locale/locale.json"
    "{\"ja\":\"ja/viewer.ftl\",\"en-us\":\"ja/viewer.ftl\"}")

set(VCPKG_POLICY_EMPTY_PACKAGE enabled)

file(GLOB WASM_LICENSES "${SOURCE_PATH}/web/wasm/LICENSE_*")
vcpkg_install_copyright(FILE_LIST "${SOURCE_PATH}/LICENSE" ${WASM_LICENSES})


cmake_minimum_required(VERSION 3.21)

project(CanvasPDF VERSION 0.2.2 LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 20)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_CXX_EXTENSIONS OFF)

set(CMAKE_AUTOMOC ON)

find_package(Qt6 REQUIRED COMPONENTS Widgets)
find_package(PkgConfig REQUIRED)

pkg_check_modules(MUPDF REQUIRED IMPORTED_TARGET mupdf)

qt_add_executable(CanvasPDF WIN32
    src/main.cpp
)

target_link_libraries(CanvasPDF PRIVATE
    Qt6::Widgets
    PkgConfig::MUPDF
)

if(WIN32)
    set(CANVASPDF_VERSION "${PROJECT_VERSION}" CACHE STRING "Release version")
    target_compile_definitions(CanvasPDF PRIVATE CANVASPDF_VERSION="${CANVASPDF_VERSION}")
    configure_file(packaging/update.ps1 update.ps1 COPYONLY)
    install(FILES packaging/update.ps1 DESTINATION bin)
    pkg_check_modules(POPPLER REQUIRED IMPORTED_TARGET poppler-qt6)
    target_link_libraries(CanvasPDF PRIVATE PkgConfig::POPPLER)
endif()

if(MSVC)
    target_compile_options(CanvasPDF PRIVATE
        $<$<CONFIG:Release>:/O2>
    )
else()
    target_compile_options(CanvasPDF PRIVATE
        $<$<CONFIG:Release>:-O2>
    )
endif()

include(GNUInstallDirs)

install(TARGETS CanvasPDF
    RUNTIME DESTINATION ${CMAKE_INSTALL_BINDIR}
)

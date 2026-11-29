cmake_minimum_required(VERSION 3.21)
project(QmlTuiTVision VERSION 0.6.0 LANGUAGES CXX)

if(NOT CMAKE_CXX_STANDARD)
    set(CMAKE_CXX_STANDARD 17)
endif()
set(CMAKE_CXX_STANDARD_REQUIRED ON)

if(CMAKE_SOURCE_DIR STREQUAL CMAKE_CURRENT_SOURCE_DIR)
    set(_tvision_is_top_level ON)
else()
    set(_tvision_is_top_level OFF)
endif()

set(_tvision_default_tests ${_tvision_is_top_level})
if(EMSCRIPTEN)
    set(_tvision_default_tests OFF)
endif()

option(QMLTUI_TVISION_BUILD_TESTS "Build QmlTui.TVision unit and scenario tests" ${_tvision_default_tests})
option(QMLTUI_TVISION_BUILD_EXAMPLES "Build QmlTui.TVision example apps" ${_tvision_is_top_level})
option(QMLTUI_TVISION_INSTALL "Generate install rules for QmlTui.TVision" ${_tvision_is_top_level})
option(QMLTUI_USE_INSTALLED "Consume an installed QmlTui 0.6 package instead of FetchContent" OFF)

include(GNUInstallDirs)
include(CMakePackageConfigHelpers)

set(QMLTUI_INSTALL_QMLDIR "${CMAKE_INSTALL_LIBDIR}/qml" CACHE STRING
    "Install location for QmlTui QML modules")
set(QMLTUI_TVISION_INSTALL_DOCDIR "${CMAKE_INSTALL_DATADIR}/doc/QmlTuiTVision" CACHE STRING
    "Install location for QmlTui.TVision documentation and license notices")

if(_tvision_is_top_level)
    if(QMLTUI_TVISION_BUILD_TESTS)
        include(CTest)
    endif()
    if(NOT TARGET QmlTui::Core)
        if(QMLTUI_USE_INSTALLED)
            find_package(Qt6 6.8 REQUIRED COMPONENTS Core Qml)
            qt_standard_project_setup(REQUIRES 6.8)
            find_package(QmlTui 0.6 REQUIRED COMPONENTS Core Controls OPTIONAL_COMPONENTS Runner)
        else()
            include(FetchContent)
            set(QMLTUI_BUILD_EXAMPLES OFF CACHE BOOL "" FORCE)
            set(QMLTUI_BUILD_TESTS OFF CACHE BOOL "" FORCE)
            set(QMLTUI_BUILD_BENCHMARKS OFF CACHE BOOL "" FORCE)
            FetchContent_Declare(
                qmltui
                GIT_REPOSITORY https://github.com/qmltui/qmltui.git
                GIT_TAG main
                GIT_SHALLOW TRUE
            )
            FetchContent_MakeAvailable(qmltui)
            find_package(Qt6 6.8 REQUIRED COMPONENTS Core Qml)
            qt_standard_project_setup(REQUIRES 6.8)
        endif()
    endif()
    if(QMLTUI_TVISION_BUILD_TESTS)
        find_package(Qt6 6.8 REQUIRED COMPONENTS Test)
    endif()
    set(QMLTUI_RECORD_DIR "${PROJECT_SOURCE_DIR}/docs/assets/casts")
    file(MAKE_DIRECTORY "${QMLTUI_RECORD_DIR}")
    find_program(QMLTUI_AGG_EXECUTABLE NAMES agg HINTS "$ENV{HOME}/.cargo/bin")
    if(QMLTUI_AGG_EXECUTABLE)
        set(QMLTUI_RECORD_POST_COMMAND
            "${QMLTUI_AGG_EXECUTABLE}"
            --theme asciinema
            --text-font-family "JetBrains Mono,Fira Code,SF Mono,Menlo,Consolas,Adwaita Mono,JetBrainsMono Nerd Font,Noto Sans Symbols 2,DejaVu Sans Mono,Liberation Mono"
            --quiet
            "<CAST>"
            "<CAST_STEM>.gif"
        )
    endif()
endif()

if(NOT QT_QML_OUTPUT_DIRECTORY)
    set(QT_QML_OUTPUT_DIRECTORY "${CMAKE_BINARY_DIR}/qml" CACHE PATH
        "Build-tree location for generated QML modules")
endif()

if(WIN32 OR NOT QT6_IS_SHARED_LIBS_BUILD OR (DEFINED BUILD_SHARED_LIBS AND NOT BUILD_SHARED_LIBS))
    set(_tvision_static_qml_module STATIC)
else()
    set(_tvision_static_qml_module)
endif()

set(_tvision_rpath_origin "")
if(APPLE)
    set(_tvision_rpath_origin "@loader_path")
elseif(UNIX AND NOT EMSCRIPTEN)
    set(_tvision_rpath_origin "$ORIGIN")
endif()

function(_qmltui_tvision_set_install_rpath target install_dir)
    if(NOT _tvision_rpath_origin OR CMAKE_SKIP_INSTALL_RPATH OR CMAKE_SKIP_RPATH)
        return()
    endif()
    if(IS_ABSOLUTE "${install_dir}")
        set(_full_install_dir "${install_dir}")
    else()
        set(_full_install_dir "${CMAKE_INSTALL_PREFIX}/${install_dir}")
    endif()
    set(_full_libdir "${CMAKE_INSTALL_FULL_LIBDIR}")
    cmake_path(NORMAL_PATH _full_install_dir)
    cmake_path(NORMAL_PATH _full_libdir)
    file(RELATIVE_PATH _rel_libdir "${_full_install_dir}" "${_full_libdir}")
    if(_rel_libdir STREQUAL "" OR _rel_libdir STREQUAL ".")
        set(_rpath "${_tvision_rpath_origin}")
    else()
        string(REGEX REPLACE "/+$" "" _rel_libdir "${_rel_libdir}")
        set(_rpath "${_tvision_rpath_origin};${_tvision_rpath_origin}/${_rel_libdir}")
    endif()
    set_target_properties(${target} PROPERTIES INSTALL_RPATH "${_rpath}")
endfunction()

set_source_files_properties(
    qml/TvTheme.qml
    qml/TvMnemonic.qml
    PROPERTIES QT_QML_SINGLETON_TYPE TRUE
)

set(_tvision_module_deps
    DEPENDENCIES
        QtQml
)
get_target_property(_qmltui_is_imported QmlTui::Core IMPORTED)
if(_qmltui_is_imported)
    list(APPEND _tvision_module_deps
        QmlTui
        QmlTui.Controls
    )
    if(QmlTui_QML_IMPORT_PATH)
        list(APPEND _tvision_module_deps IMPORT_PATH "${QmlTui_QML_IMPORT_PATH}")
    endif()
else()
    list(APPEND _tvision_module_deps
        TARGET QmlTui::Core
        TARGET QmlTui::Controls
    )
endif()

set(_tvision_public_headers
    src/TvDesktopSurface.h
    src/TvDropShadow.h
    src/TvDragHandle.h
    src/TvPalette.h
)

set(_tvision_qml_files
    qml/TvTheme.qml
    qml/TvMnemonic.qml
    qml/TvButton.qml
    qml/TvStatusLine.qml
    qml/TvMenu.qml
    qml/TvMenuBar.qml
    qml/TvWindow.qml
    qml/TvDesktop.qml
    qml/TvDialog.qml
)

set(_tvision_theme_qml_files
    qml/themes/BorlandBlueTheme.qml
    qml/themes/TurboCyanTheme.qml
    qml/themes/DarkDosTheme.qml
    qml/themes/MonochromeTheme.qml
)

qt_add_qml_module(QmlTuiTVision
    URI QmlTui.TVision
    ${_tvision_static_qml_module}
    OUTPUT_TARGETS _tvision_output_targets
    OUTPUT_DIRECTORY "${QT_QML_OUTPUT_DIRECTORY}/QmlTui/TVision"
    SOURCES
        ${_tvision_public_headers}
        src/TvDesktopSurface.cpp
        src/TvDropShadow.cpp
        src/TvDragHandle.cpp
        src/TvPalette.cpp
    QML_FILES
        ${_tvision_qml_files}
        ${_tvision_theme_qml_files}
    ${_tvision_module_deps}
)

target_include_directories(QmlTuiTVision
    PUBLIC
        $<BUILD_INTERFACE:${CMAKE_CURRENT_SOURCE_DIR}/src>
        $<INSTALL_INTERFACE:${CMAKE_INSTALL_INCLUDEDIR}>
        $<INSTALL_INTERFACE:${CMAKE_INSTALL_INCLUDEDIR}/QmlTui/TVision>
    PRIVATE
        ${CMAKE_CURRENT_SOURCE_DIR}
)
target_link_libraries(QmlTuiTVision
    PUBLIC
        Qt6::Core
        Qt6::Qml
        QmlTui::Core
        QmlTui::Controls
)

get_target_property(_tvision_library_type QmlTuiTVision TYPE)
if(_tvision_library_type STREQUAL "STATIC_LIBRARY")
    target_link_libraries(QmlTuiTVision INTERFACE QmlTuiTVisionplugin)
elseif(_tvision_library_type STREQUAL "SHARED_LIBRARY")
    if(PROJECT_VERSION_MAJOR EQUAL 0)
        set(_tvision_soversion "${PROJECT_VERSION_MAJOR}.${PROJECT_VERSION_MINOR}")
    else()
        set(_tvision_soversion "${PROJECT_VERSION_MAJOR}")
    endif()
    set_target_properties(QmlTuiTVision PROPERTIES
        VERSION "${PROJECT_VERSION}"
        SOVERSION "${_tvision_soversion}"
    )
    unset(_tvision_soversion)
endif()

set_target_properties(QmlTuiTVision PROPERTIES EXPORT_NAME TVision)
set_target_properties(QmlTuiTVisionplugin PROPERTIES EXPORT_NAME TVisionPlugin)
_qmltui_tvision_set_install_rpath(QmlTuiTVision "${CMAKE_INSTALL_LIBDIR}")
_qmltui_tvision_set_install_rpath(QmlTuiTVisionplugin "${QMLTUI_INSTALL_QMLDIR}/QmlTui/TVision")

if(NOT TARGET QmlTui::TVision)
    add_library(QmlTui::TVision ALIAS QmlTuiTVision)
endif()

set(QmlTuiTVision_QML_IMPORT_PATH "${QT_QML_OUTPUT_DIRECTORY}")
set(QmlTuiTVision_DOC_DIR "${CMAKE_CURRENT_SOURCE_DIR}")
set(QmlTuiTVision_LICENSE_FILES
    "${CMAKE_CURRENT_SOURCE_DIR}/LICENSE.md"
    "${CMAKE_CURRENT_SOURCE_DIR}/LICENSES/BSD-3-Clause.txt"
)
if(NOT _tvision_is_top_level)
    set(QmlTuiTVision_QML_IMPORT_PATH "${QmlTuiTVision_QML_IMPORT_PATH}" PARENT_SCOPE)
    set(QmlTuiTVision_DOC_DIR "${QmlTuiTVision_DOC_DIR}" PARENT_SCOPE)
    set(QmlTuiTVision_LICENSE_FILES "${QmlTuiTVision_LICENSE_FILES}" PARENT_SCOPE)
endif()

if(QMLTUI_TVISION_INSTALL)
    install(TARGETS QmlTuiTVision
        EXPORT QmlTuiTVisionTargets
        LIBRARY DESTINATION "${CMAKE_INSTALL_LIBDIR}"
        RUNTIME DESTINATION "${CMAKE_INSTALL_BINDIR}"
        ARCHIVE DESTINATION "${CMAKE_INSTALL_LIBDIR}"
    )
    install(TARGETS QmlTuiTVisionplugin
        EXPORT QmlTuiTVisionTargets
        LIBRARY DESTINATION "${QMLTUI_INSTALL_QMLDIR}/QmlTui/TVision"
        RUNTIME DESTINATION "${QMLTUI_INSTALL_QMLDIR}/QmlTui/TVision"
        ARCHIVE DESTINATION "${QMLTUI_INSTALL_QMLDIR}/QmlTui/TVision"
    )
    if(_tvision_output_targets)
        install(TARGETS ${_tvision_output_targets}
            EXPORT QmlTuiTVisionTargets
            LIBRARY DESTINATION "${CMAKE_INSTALL_LIBDIR}"
            ARCHIVE DESTINATION "${CMAKE_INSTALL_LIBDIR}"
            OBJECTS DESTINATION "${CMAKE_INSTALL_LIBDIR}"
        )
    endif()
    install(FILES
        "${QT_QML_OUTPUT_DIRECTORY}/QmlTui/TVision/qmldir"
        "${QT_QML_OUTPUT_DIRECTORY}/QmlTui/TVision/QmlTuiTVision.qmltypes"
        DESTINATION "${QMLTUI_INSTALL_QMLDIR}/QmlTui/TVision"
    )
    install(FILES ${_tvision_qml_files}
        DESTINATION "${QMLTUI_INSTALL_QMLDIR}/QmlTui/TVision/qml"
    )
    install(FILES "${QT_QML_OUTPUT_DIRECTORY}/QmlTui/TVision/qml/qmldir"
        DESTINATION "${QMLTUI_INSTALL_QMLDIR}/QmlTui/TVision/qml"
        OPTIONAL
    )
    install(FILES ${_tvision_theme_qml_files}
        DESTINATION "${QMLTUI_INSTALL_QMLDIR}/QmlTui/TVision/qml/themes"
    )
    install(FILES "${QT_QML_OUTPUT_DIRECTORY}/QmlTui/TVision/qml/themes/qmldir"
        DESTINATION "${QMLTUI_INSTALL_QMLDIR}/QmlTui/TVision/qml/themes"
        OPTIONAL
    )
    install(FILES ${_tvision_public_headers}
        DESTINATION "${CMAKE_INSTALL_INCLUDEDIR}/QmlTui/TVision"
    )

    configure_package_config_file(
        cmake/QmlTuiTVisionConfig.cmake.in
        "${CMAKE_CURRENT_BINARY_DIR}/QmlTuiTVisionConfig.cmake"
        INSTALL_DESTINATION "${CMAKE_INSTALL_LIBDIR}/cmake/QmlTuiTVision"
        PATH_VARS QMLTUI_INSTALL_QMLDIR QMLTUI_TVISION_INSTALL_DOCDIR
    )
    if(PROJECT_VERSION_MAJOR EQUAL 0)
        set(_tvision_version_compat SameMinorVersion)
    else()
        set(_tvision_version_compat SameMajorVersion)
    endif()
    write_basic_package_version_file(
        "${CMAKE_CURRENT_BINARY_DIR}/QmlTuiTVisionConfigVersion.cmake"
        VERSION "${PROJECT_VERSION}"
        COMPATIBILITY ${_tvision_version_compat}
    )
    unset(_tvision_version_compat)
    install(EXPORT QmlTuiTVisionTargets
        FILE QmlTuiTVisionTargets.cmake
        NAMESPACE QmlTui::
        DESTINATION "${CMAKE_INSTALL_LIBDIR}/cmake/QmlTuiTVision"
    )
    install(FILES
        "${CMAKE_CURRENT_BINARY_DIR}/QmlTuiTVisionConfig.cmake"
        "${CMAKE_CURRENT_BINARY_DIR}/QmlTuiTVisionConfigVersion.cmake"
        DESTINATION "${CMAKE_INSTALL_LIBDIR}/cmake/QmlTuiTVision"
    )
    install(FILES
        LICENSE.md
        LICENSES/BSD-3-Clause.txt
        DESTINATION "${QMLTUI_TVISION_INSTALL_DOCDIR}"
    )
endif()

if(QMLTUI_TVISION_BUILD_TESTS)
    qt_add_executable(tst_tvision_primitives
        tests/tst_tvision_primitives.cpp
    )
    target_link_libraries(tst_tvision_primitives PRIVATE
        Qt6::Core
        Qt6::Qml
        Qt6::Test
        QmlTui::Core
        QmlTui::TVision
    )
    if(TARGET QmlTuiTVisionplugin)
        add_dependencies(tst_tvision_primitives QmlTuiTVisionplugin)
    endif()
    add_test(NAME tst_tvision_primitives COMMAND tst_tvision_primitives)
    set(_tvision_test_import_dirs "${QT_QML_OUTPUT_DIRECTORY}")
    if(QmlTui_QML_IMPORT_PATH)
        list(APPEND _tvision_test_import_dirs "${QmlTui_QML_IMPORT_PATH}")
    endif()
    list(REMOVE_DUPLICATES _tvision_test_import_dirs)
    if(WIN32)
        string(REPLACE ";" "\\;" _tvision_test_import_path "${_tvision_test_import_dirs}")
    else()
        string(JOIN ":" _tvision_test_import_path ${_tvision_test_import_dirs})
    endif()
    set_tests_properties(tst_tvision_primitives PROPERTIES
        ENVIRONMENT "QML2_IMPORT_PATH=${_tvision_test_import_path};QML_IMPORT_PATH=${_tvision_test_import_path}"
        LABELS "Unit"
    )
endif()

if(QMLTUI_TVISION_BUILD_EXAMPLES)
    add_subdirectory(examples/hello_tvision)
endif()

if(_tvision_is_top_level AND COMMAND qmltui_scenario_editor_support)
    qmltui_scenario_editor_support()
endif()

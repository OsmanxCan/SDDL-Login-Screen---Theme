cmake_minimum_required(VERSION 3.16)
project(canlogin VERSION 0.1 LANGUAGES CXX)
set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

find_package(Qt6 REQUIRED COMPONENTS Core Gui Quick Qml Multimedia)
qt_standard_project_setup(REQUIRES 6.8)

qt_add_executable(appcanlogin
    main.cpp
)

qt_add_qml_module(appcanlogin
    URI canlogin
    VERSION 1.0
    QML_FILES
        Main.qml
        components/UserSelector.qml
        components/Clock.qml
        components/InfoWidgets.qml
    RESOURCES
        theme.conf
)

target_link_libraries(appcanlogin
    PRIVATE
        Qt6::Core
        Qt6::Gui
        Qt6::Quick
        Qt6::Qml
        Qt6::Multimedia
)

set_target_properties(appcanlogin PROPERTIES
    MACOSX_BUNDLE_BUNDLE_VERSION ${PROJECT_VERSION}
    MACOSX_BUNDLE_SHORT_VERSION_STRING ${PROJECT_VERSION_MAJOR}.${PROJECT_VERSION_MINOR}
    MACOSX_BUNDLE TRUE
    WIN32_EXECUTABLE TRUE
)

include(GNUInstallDirs)
install(TARGETS appcanlogin
    BUNDLE  DESTINATION .
    LIBRARY DESTINATION ${CMAKE_INSTALL_LIBDIR}
    RUNTIME DESTINATION ${CMAKE_INSTALL_BINDIR}
)

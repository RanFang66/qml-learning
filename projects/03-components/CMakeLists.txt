cmake_minimum_required(VERSION 3.21)

project(ComponentGallery VERSION 0.1 LANGUAGES CXX)

set(CMAKE_CXX_STANDARD  20)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

find_package(Qt6 6.9 REQUIRED COMPONENTS Quick QuickControls2)

qt_standard_project_setup(REQUIRES 6.9)

qt_add_executable(ComponentGallery
    main.cpp
)

set_source_files_properties(qml/Theme.qml PROPERTIES QT_QML_SINGLETON_TYPE TRUE)

qt_add_qml_module(ComponentGallery
    URI ComponentGallery
    VERSION 1.0
    OUTPUT_DIRECTORY ${CMAKE_CURRENT_BINARY_DIR}/ComponentGallery_qml
    QML_FILES
        qml/Main.qml
        qml/Theme.qml
        qml/StatusLed.qml
        qml/GalleryPage.qml
        qml/AppButton.qml
        qml/IconButton.qml
        qml/LabeledField.qml
        qml/Card.qml
        qml/SectionHeader.qml
        qml/ConfirmDialog.qml
        qml/Toast.qml
        qml/SegmentedControl.qml
    RESOURCES 
        assets/icons/gear.svg
        assets/fonts/unscii.ttf
)


target_link_libraries(ComponentGallery PRIVATE
    Qt6::Quick
    Qt6::QuickControls2
)

set_target_properties(ComponentGallery PROPERTIES
    WIN32_EXECUTABLE ON
)





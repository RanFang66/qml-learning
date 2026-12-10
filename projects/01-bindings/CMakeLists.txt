cmake_minimum_required(VERSION 3.21)

project(BindingsLab VERSION 0.1 LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 20)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

find_package(Qt6 6.8 REQUIRED COMPONENTS Quick QuickControls2)

qt_standard_project_setup(REQUIRES 6.8)

qt_add_executable(BindingsLab
    main.cpp
)

qt_add_qml_module(BindingsLab
    URI BindingsLab
    VERSION 1.0
    # QML 模块默认输出到 <build>/BindingsLab/，与 Linux 下的可执行文件同名会冲突
    OUTPUT_DIRECTORY ${CMAKE_CURRENT_BINARY_DIR}/BindingsLab_qml
    QML_FILES
        qml/Main.qml
        qml/Section.qml
        qml/ConverterPage.qml
        qml/LinkagePage.qml
        qml/CounterPage.qml
        qml/BindingBreakPage.qml
        qml/LifecyclePage.qml
)

target_link_libraries(BindingsLab PRIVATE
    Qt6::Quick
    Qt6::QuickControls2
)

set_target_properties(BindingsLab PROPERTIES
    WIN32_EXECUTABLE ON
)
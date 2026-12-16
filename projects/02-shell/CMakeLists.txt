cmake_minimum_required(VERSION 3.21)

project(DashboardShell VERSION 0.1 LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 20)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

find_package(Qt6 6.9 REQUIRED COMPONENTS Quick QuickControls2)

qt_standard_project_setup(REQUIRES 6.9)

qt_add_executable(DashboardShell
	main.cpp
)

# Declare a singleton: pragma Singleton + QT_QML_SINGLETON_TYPE property.
set_source_files_properties(qml/UiConst.qml PROPERTIES QT_QML_SINGLETON_TYPE TRUE)

qt_add_qml_module(DashboardShell
	URI DashboardShell
	VERSION 1.0
	OUTPUT_DIRECTORY ${CMAKE_CURRENT_BINARY_DIR}/DashboardShell_qml
	QML_FILES
		qml/Main.qml
		qml/UiConst.qml
		qml/StatusLed.qml
		qml/NavList.qml
		qml/OverviewPage.qml
		qml/DevicesPage.qml
		qml/LogsPage.qml
		qml/SettingsPage.qml
)

target_link_libraries(DashboardShell PRIVATE
	Qt6::Quick
	Qt6::QuickControls2
)

set_target_properties(DashboardShell PROPERTIES
	WIN32_EXECUTABLE ON
)

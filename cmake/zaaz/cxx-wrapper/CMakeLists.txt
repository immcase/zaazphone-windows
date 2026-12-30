# ZaazTech: Belledonne's prebuilt Windows SDK has the C# wrapper of liblinphone, not the C++ one the app needs.
# Generates it from the SDK's source (liblinphone/wrappers/cpp, same commit as the prebuilt SDK), builds it against
# the prebuilt SDK and installs it there, like the SDK's own build does.
#   ZPS_SRC: linphone-sdk source (only liblinphone is needed)
cmake_minimum_required(VERSION 3.22)
project(LinphoneCxxWrapper VERSION 5.5.50 LANGUAGES C CXX)

include(GNUInstallDirs)
include(CMakePackageConfigHelpers)
find_package(Python3 REQUIRED COMPONENTS Interpreter) # needs pystache and six
find_package(Doxygen REQUIRED)

set(SDK "${CMAKE_INSTALL_PREFIX}")
set(LINPHONE "${ZPS_SRC}/liblinphone")
set(CPP "${LINPHONE}/wrappers/cpp")
set(CMAKE_CXX_STANDARD 17)

# The XML description of the C API, with upstream's own Doxyfile and without the HTML
set(top_srcdir "${LINPHONE}")
set(LINPHONE_VERSION ${PROJECT_VERSION})
set(LINPHONE_HEADER_ROOT_DIR "${SDK}/include")
file(GLOB_RECURSE HEADERS "${SDK}/include/linphone/*.h")
set(DOXYGEN_INPUT "")
foreach(HEADER ${HEADERS})
	string(APPEND DOXYGEN_INPUT " \"${HEADER}\"")
endforeach()
string(APPEND DOXYGEN_INPUT " \"${LINPHONE}/coreapi/help/doc/doxygen/doxygen.dox.in\"")
configure_file("${LINPHONE}/coreapi/help/doc/doxygen/Doxyfile.in" "${CMAKE_BINARY_DIR}/Doxyfile")
file(APPEND "${CMAKE_BINARY_DIR}/Doxyfile" "\nGENERATE_HTML = NO\nGENERATE_LATEX = NO\nHAVE_DOT = NO\nXML_PROGRAMLISTING = NO\nQUIET = YES\n"
	"PREDEFINED += LINPHONE_DEPRECATED= MS2_DEPRECATED= ORTP_DEPRECATED=\n") # else deprecated functions are lost

add_custom_command(OUTPUT "${CMAKE_BINARY_DIR}/src/linphone++.cc"
	COMMAND ${DOXYGEN_EXECUTABLE} "${CMAKE_BINARY_DIR}/Doxyfile" > doxygen.log 2>&1
	COMMAND ${Python3_EXECUTABLE} "${CPP}/genwrapper.py" "${CMAKE_BINARY_DIR}/xml"
	WORKING_DIRECTORY "${CMAKE_BINARY_DIR}"
	DEPENDS "${CPP}/genwrapper.py"
	VERBATIM
)

add_library(liblinphone++ SHARED "${CPP}/object.cc" "${CPP}/tools.cc" "${CMAKE_BINARY_DIR}/src/linphone++.cc")
set_target_properties(liblinphone++ PROPERTIES PREFIX "" OUTPUT_NAME liblinphone++)
target_compile_definitions(liblinphone++ PRIVATE LINPHONECXX_EXPORTS)
target_compile_options(liblinphone++ PRIVATE /bigobj)
target_include_directories(liblinphone++
	PUBLIC $<BUILD_INTERFACE:${CMAKE_BINARY_DIR}/include> $<BUILD_INTERFACE:${CPP}> $<INSTALL_INTERFACE:include>
	PRIVATE "${CMAKE_BINARY_DIR}/include/linphone++" "${SDK}/include"
)
target_link_libraries(liblinphone++ PRIVATE "${SDK}/lib/liblinphone.lib" "${SDK}/lib/belle-sip.lib" "${SDK}/lib/bctoolbox.lib")

install(TARGETS liblinphone++ EXPORT LinphoneCxxTargets
	RUNTIME DESTINATION bin LIBRARY DESTINATION lib ARCHIVE DESTINATION lib)
install(FILES "${CPP}/object.hh" DESTINATION include/linphone++)
install(DIRECTORY "${CMAKE_BINARY_DIR}/include/linphone++" DESTINATION include)
write_basic_package_version_file("${CMAKE_BINARY_DIR}/LinphoneCxxVersion.cmake" COMPATIBILITY AnyNewerVersion)
configure_file("${CPP}/LinphoneCxxConfig.cmake.in" LinphoneCxxConfig.cmake @ONLY)
install(EXPORT LinphoneCxxTargets FILE LinphoneCxxTargets.cmake DESTINATION share/LinphoneCxx/cmake)
install(FILES "${CMAKE_BINARY_DIR}/LinphoneCxxConfig.cmake" "${CMAKE_BINARY_DIR}/LinphoneCxxVersion.cmake"
	DESTINATION share/LinphoneCxx/cmake)

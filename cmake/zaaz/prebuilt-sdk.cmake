# ZaazTech: loads Belledonne's prebuilt SDK before the app looks for it. The modules of cmake/Modules then find the
# targets already there, as when the SDK is built in the same tree. Injected with CMAKE_PROJECT_Linphone_INCLUDE.
foreach(PACKAGE BCToolbox Belr Ortp Mediastreamer2 BelleSIP Lime LinphoneCxx)
	find_package(${PACKAGE} CONFIG REQUIRED PATHS "${LINPHONE_OUTPUT_DIR}" NO_DEFAULT_PATH)
endforeach()
include("${LINPHONE_OUTPUT_DIR}/share/BCToolbox/cmake/BCToolboxCMakeUtils.cmake")
if(NOT TARGET jsoncpp_lib)
	find_package(jsoncpp CONFIG REQUIRED PATHS "${LINPHONE_OUTPUT_DIR}" NO_DEFAULT_PATH)
endif()
foreach(LIBRARY xml2 sqlite3) # referenced by liblinphone, not exported by the SDK
	add_library(${LIBRARY} SHARED IMPORTED)
	set_target_properties(${LIBRARY} PROPERTIES
		IMPORTED_IMPLIB "${LINPHONE_OUTPUT_DIR}/lib/${LIBRARY}.lib"
		IMPORTED_LOCATION "${LINPHONE_OUTPUT_DIR}/bin/${LIBRARY}.dll")
endforeach()
include("${LINPHONE_OUTPUT_DIR}/share/LibLinphone/cmake/LibLinphoneTargets.cmake")

# Properties that the SDK does not export
set_target_properties(mediastreamer2 PROPERTIES MS2_PLUGINS_DIR "${LINPHONE_OUTPUT_DIR}/lib/mediastreamer/plugins")
set_target_properties(liblinphone PROPERTIES LIBLINPHONE_PLUGINS_DIR "${LINPHONE_OUTPUT_DIR}/lib/liblinphone/plugins")

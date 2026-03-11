# Additional clean files
cmake_minimum_required(VERSION 3.16)

if("${CONFIG}" STREQUAL "" OR "${CONFIG}" STREQUAL "Debug")
  file(REMOVE_RECURSE
  "CMakeFiles/appcanlogin_autogen.dir/AutogenUsed.txt"
  "CMakeFiles/appcanlogin_autogen.dir/ParseCache.txt"
  "appcanlogin_autogen"
  )
endif()

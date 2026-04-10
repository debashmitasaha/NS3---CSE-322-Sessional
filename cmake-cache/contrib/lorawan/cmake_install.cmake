# Install script for directory: /home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/lorawan

# Set the install prefix
if(NOT DEFINED CMAKE_INSTALL_PREFIX)
  set(CMAKE_INSTALL_PREFIX "/usr/local")
endif()
string(REGEX REPLACE "/$" "" CMAKE_INSTALL_PREFIX "${CMAKE_INSTALL_PREFIX}")

# Set the install configuration name.
if(NOT DEFINED CMAKE_INSTALL_CONFIG_NAME)
  if(BUILD_TYPE)
    string(REGEX REPLACE "^[^A-Za-z0-9_]+" ""
           CMAKE_INSTALL_CONFIG_NAME "${BUILD_TYPE}")
  else()
    set(CMAKE_INSTALL_CONFIG_NAME "default")
  endif()
  message(STATUS "Install configuration: \"${CMAKE_INSTALL_CONFIG_NAME}\"")
endif()

# Set the component getting installed.
if(NOT CMAKE_INSTALL_COMPONENT)
  if(COMPONENT)
    message(STATUS "Install component: \"${COMPONENT}\"")
    set(CMAKE_INSTALL_COMPONENT "${COMPONENT}")
  else()
    set(CMAKE_INSTALL_COMPONENT)
  endif()
endif()

# Install shared libraries without execute permission?
if(NOT DEFINED CMAKE_INSTALL_SO_NO_EXE)
  set(CMAKE_INSTALL_SO_NO_EXE "1")
endif()

# Is this installation the result of a crosscompile?
if(NOT DEFINED CMAKE_CROSSCOMPILING)
  set(CMAKE_CROSSCOMPILING "FALSE")
endif()

# Set default install directory permissions.
if(NOT DEFINED CMAKE_OBJDUMP)
  set(CMAKE_OBJDUMP "/usr/bin/objdump")
endif()

if(CMAKE_INSTALL_COMPONENT STREQUAL "Unspecified" OR NOT CMAKE_INSTALL_COMPONENT)
  if(EXISTS "$ENV{DESTDIR}${CMAKE_INSTALL_PREFIX}/lib/libns3.45-lorawan-default.so" AND
     NOT IS_SYMLINK "$ENV{DESTDIR}${CMAKE_INSTALL_PREFIX}/lib/libns3.45-lorawan-default.so")
    file(RPATH_CHECK
         FILE "$ENV{DESTDIR}${CMAKE_INSTALL_PREFIX}/lib/libns3.45-lorawan-default.so"
         RPATH "/usr/local/lib:$ORIGIN/:$ORIGIN/../lib:/usr/local/lib64:$ORIGIN/:$ORIGIN/../lib64")
  endif()
  file(INSTALL DESTINATION "${CMAKE_INSTALL_PREFIX}/lib" TYPE SHARED_LIBRARY FILES "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/build/lib/libns3.45-lorawan-default.so")
  if(EXISTS "$ENV{DESTDIR}${CMAKE_INSTALL_PREFIX}/lib/libns3.45-lorawan-default.so" AND
     NOT IS_SYMLINK "$ENV{DESTDIR}${CMAKE_INSTALL_PREFIX}/lib/libns3.45-lorawan-default.so")
    file(RPATH_CHANGE
         FILE "$ENV{DESTDIR}${CMAKE_INSTALL_PREFIX}/lib/libns3.45-lorawan-default.so"
         OLD_RPATH "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/build/lib::::::::::"
         NEW_RPATH "/usr/local/lib:$ORIGIN/:$ORIGIN/../lib:/usr/local/lib64:$ORIGIN/:$ORIGIN/../lib64")
    if(CMAKE_INSTALL_DO_STRIP)
      execute_process(COMMAND "/usr/bin/strip" "$ENV{DESTDIR}${CMAKE_INSTALL_PREFIX}/lib/libns3.45-lorawan-default.so")
    endif()
  endif()
endif()

if(CMAKE_INSTALL_COMPONENT STREQUAL "Unspecified" OR NOT CMAKE_INSTALL_COMPONENT)
endif()

if(CMAKE_INSTALL_COMPONENT STREQUAL "Unspecified" OR NOT CMAKE_INSTALL_COMPONENT)
  file(INSTALL DESTINATION "${CMAKE_INSTALL_PREFIX}/include/ns3" TYPE FILE FILES
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/lorawan/model/lora-net-device.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/lorawan/model/lorawan-mac.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/lorawan/model/lora-phy.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/lorawan/model/building-penetration-loss.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/lorawan/model/correlated-shadowing-propagation-loss-model.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/lorawan/model/lora-channel.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/lorawan/model/lora-interference-helper.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/lorawan/model/gateway-lorawan-mac.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/lorawan/model/end-device-lorawan-mac.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/lorawan/model/class-a-end-device-lorawan-mac.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/lorawan/model/gateway-lora-phy.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/lorawan/model/end-device-lora-phy.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/lorawan/model/simple-end-device-lora-phy.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/lorawan/model/simple-gateway-lora-phy.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/lorawan/model/sub-band.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/lorawan/model/logical-lora-channel.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/lorawan/model/logical-lora-channel-helper.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/lorawan/model/periodic-sender.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/lorawan/model/one-shot-sender.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/lorawan/model/forwarder.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/lorawan/model/lorawan-mac-header.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/lorawan/model/lora-frame-header.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/lorawan/model/mac-command.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/lorawan/model/lora-device-address.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/lorawan/model/lora-device-address-generator.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/lorawan/model/lora-tag.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/lorawan/model/network-server.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/lorawan/model/network-status.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/lorawan/model/network-controller.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/lorawan/model/network-controller-components.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/lorawan/model/network-scheduler.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/lorawan/model/end-device-status.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/lorawan/model/gateway-status.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/lorawan/model/lora-radio-energy-model.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/lorawan/model/lora-tx-current-model.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/lorawan/model/lora-utils.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/lorawan/model/adr-component.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/lorawan/model/hex-grid-position-allocator.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/lorawan/helper/lora-radio-energy-model-helper.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/lorawan/helper/lora-helper.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/lorawan/helper/lora-phy-helper.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/lorawan/helper/lorawan-mac-helper.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/lorawan/helper/periodic-sender-helper.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/lorawan/helper/one-shot-sender-helper.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/lorawan/helper/forwarder-helper.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/lorawan/helper/network-server-helper.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/lorawan/helper/lora-packet-tracker.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/lorawan/test/utilities.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/build/include/ns3/lorawan-module.h"
    )
endif()

if(NOT CMAKE_INSTALL_LOCAL_ONLY)
  # Include the install script for each subdirectory.
  include("/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/cmake-cache/contrib/lorawan/examples/cmake_install.cmake")

endif()


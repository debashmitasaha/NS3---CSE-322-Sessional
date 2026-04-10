# Install script for directory: /home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/nr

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
  if(EXISTS "$ENV{DESTDIR}${CMAKE_INSTALL_PREFIX}/lib/libns3.45-nr-default.so" AND
     NOT IS_SYMLINK "$ENV{DESTDIR}${CMAKE_INSTALL_PREFIX}/lib/libns3.45-nr-default.so")
    file(RPATH_CHECK
         FILE "$ENV{DESTDIR}${CMAKE_INSTALL_PREFIX}/lib/libns3.45-nr-default.so"
         RPATH "/usr/local/lib:$ORIGIN/:$ORIGIN/../lib:/usr/local/lib64:$ORIGIN/:$ORIGIN/../lib64")
  endif()
  file(INSTALL DESTINATION "${CMAKE_INSTALL_PREFIX}/lib" TYPE SHARED_LIBRARY FILES "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/build/lib/libns3.45-nr-default.so")
  if(EXISTS "$ENV{DESTDIR}${CMAKE_INSTALL_PREFIX}/lib/libns3.45-nr-default.so" AND
     NOT IS_SYMLINK "$ENV{DESTDIR}${CMAKE_INSTALL_PREFIX}/lib/libns3.45-nr-default.so")
    file(RPATH_CHANGE
         FILE "$ENV{DESTDIR}${CMAKE_INSTALL_PREFIX}/lib/libns3.45-nr-default.so"
         OLD_RPATH "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/build/lib::::::::::"
         NEW_RPATH "/usr/local/lib:$ORIGIN/:$ORIGIN/../lib:/usr/local/lib64:$ORIGIN/:$ORIGIN/../lib64")
    if(CMAKE_INSTALL_DO_STRIP)
      execute_process(COMMAND "/usr/bin/strip" "$ENV{DESTDIR}${CMAKE_INSTALL_PREFIX}/lib/libns3.45-nr-default.so")
    endif()
  endif()
endif()

if(CMAKE_INSTALL_COMPONENT STREQUAL "Unspecified" OR NOT CMAKE_INSTALL_COMPONENT)
endif()

if(CMAKE_INSTALL_COMPONENT STREQUAL "Unspecified" OR NOT CMAKE_INSTALL_COMPONENT)
  file(INSTALL DESTINATION "${CMAKE_INSTALL_PREFIX}/include/ns3" TYPE FILE FILES
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/nr/helper/beamforming-helper-base.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/nr/helper/cc-bwp-helper.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/nr/helper/file-scenario-helper.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/nr/helper/grid-scenario-helper.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/nr/helper/hexagonal-grid-scenario-helper.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/nr/helper/ideal-beamforming-helper.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/nr/helper/node-distribution-scenario-interface.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/nr/helper/nr-bearer-stats-calculator.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/nr/helper/nr-bearer-stats-connector.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/nr/helper/nr-bearer-stats-simple.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/nr/helper/nr-channel-helper.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/nr/helper/nr-epc-helper.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/nr/helper/nr-helper.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/nr/helper/nr-mac-rx-trace.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/nr/helper/nr-mac-scheduling-stats.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/nr/helper/nr-no-backhaul-epc-helper.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/nr/helper/nr-phy-rx-trace.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/nr/helper/nr-point-to-point-epc-helper-base.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/nr/helper/nr-point-to-point-epc-helper.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/nr/helper/nr-radio-environment-map-helper.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/nr/helper/nr-spectrum-value-helper.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/nr/helper/nr-stats-calculator.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/nr/helper/realistic-beamforming-helper.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/nr/helper/scenario-parameters.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/nr/helper/three-gpp-ftp-m1-helper.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/nr/model/bandwidth-part-gnb.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/nr/model/bandwidth-part-ue.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/nr/model/beam-id.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/nr/model/beam-manager.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/nr/model/beamforming-vector.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/nr/model/bwp-manager-algorithm.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/nr/model/bwp-manager-gnb.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/nr/model/bwp-manager-ue.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/nr/model/ideal-beamforming-algorithm.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/nr/model/lena-error-model.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/nr/model/nr-a2-a4-rsrq-handover-algorithm.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/nr/model/nr-a3-rsrp-handover-algorithm.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/nr/model/nr-amc.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/nr/model/nr-anr-sap.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/nr/model/nr-anr.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/nr/model/nr-as-sap.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/nr/model/nr-asn1-header.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/nr/model/nr-cb-two-port.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/nr/model/nr-cb-type-one-sp.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/nr/model/nr-cb-type-one.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/nr/model/nr-ccm-mac-sap.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/nr/model/nr-ccm-rrc-sap.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/nr/model/nr-ch-access-manager.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/nr/model/nr-chunk-processor.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/nr/model/nr-common.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/nr/model/nr-component-carrier.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/nr/model/nr-control-messages.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/nr/model/nr-csi-rs-filter.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/nr/model/nr-eesm-cc-t1.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/nr/model/nr-eesm-cc-t2.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/nr/model/nr-eesm-cc.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/nr/model/nr-eesm-error-model.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/nr/model/nr-eesm-ir-t1.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/nr/model/nr-eesm-ir-t2.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/nr/model/nr-eesm-ir.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/nr/model/nr-eesm-t1.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/nr/model/nr-eesm-t2.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/nr/model/nr-epc-gnb-application.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/nr/model/nr-epc-gnb-s1-sap.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/nr/model/nr-epc-gtpc-header.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/nr/model/nr-epc-gtpu-header.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/nr/model/nr-epc-mme-application.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/nr/model/nr-epc-pgw-application.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/nr/model/nr-epc-s11-sap.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/nr/model/nr-epc-s1ap-sap.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/nr/model/nr-epc-sgw-application.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/nr/model/nr-epc-tft-classifier.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/nr/model/nr-epc-tft.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/nr/model/nr-epc-ue-nas.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/nr/model/nr-epc-x2-header.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/nr/model/nr-epc-x2-sap.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/nr/model/nr-epc-x2.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/nr/model/nr-eps-bearer-tag.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/nr/model/nr-eps-bearer.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/nr/model/nr-error-model.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/nr/model/nr-fh-control.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/nr/model/nr-fh-phy-sap.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/nr/model/nr-fh-sched-sap.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/nr/model/nr-gnb-cmac-sap.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/nr/model/nr-gnb-component-carrier-manager.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/nr/model/nr-gnb-cphy-sap.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/nr/model/nr-gnb-mac.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/nr/model/nr-gnb-net-device.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/nr/model/nr-gnb-phy.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/nr/model/nr-gnb-rrc.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/nr/model/nr-handover-algorithm.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/nr/model/nr-handover-management-sap.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/nr/model/nr-harq-phy.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/nr/model/nr-initial-association.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/nr/model/nr-interference-base.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/nr/model/nr-interference.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/nr/model/nr-lte-amc.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/nr/model/nr-lte-mi-error-model.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/nr/model/nr-mac-csched-sap.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/nr/model/nr-mac-harq-process.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/nr/model/nr-mac-harq-vector.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/nr/model/nr-mac-header-fs-dl.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/nr/model/nr-mac-header-fs-ul.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/nr/model/nr-mac-header-fs.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/nr/model/nr-mac-header-vs-dl.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/nr/model/nr-mac-header-vs-ul.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/nr/model/nr-mac-header-vs.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/nr/model/nr-mac-pdu-info.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/nr/model/nr-mac-sap.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/nr/model/nr-mac-sched-sap.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/nr/model/nr-mac-scheduler-cqi-management.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/nr/model/nr-mac-scheduler-harq-rr.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/nr/model/nr-mac-scheduler-lc-alg.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/nr/model/nr-mac-scheduler-lc-qos.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/nr/model/nr-mac-scheduler-lc-rr.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/nr/model/nr-mac-scheduler-lcg.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/nr/model/nr-mac-scheduler-ns3.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/nr/model/nr-mac-scheduler-ofdma-mr.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/nr/model/nr-mac-scheduler-ofdma-pf.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/nr/model/nr-mac-scheduler-ofdma-qos.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/nr/model/nr-mac-scheduler-ofdma-rr.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/nr/model/nr-mac-scheduler-ofdma-symbol-per-beam.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/nr/model/nr-mac-scheduler-ofdma-random.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/nr/model/nr-mac-scheduler-ofdma.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/nr/model/nr-mac-scheduler-srs-default.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/nr/model/nr-mac-scheduler-srs.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/nr/model/nr-mac-scheduler-tdma-mr.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/nr/model/nr-mac-scheduler-tdma-pf.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/nr/model/nr-mac-scheduler-tdma-qos.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/nr/model/nr-mac-scheduler-tdma-rr.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/nr/model/nr-mac-scheduler-tdma-random.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/nr/model/nr-mac-scheduler-tdma.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/nr/model/nr-mac-scheduler-ue-info-mr.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/nr/model/nr-mac-scheduler-ue-info-pf.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/nr/model/nr-mac-scheduler-ue-info-qos.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/nr/model/nr-mac-scheduler-ue-info-rr.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/nr/model/nr-mac-scheduler-ue-info.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/nr/model/nr-mac-scheduler.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/nr/model/nr-mac-short-bsr-ce.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/nr/model/nr-mimo-chunk-processor.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/nr/model/nr-mimo-matrices.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/nr/model/nr-mimo-signal.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/nr/model/nr-net-device.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/nr/model/nr-no-op-component-carrier-manager.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/nr/model/nr-no-op-handover-algorithm.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/nr/model/nr-pdcp-header.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/nr/model/nr-pdcp-sap.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/nr/model/nr-pdcp-tag.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/nr/model/nr-pdcp.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/nr/model/nr-phy-mac-common.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/nr/model/nr-phy-sap.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/nr/model/nr-phy-tag.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/nr/model/nr-phy.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/nr/model/nr-pm-search-fast.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/nr/model/nr-pm-search-full.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/nr/model/nr-pm-search-ideal.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/nr/model/nr-pm-search-sasaoka.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/nr/model/nr-pm-search.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/nr/model/nr-radio-bearer-info.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/nr/model/nr-radio-bearer-tag.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/nr/model/nr-rlc-am-header.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/nr/model/nr-rlc-am.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/nr/model/nr-rlc-header.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/nr/model/nr-rlc-sap.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/nr/model/nr-rlc-sdu-status-tag.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/nr/model/nr-rlc-sequence-number.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/nr/model/nr-rlc-tag.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/nr/model/nr-rlc-tm.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/nr/model/nr-rlc-um.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/nr/model/nr-rlc.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/nr/model/nr-rrc-header.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/nr/model/nr-rrc-protocol-ideal.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/nr/model/nr-rrc-protocol-real.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/nr/model/nr-rrc-sap.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/nr/model/nr-simple-ue-component-carrier-manager.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/nr/model/nr-spectrum-phy.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/nr/model/nr-spectrum-signal-parameters.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/nr/model/nr-ue-ccm-rrc-sap.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/nr/model/nr-ue-cmac-sap.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/nr/model/nr-ue-component-carrier-manager.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/nr/model/nr-ue-cphy-sap.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/nr/model/nr-ue-mac.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/nr/model/nr-ue-net-device.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/nr/model/nr-ue-phy.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/nr/model/nr-ue-power-control.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/nr/model/nr-ue-rrc.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/nr/model/nr-vendor-specific-parameters.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/nr/model/realistic-beamforming-algorithm.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/nr/model/realistic-bf-manager.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/nr/model/resource-assignment-matrix.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/nr/model/sfnsf.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/nr/utils/channels/nyu/nyu-channel-condition-model.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/nr/utils/channels/nyu/nyu-channel-model.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/nr/utils/channels/nyu/nyu-propagation-loss-model.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/nr/utils/channels/nyu/nyu-spectrum-propagation-loss-model.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/nr/utils/distance-based-three-gpp-spectrum-propagation-loss-model.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/nr/utils/fast-fading-constant-position-mobility-model.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/nr/utils/nr-json.hpp"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/nr/utils/parse-string-to-vector.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/nr/utils/traffic-generators/helper/traffic-generator-helper.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/nr/utils/traffic-generators/helper/xr-traffic-mixer-helper.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/nr/utils/traffic-generators/model/traffic-generator-3gpp-audio-data.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/nr/utils/traffic-generators/model/traffic-generator-3gpp-generic-video.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/nr/utils/traffic-generators/model/traffic-generator-3gpp-pose-control.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/nr/utils/traffic-generators/model/traffic-generator-ftp-single.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/nr/utils/traffic-generators/model/traffic-generator-ngmn-ftp-multi.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/nr/utils/traffic-generators/model/traffic-generator-ngmn-gaming.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/nr/utils/traffic-generators/model/traffic-generator-ngmn-video.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/nr/utils/traffic-generators/model/traffic-generator-ngmn-voip.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/nr/utils/traffic-generators/model/traffic-generator.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/nr/utils/wraparound-model/hexagonal-wraparound-model.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/contrib/nr/utils/wraparound-three-gpp-spectrum-propagation-loss-model.h"
    "/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/build/include/ns3/nr-module.h"
    )
endif()

if(NOT CMAKE_INSTALL_LOCAL_ONLY)
  # Include the install script for each subdirectory.
  include("/home/debashmita/ns-allinone-3.45/rttcalcvul/ns-3.45-wormhole/cmake-cache/contrib/nr/examples/cmake_install.cmake")

endif()


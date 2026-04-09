#include "ns3/aodv-module.h"
#include "ns3/applications-module.h"
#include "ns3/core-module.h"
#include "ns3/energy-module.h"
#include "ns3/flow-monitor-module.h"
#include "ns3/internet-module.h"
#include "ns3/mobility-module.h"
#include "ns3/network-module.h"
#include "ns3/point-to-point-module.h"
#include "ns3/wifi-module.h"
#include "ns3/wifi-radio-energy-model-helper.h"

#include <algorithm>
#include <fstream>
#include <iomanip>
#include <string>

NS_LOG_COMPONENT_DEFINE("Wormhole");

using namespace ns3;
using namespace ns3::energy;

static void
CopyFileIfExists(const std::string& src, const std::string& dst)
{
    std::ifstream in(src, std::ios::binary);
    if (!in)
    {
        return;
    }
    std::ofstream out(dst, std::ios::binary);
    out << in.rdbuf();
}

void
wormhole(int argc, char* argv[])
{
#pragma GCC diagnostic ignored "-Wunused-variable"

    bool enableWormhole = true;
    uint32_t nWifis = 20;
    uint32_t nFlows = 10;
    uint32_t pktPerSec = 100;
    double speed = 5.0;
    double simTime = 60.0;
    bool mobility = true;
    double coverageSide = 500.0;
    double calibratedRTT = 0.0;
    double calibratedStddev = 0.0;
    bool adaptiveMu = false;
    uint32_t confidenceThreshold = 3;
    std::string phyMode("DsssRate11Mbps");
    std::string outputPrefix("wifi");
    bool enableDebugArtifacts = false;
    bool enableFlowMonitor = true;
    bool enableEnergyModel = true;
    double txPowerDbm = 33.0;

    CommandLine cmd;
    cmd.AddValue("EnableWormhole", "Enable wormhole attack", enableWormhole);
    cmd.AddValue("nNodes", "Number of wifi nodes", nWifis);
    cmd.AddValue("nFlows", "Number of UDP flows", nFlows);
    cmd.AddValue("pktPerSec", "Packets per second per flow", pktPerSec);
    cmd.AddValue("speed", "Node speed (m/s)", speed);
    cmd.AddValue("simTime", "Simulation time (s)", simTime);
    cmd.AddValue("mobility", "true=RandomWaypoint, false=static nodes", mobility);
    cmd.AddValue("coverageSide", "Square side length in meters", coverageSide);
    cmd.AddValue("CalibratedRTT", "Pre-calibrated E(RTT/hop) ms", calibratedRTT);
    cmd.AddValue("CalibratedStddev", "Pre-calibrated RTT stddev ms", calibratedStddev);
    cmd.AddValue("AdaptiveMu", "true=adaptive, false=paper fixed mu=2.5", adaptiveMu);
    cmd.AddValue("ConfidenceThreshold", "Confidence score threshold", confidenceThreshold);
    cmd.AddValue("phyMode", "Wifi phy mode", phyMode);
    cmd.AddValue("outputPrefix", "Prefix for output CSV files", outputPrefix);
    cmd.AddValue("enableDebugArtifacts", "Enable extra debug outputs", enableDebugArtifacts);
    cmd.AddValue("enableFlowMonitor", "Enable FlowMonitor collection (heavier)", enableFlowMonitor);
    cmd.AddValue("enableEnergyModel", "Enable per-node energy model (heavier)", enableEnergyModel);
    cmd.AddValue("txPowerDbm", "Wifi Tx power in dBm", txPowerDbm);
    cmd.Parse(argc, argv);

    if (nWifis < 5)
    {
        nWifis = 5;
    }

    const uint32_t sourceNodeId = 0;
    const uint32_t wormEnd1NodeId = 1;
    const uint32_t sinkNodeId = 3;

    NodeContainer nodes;
    nodes.Create(nWifis);

    NodeContainer malicious;
    malicious.Add(nodes.Get(wormEnd1NodeId));
    malicious.Add(nodes.Get(sinkNodeId));

    NodeContainer notMalicious;
    for (uint32_t i = 0; i < nWifis; ++i)
    {
        if (i == wormEnd1NodeId || i == sinkNodeId)
        {
            continue;
        }
        notMalicious.Add(nodes.Get(i));
    }

    WifiHelper wifi;
    wifi.SetStandard(WIFI_STANDARD_80211b);

    YansWifiPhyHelper wifiPhy;
    wifiPhy.SetErrorRateModel("ns3::NistErrorRateModel");

    YansWifiChannelHelper wifiChannel;
    wifiChannel.SetPropagationDelay("ns3::ConstantSpeedPropagationDelayModel");
    wifiChannel.AddPropagationLoss("ns3::TwoRayGroundPropagationLossModel",
                                   "SystemLoss",
                                   DoubleValue(1),
                                   "HeightAboveZ",
                                   DoubleValue(1.5));

    wifiPhy.Set("TxPowerStart", DoubleValue(txPowerDbm));
    wifiPhy.Set("TxPowerEnd", DoubleValue(txPowerDbm));
    wifiPhy.SetChannel(wifiChannel.Create());

    WifiMacHelper wifiMac;
    wifiMac.SetType("ns3::AdhocWifiMac");

    wifi.SetRemoteStationManager("ns3::ConstantRateWifiManager",
                                 "DataMode",
                                 StringValue(phyMode),
                                 "ControlMode",
                                 StringValue(phyMode));

    NetDeviceContainer devices = wifi.Install(wifiPhy, wifiMac, nodes);

    NetDeviceContainer wormholeDevices;
    if (enableWormhole)
    {
        PointToPointHelper p2p;
        p2p.SetDeviceAttribute("DataRate", StringValue("1Gbps"));
        p2p.SetChannelAttribute("Delay", StringValue("50ms"));
        wormholeDevices = p2p.Install(malicious);
    }

    MobilityHelper mobilityHelper;
    ObjectFactory pos;
    pos.SetTypeId("ns3::RandomRectanglePositionAllocator");
    pos.Set("X", StringValue("ns3::UniformRandomVariable[Min=0.0|Max=" + std::to_string(coverageSide) + "]"));
    pos.Set("Y", StringValue("ns3::UniformRandomVariable[Min=0.0|Max=" + std::to_string(coverageSide) + "]"));
    Ptr<PositionAllocator> posAlloc = pos.Create()->GetObject<PositionAllocator>();
    mobilityHelper.SetPositionAllocator(posAlloc);
    if (mobility)
    {
        mobilityHelper.SetMobilityModel("ns3::RandomWaypointMobilityModel",
                                        "Speed",
                                        StringValue("ns3::ConstantRandomVariable[Constant=" + std::to_string(speed) + "]"),
                                        "Pause",
                                        StringValue("ns3::ConstantRandomVariable[Constant=2.0]"),
                                        "PositionAllocator",
                                        PointerValue(posAlloc));
    }
    else
    {
        mobilityHelper.SetMobilityModel("ns3::ConstantPositionMobilityModel");
    }
    mobilityHelper.Install(nodes);

    EnergySourceContainer energySources;
    DeviceEnergyModelContainer radioEnergyModels;
    if (enableEnergyModel)
    {
        BasicEnergySourceHelper basicSourceHelper;
        basicSourceHelper.Set("BasicEnergySourceInitialEnergyJ", DoubleValue(100.0));
        energySources = basicSourceHelper.Install(nodes);

        WifiRadioEnergyModelHelper radioEnergyHelper;
        radioEnergyModels = radioEnergyHelper.Install(devices, energySources);
    }

    AodvHelper aodv;
    AodvHelper maliciousAodv;

    aodv.Set("HopDistanceMeters", DoubleValue(250.0));
    maliciousAodv.Set("HopDistanceMeters", DoubleValue(250.0));
    maliciousAodv.Set("TunnelDelay", TimeValue(MilliSeconds(50)));

    if (calibratedRTT > 0.0)
    {
        aodv.Set("CalibratedRTT", DoubleValue(calibratedRTT));
        maliciousAodv.Set("CalibratedRTT", DoubleValue(calibratedRTT));
    }
    if (calibratedStddev > 0.0)
    {
        aodv.Set("CalibratedStddev", DoubleValue(calibratedStddev));
        maliciousAodv.Set("CalibratedStddev", DoubleValue(calibratedStddev));
    }

    aodv.Set("AdaptiveMu", BooleanValue(adaptiveMu));
    maliciousAodv.Set("AdaptiveMu", BooleanValue(adaptiveMu));
    aodv.Set("ConfidenceThreshold", UintegerValue(confidenceThreshold));
    maliciousAodv.Set("ConfidenceThreshold", UintegerValue(confidenceThreshold));

    aodv.Set("RediscoveryInterval", TimeValue(Seconds(8)));
    aodv.Set("RediscoveryDst", Ipv4AddressValue(Ipv4Address("10.0.1.4")));
    aodv.Set("ExpectedHops", UintegerValue(0));
    aodv.Set("ActiveRouteTimeout", TimeValue(Seconds(8)));
    maliciousAodv.Set("ActiveRouteTimeout", TimeValue(Seconds(8)));

    if (enableWormhole)
    {
        maliciousAodv.Set("EnableWrmAttack", BooleanValue(true));
        maliciousAodv.Set("FirstEndOfWormTunnel", Ipv4AddressValue("192.168.1.1"));
        maliciousAodv.Set("SecondEndOfWormTunnel", Ipv4AddressValue("192.168.1.2"));
        maliciousAodv.Set("FirstEndWifiWormTunnel", Ipv4AddressValue("10.0.1.2"));
        maliciousAodv.Set("SecondEndWifiWormTunnel", Ipv4AddressValue("10.0.1.4"));
    }

    InternetStackHelper internet;
    internet.SetRoutingHelper(aodv);
    internet.Install(notMalicious);

    internet.SetRoutingHelper(maliciousAodv);
    internet.Install(malicious);

    Ipv4AddressHelper ipv4;
    ipv4.SetBase("10.0.1.0", "255.255.255.0");
    Ipv4InterfaceContainer ifaces = ipv4.Assign(devices);

    if (enableWormhole)
    {
        ipv4.SetBase("192.168.1.0", "255.255.255.0");
        ipv4.Assign(wormholeDevices);
    }

    if (enableDebugArtifacts)
    {
        std::cout << "=== Topology ===" << std::endl;
        for (uint32_t i = 0; i < nWifis; ++i)
        {
            std::cout << "Node " << i << " WiFi IP=" << ifaces.GetAddress(i)
                      << ((i == wormEnd1NodeId || i == sinkNodeId) ? " [MALICIOUS]" : "")
                      << (i == sourceNodeId ? " [SOURCE]" : "")
                      << (i == sinkNodeId ? " [SINK]" : "")
                      << std::endl;
        }
    }

    uint32_t nActualFlows = std::min<uint32_t>(nFlows, nWifis - 1);
    uint16_t basePort = 5000;
    ApplicationContainer sinkApps;
    ApplicationContainer srcApps;

    for (uint32_t i = 0; i < nActualFlows; ++i)
    {
        uint32_t dstIdx = (i == 0) ? sinkNodeId : ((i % (nWifis - 1)) + 1);
        Ipv4Address dstAddr = ifaces.GetAddress(dstIdx);

        PacketSinkHelper sinkHelper("ns3::UdpSocketFactory",
                                    InetSocketAddress(Ipv4Address::GetAny(), basePort + i));
        sinkApps.Add(sinkHelper.Install(nodes.Get(dstIdx)));

        OnOffHelper onoff("ns3::UdpSocketFactory", InetSocketAddress(dstAddr, basePort + i));
        onoff.SetAttribute("PacketSize", UintegerValue(128));
        onoff.SetAttribute("DataRate",
                           DataRateValue(DataRate(std::to_string(static_cast<uint64_t>(128 * 8 * pktPerSec)) + "bps")));
        onoff.SetAttribute("OnTime", StringValue("ns3::ConstantRandomVariable[Constant=1]"));
        onoff.SetAttribute("OffTime", StringValue("ns3::ConstantRandomVariable[Constant=0]"));
        srcApps.Add(onoff.Install(nodes.Get(sourceNodeId)));
    }

    sinkApps.Start(Seconds(0.0));
    sinkApps.Stop(Seconds(simTime));
    srcApps.Start(Seconds(5.0));
    srcApps.Stop(Seconds(simTime));

    if (enableDebugArtifacts)
    {
        Ptr<OutputStreamWrapper> routingStream =
            Create<OutputStreamWrapper>(outputPrefix + "_routes.txt", std::ios::out);
        aodv.PrintRoutingTableAllAt(Seconds(20), routingStream);
        maliciousAodv.PrintRoutingTableAllAt(Seconds(20), routingStream);
    }

    FlowMonitorHelper flowmon;
    Ptr<FlowMonitor> monitor;
    if (enableFlowMonitor)
    {
        monitor = flowmon.InstallAll();
    }

    Simulator::Stop(Seconds(simTime));
    Simulator::Run();

    std::map<FlowId, FlowMonitor::FlowStats> stats;
    Ptr<Ipv4FlowClassifier> classifier;
    if (enableFlowMonitor && monitor)
    {
        monitor->CheckForLostPackets();
        classifier = DynamicCast<Ipv4FlowClassifier>(flowmon.GetClassifier());
        stats = monitor->GetFlowStats();
    }

    std::string flowFile = outputPrefix + "_flow.csv";
    std::ofstream flowLog(flowFile);
    flowLog << "FlowId,Src,Dst,TxPackets,RxPackets,TxBytes,RxBytes,Throughput_Kbps,AvgDelay_ms,LostPackets\n";

    double totalTxPackets = 0.0;
    double totalRxPackets = 0.0;
    double totalTxBytes = 0.0;
    double totalRxBytes = 0.0;
    double totalDelayMs = 0.0;
    double totalLostPackets = 0.0;

    for (const auto& fs : stats)
    {
        if (!classifier)
        {
            continue;
        }
        Ipv4FlowClassifier::FiveTuple t = classifier->FindFlow(fs.first);
        const auto& st = fs.second;
        double duration = st.timeLastRxPacket.GetSeconds() - st.timeFirstTxPacket.GetSeconds();
        double throughput = (duration > 0.0) ? (st.rxBytes * 8.0 / duration / 1024.0) : 0.0;
        double avgDelayMs = (st.rxPackets > 0) ? (st.delaySum.GetMilliSeconds() / st.rxPackets) : 0.0;

        flowLog << fs.first << ","
                << t.sourceAddress << ","
                << t.destinationAddress << ","
                << st.txPackets << ","
                << st.rxPackets << ","
                << st.txBytes << ","
                << st.rxBytes << ","
                << throughput << ","
                << avgDelayMs << ","
                << st.lostPackets << "\n";

        totalTxPackets += st.txPackets;
        totalRxPackets += st.rxPackets;
        totalTxBytes += st.txBytes;
        totalRxBytes += st.rxBytes;
        totalDelayMs += st.delaySum.GetMilliSeconds();
        totalLostPackets += st.lostPackets;
    }
    flowLog.close();

    double throughputKbps = (simTime > 0.0) ? (totalRxBytes * 8.0 / simTime / 1000.0) : 0.0;
    double avgDelayMs = (totalRxPackets > 0.0) ? (totalDelayMs / totalRxPackets) : 0.0;
    double pdrPct = (totalTxPackets > 0.0) ? (100.0 * totalRxPackets / totalTxPackets) : 0.0;
    double dropPct = (totalTxPackets > 0.0) ? (100.0 * totalLostPackets / totalTxPackets) : 0.0;
    if (!enableFlowMonitor)
    {
        uint64_t sinkRxBytes = 0;
        for (uint32_t i = 0; i < sinkApps.GetN(); ++i)
        {
            Ptr<PacketSink> sink = DynamicCast<PacketSink>(sinkApps.Get(i));
            if (sink)
            {
                sinkRxBytes += sink->GetTotalRx();
            }
        }
        throughputKbps = (simTime > 0.0) ? (sinkRxBytes * 8.0 / simTime / 1000.0) : 0.0;
        avgDelayMs = -1.0;
        pdrPct = -1.0;
        dropPct = -1.0;
    }

    double totalEnergyUsedJ = 0.0;
    for (uint32_t i = 0; i < energySources.GetN(); ++i)
    {
        Ptr<BasicEnergySource> src = DynamicCast<BasicEnergySource>(energySources.Get(i));
        if (src)
        {
            totalEnergyUsedJ += (100.0 - src->GetRemainingEnergy());
        }
    }

    bool detected = false;
    {
        std::ifstream rttLog("rtt_aodv_node0.csv");
        std::string line;
        while (std::getline(rttLog, line))
        {
            if (line.find("YES_WORMHOLE") != std::string::npos)
            {
                detected = true;
                break;
            }
        }
    }

    CopyFileIfExists("rtt_aodv_node0.csv", outputPrefix + "_rtt_node0.csv");

    std::string metricsFile = outputPrefix + "_metrics.csv";
    std::ofstream mf(metricsFile, std::ios::app);
    if (mf.tellp() == 0)
    {
        mf << "nNodes,nFlows,pktPerSec,speed,wormhole,throughput_kbps,"
           << "avgDelay_ms,PDR_pct,dropRate_pct,energy_J,detected\n";
    }
    mf << nWifis << ","
       << nActualFlows << ","
       << pktPerSec << ","
       << speed << ","
       << (enableWormhole ? "yes" : "no") << ","
       << throughputKbps << ","
       << avgDelayMs << ","
       << pdrPct << ","
       << dropPct << ","
       << totalEnergyUsedJ << ","
       << (detected ? "yes" : "no") << "\n";
    mf.close();

    std::cout << "\n=== 802.11 Base-Paper Run Summary ===\n"
              << "Nodes=" << nWifis
              << " Flows=" << nActualFlows
              << " PktPerSec=" << pktPerSec
              << " Speed=" << speed
              << " Mobility=" << (mobility ? "ON" : "OFF")
              << " Area=" << coverageSide << "x" << coverageSide << "m"
              << " TxPower=" << txPowerDbm << "dBm\n"
              << "Throughput: " << throughputKbps << " Kbps\n"
              << "Avg Delay : " << ((avgDelayMs >= 0.0) ? std::to_string(avgDelayMs) + " ms"
                                                        : std::string("N/A (FlowMonitor disabled)"))
              << "\n"
              << "PDR       : " << ((pdrPct >= 0.0) ? std::to_string(pdrPct) + " %"
                                                   : std::string("N/A (FlowMonitor disabled)"))
              << "\n"
              << "Drop Ratio: " << ((dropPct >= 0.0) ? std::to_string(dropPct) + " %"
                                                    : std::string("N/A (FlowMonitor disabled)"))
              << "\n"
              << "Energy    : " << totalEnergyUsedJ << " J"
              << (enableEnergyModel ? "" : " (disabled)") << "\n"
              << "Detected  : " << (detected ? "yes" : "no") << std::endl;

#pragma GCC diagnostic pop

    Simulator::Destroy();
}

int
main(int argc, char* argv[])
{
    wormhole(argc, argv);
    return 0;
}

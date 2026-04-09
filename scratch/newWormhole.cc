#include "ns3/aodv-module.h"
#include "ns3/applications-module.h"
#include "ns3/core-module.h"
#include "ns3/flow-monitor-module.h"
#include "ns3/internet-module.h"
#include "ns3/mobility-module.h"
#include "ns3/netanim-module.h"
#include "ns3/network-module.h"
#include "ns3/point-to-point-module.h"
#include "ns3/wifi-module.h"

NS_LOG_COMPONENT_DEFINE("Wormhole");

using namespace ns3;

std::ofstream g_rttLog;   // kept for flow CSV only

void
ReceivePacket(Ptr<const Packet> p, const Address& addr)
{
    std::cout << Simulator::Now().GetSeconds() << "\t" << p->GetSize() << "\n";
}


void
wormhole(int param_count, char* param_list[])
{
#pragma GCC diagnostic ignored "-Wunused-variable"

    bool     enableWormhole       = true;
    int      nWifis               = 5;
    double   calibratedRTT        = 0.0;
    double   calibratedStddev     = 0.0;
    bool     adaptiveMu           = false;
    uint32_t confidenceThreshold  = 3;
    std::string phyMode("DsssRate11Mbps");
    std::string appDataRate("250Kbps");
    std::string tunnelDataRate("250Kbps");
    bool enableMobility = true;

    CommandLine cmd;
    cmd.AddValue("EnableWormhole",      "Enable Wormhole Attack",                       enableWormhole);
    cmd.AddValue("CalibratedRTT",       "Pre-calibrated E(RTT/hop) ms from normal run", calibratedRTT);
    cmd.AddValue("CalibratedStddev",    "Pre-calibrated RTT stddev ms from normal run", calibratedStddev);
    cmd.AddValue("AdaptiveMu",          "true=adaptive K*std, false=paper fixed 2.5ms", adaptiveMu);
    cmd.AddValue("ConfidenceThreshold", "Score threshold for wormhole declaration",      confidenceThreshold);
    cmd.AddValue("phyMode",             "Wifi Phy mode",                                phyMode);
    cmd.AddValue("AppDataRate",         "Offered TCP app rate (e.g., 250Kbps, 2Mbps)",  appDataRate);
    cmd.AddValue("TunnelDataRate",      "P2P wormhole tunnel rate (e.g., 128Kbps)",      tunnelDataRate);
    cmd.AddValue("EnableMobility",      "true=random-waypoint, false=fixed proof topology", enableMobility);
    cmd.Parse(param_count, param_list);

    //  Node containers 
    NodeContainer cdevices;
    cdevices.Create(nWifis);

    // Node 0 — source      (legitimate)
    // Node 1 — malicious   (wormhole end 1)
    // Node 2 — relay       (legitimate)
    // Node 3 — malicious   (wormhole end 2) also sink
    // Node 4 — extra       (legitimate)

    NodeContainer not_malicious;
    not_malicious.Add(cdevices.Get(0));
    not_malicious.Add(cdevices.Get(2));
    not_malicious.Add(cdevices.Get(4));

    NodeContainer malicious;
    malicious.Add(cdevices.Get(1));
    malicious.Add(cdevices.Get(3));

    // WiFi setup 
    WifiHelper wifi;
    wifi.SetStandard(WIFI_STANDARD_80211b);

    YansWifiPhyHelper wifiPhy;
    wifiPhy.SetErrorRateModel("ns3::NistErrorRateModel");
    wifiPhy.SetPcapDataLinkType(YansWifiPhyHelper::DLT_IEEE802_11);

    YansWifiChannelHelper wifiChannel;
    wifiChannel.SetPropagationDelay("ns3::ConstantSpeedPropagationDelayModel");
    wifiChannel.AddPropagationLoss("ns3::TwoRayGroundPropagationLossModel",
                                   "SystemLoss",   DoubleValue(1),
                                   "HeightAboveZ", DoubleValue(1.5));

    wifiPhy.Set("TxPowerStart", DoubleValue(18));
    wifiPhy.Set("TxPowerEnd",   DoubleValue(18));
    wifiPhy.SetChannel(wifiChannel.Create());

    WifiMacHelper wifiMac;
    wifiMac.SetType("ns3::AdhocWifiMac");

    wifi.SetRemoteStationManager("ns3::ConstantRateWifiManager",
                                 "DataMode",    StringValue(phyMode),
                                 "ControlMode", StringValue(phyMode));

    NetDeviceContainer devices = wifi.Install(wifiPhy, wifiMac, cdevices);

    //  P2P wormhole tunnel 
    NetDeviceContainer wormholeDevices;
    if (enableWormhole)
    {
        PointToPointHelper p2p;
        p2p.SetDeviceAttribute("DataRate", StringValue(tunnelDataRate));
        p2p.SetChannelAttribute("Delay",   StringValue("50ms"));
        wormholeDevices = p2p.Install(malicious);
    }

    //  Mobility / Positioning 
    MobilityHelper mobilityAdhoc;
    if (enableMobility)
    {
        // Random Waypoint Mobility 
        ObjectFactory pos;
        pos.SetTypeId("ns3::RandomRectanglePositionAllocator");
        pos.Set("X", StringValue("ns3::UniformRandomVariable[Min=0.0|Max=500.0]"));
        pos.Set("Y", StringValue("ns3::UniformRandomVariable[Min=0.0|Max=500.0]"));
        Ptr<PositionAllocator> posAlloc = pos.Create()->GetObject<PositionAllocator>();

        mobilityAdhoc.SetPositionAllocator(posAlloc);
        mobilityAdhoc.SetMobilityModel(
            "ns3::RandomWaypointMobilityModel",
            "Speed",  StringValue("ns3::UniformRandomVariable[Min=1.0|Max=20.0]"),
            "Pause",  StringValue("ns3::ConstantRandomVariable[Constant=2.0]"),
            "PositionAllocator", PointerValue(posAlloc));
        mobilityAdhoc.Install(cdevices);

        std::cout << "=== Mobility: RandomWaypoint | Area=500x500m | Speed=1-20m/s | Pause=2s ===" << std::endl;
    }
    else
    {
        // Deterministic line topology
        Ptr<ListPositionAllocator> posAlloc = CreateObject<ListPositionAllocator>();
        posAlloc->Add(Vector(0.0,    0.0, 0.0)); // Node 0 (source)
        posAlloc->Add(Vector(250.0,  0.0, 0.0)); // Node 1 (malicious)
        posAlloc->Add(Vector(500.0,  0.0, 0.0)); // Node 2 (relay)
        posAlloc->Add(Vector(750.0,  0.0, 0.0)); // Node 3 (malicious + sink)
        posAlloc->Add(Vector(1000.0, 0.0, 0.0)); // Node 4 (extra legitimate)
        mobilityAdhoc.SetPositionAllocator(posAlloc);
        mobilityAdhoc.SetMobilityModel("ns3::ConstantPositionMobilityModel");
        mobilityAdhoc.Install(cdevices);

        std::cout << "=== Mobility: Fixed line topology | spacing=250m | TxPower=18dBm ===" << std::endl;
    }

    // AODV routing 
    AodvHelper aodv;
    AodvHelper malicious_aodv;

    // Tell AODV the hop spacing so E(RTT) formula can compute PD correctly
    aodv.Set("HopDistanceMeters", DoubleValue(250.0));
    malicious_aodv.Set("HopDistanceMeters", DoubleValue(250.0));
    // Tunnel delay injected into RREP sending at wormhole endpoints
    malicious_aodv.Set("TunnelDelay", TimeValue(MilliSeconds(50)));
    // Pass pre-calibrated E(RTT/hop) from normal run 
    if (calibratedRTT > 0.0)
    {
        aodv.Set("CalibratedRTT",         DoubleValue(calibratedRTT));
        malicious_aodv.Set("CalibratedRTT", DoubleValue(calibratedRTT));
    }
    if (calibratedStddev > 0.0)
    {
        aodv.Set("CalibratedStddev",         DoubleValue(calibratedStddev));
        malicious_aodv.Set("CalibratedStddev", DoubleValue(calibratedStddev));
    }
    aodv.Set("AdaptiveMu",         BooleanValue(adaptiveMu));
    malicious_aodv.Set("AdaptiveMu", BooleanValue(adaptiveMu));
    aodv.Set("ConfidenceThreshold",         UintegerValue(confidenceThreshold));
    malicious_aodv.Set("ConfidenceThreshold", UintegerValue(confidenceThreshold));
    
    // Sets a timer inside Node 0's AODV that deletes the route every 8s,
    // forcing new RREQ→RREP exchanges to build the confidence score.
    aodv.Set("RediscoveryInterval", TimeValue(Seconds(8)));
    aodv.Set("RediscoveryDst",      Ipv4AddressValue(Ipv4Address("10.0.1.4")));
    // ExpectedHops=0 disables hop count check (wormhole appears as same hop
    // count in our topology since Node3 is the actual destination)
    aodv.Set("ExpectedHops", UintegerValue(0));
    
    malicious_aodv.Set("ActiveRouteTimeout", TimeValue(Seconds(8)));

    if (enableWormhole)
    {
        // Enable wormhole attack mode on malicious nodes
        // Tunnel IPs are fixed: Node1=192.168.1.1, Node3=192.168.1.2
        // WiFi  IPs are fixed: Node1=10.0.1.2,    Node3=10.0.1.4
        malicious_aodv.Set("EnableWrmAttack",        BooleanValue(true));
        malicious_aodv.Set("FirstEndOfWormTunnel",   Ipv4AddressValue("192.168.1.1"));
        malicious_aodv.Set("SecondEndOfWormTunnel",  Ipv4AddressValue("192.168.1.2"));
        malicious_aodv.Set("FirstEndWifiWormTunnel", Ipv4AddressValue("10.0.1.2"));
        malicious_aodv.Set("SecondEndWifiWormTunnel",Ipv4AddressValue("10.0.1.4"));
    }

    InternetStackHelper internet;
    internet.SetRoutingHelper(aodv);
    internet.Install(not_malicious);

    internet.SetRoutingHelper(malicious_aodv);
    internet.Install(malicious);

    //  IP addressing
    Ipv4AddressHelper ipv4;
    ipv4.SetBase("10.0.1.0", "255.255.255.0");
    Ipv4InterfaceContainer ifcont = ipv4.Assign(devices);

    if (enableWormhole)
    {
        ipv4.SetBase("192.168.1.0", "255.255.255.0");
        ipv4.Assign(wormholeDevices);
    }

    //  Print topology 
    std::cout << "=== Topology ===" << std::endl;
    for (int i = 0; i < nWifis; i++)
        std::cout << "Node " << i << "  WiFi IP: " << ifcont.GetAddress(i)
                  << (i==1||i==3 ? "  [MALICIOUS]" : "")
                  << (i==0 ? "  [SOURCE]" : "")
                  << (i==3 ? "  [SINK]"   : "")
                  << std::endl;
    std::cout << "Wormhole: " << (enableWormhole ? "ENABLED" : "DISABLED") << std::endl;
    
    //  TCP Application: Node 0 -> Node 3 
    uint16_t sinkPort = 9;
    Address sinkAddress(InetSocketAddress(ifcont.GetAddress(3), sinkPort));

    PacketSinkHelper packetSinkHelper("ns3::TcpSocketFactory",
                                      InetSocketAddress(Ipv4Address::GetAny(), sinkPort));
    ApplicationContainer sinkApps = packetSinkHelper.Install(cdevices.Get(3));
    sinkApps.Start(Seconds(0.0));
    sinkApps.Stop(Seconds(100.0));

    OnOffHelper onoff("ns3::TcpSocketFactory", sinkAddress);
    onoff.SetAttribute("PacketSize", UintegerValue(1040));
    onoff.SetAttribute("DataRate",   DataRateValue(DataRate(appDataRate)));
    onoff.SetAttribute("OnTime",     StringValue("ns3::ConstantRandomVariable[Constant=1]"));
    onoff.SetAttribute("OffTime",    StringValue("ns3::ConstantRandomVariable[Constant=0]"));

    ApplicationContainer srcApp = onoff.Install(cdevices.Get(0));
    srcApp.Start(Seconds(40.0));
    srcApp.Stop(Seconds(100.0));

    // Routing table snapshot 
    Ptr<OutputStreamWrapper> routingStream =
        Create<OutputStreamWrapper>("wormhole.routes", std::ios::out);
    aodv.PrintRoutingTableAllAt(Seconds(45), routingStream);
    malicious_aodv.PrintRoutingTableAllAt(Seconds(45), routingStream);

    //  Packet receive trace 
    Config::ConnectWithoutContext(
        "/NodeList/*/ApplicationList/*/$ns3::PacketSink/Rx",
        MakeCallback(&ReceivePacket));

    //  NetAnim 
    AnimationInterface anim("wormhole_anim.xml");
    anim.EnablePacketMetadata(true);

    //  FlowMonitor 
    FlowMonitorHelper flowmon;
    Ptr<FlowMonitor> monitor = flowmon.InstallAll();

    //  Run 
    std::cout << "\n[Simulation] Starting...\n" << std::endl;
    Simulator::Stop(Seconds(100.0));
    Simulator::Run();

    //  Close RTT log 
    if (g_rttLog.is_open())
        g_rttLog.close();

    //  Flow statistics 
    monitor->CheckForLostPackets();
    Ptr<Ipv4FlowClassifier> classifier =
        DynamicCast<Ipv4FlowClassifier>(flowmon.GetClassifier());
    std::map<FlowId, FlowMonitor::FlowStats> stats = monitor->GetFlowStats();

    // Write per-flow CSV for graphs
    std::string csvName = enableWormhole ? "flow_wormhole.csv" : "flow_normal.csv";
    std::ofstream flowLog(csvName);
    flowLog << "FlowId,Src,Dst,TxBytes,RxBytes,Throughput_Kbps,Goodput_Kbps,LostPackets,AvgDelay_ms" << std::endl;

    std::cout << "\n=== Flow Statistics ===" << std::endl;
    for (auto& i : stats)
    {
        Ipv4FlowClassifier::FiveTuple t = classifier->FindFlow(i.first);
        double duration   = i.second.timeLastRxPacket.GetSeconds()
                          - i.second.timeFirstTxPacket.GetSeconds();
        double throughput = (duration > 0 && i.second.txBytes > 0)
                          ? i.second.rxBytes * 8.0 / duration / 1024 : 0.0;
        double goodput    = (duration > 0 && i.second.rxBytes > 0)
                          ? i.second.rxBytes * 8.0 / duration / 1024 : 0.0;
        double delayMs    = (i.second.rxPackets > 0)
                          ? i.second.delaySum.GetMilliSeconds() / i.second.rxPackets : 0.0;

        std::cout << "Flow " << i.first
                  << " (" << t.sourceAddress << " -> " << t.destinationAddress << ")"
                  << "\n  Tx Bytes:   " << i.second.txBytes
                  << "\n  Rx Bytes:   " << i.second.rxBytes
                  << "\n  Throughput: " << throughput << " Kbps"
                  << "\n  Goodput:    " << goodput    << " Kbps"
                  << "\n  Avg Delay:  " << delayMs    << " ms"
                  << "\n  Lost:       " << i.second.lostPackets
                  << std::endl;

        flowLog << i.first << ","
                << t.sourceAddress << ","
                << t.destinationAddress << ","
                << i.second.txBytes << ","
                << i.second.rxBytes << ","
                << throughput << ","
                << goodput    << ","
                << i.second.lostPackets << ","
                << delayMs    << std::endl;
    }
    flowLog.close();

    //  Detection summary (AODV layer handles detection) 
    std::cout << "\n=== Wormhole Detection Result ===" << std::endl;
    std::cout << "Detection performed at AODV layer (per-hop RTT)." << std::endl;
    std::cout << "See rtt_aodv_node0.csv for Table 1 data." << std::endl;
    std::cout << "Check console above for [AODV] WORMHOLE DETECTED messages." << std::endl;

    //  Append to TwormholeDesc.txt 
    std::ofstream o1("TwormholeDesc.txt", std::ios_base::app);
    o1 << "=== Run: Wormhole " << (enableWormhole ? "ON" : "OFF") << " ===" << std::endl;
    for (auto& i : stats)
    {
        Ipv4FlowClassifier::FiveTuple t = classifier->FindFlow(i.first);
        double duration   = i.second.timeLastRxPacket.GetSeconds()
                          - i.second.timeFirstTxPacket.GetSeconds();
        double throughput = (duration > 0) ? i.second.txBytes * 8.0 / duration / 1024 : 0.0;
        double goodput    = (duration > 0) ? i.second.rxBytes * 8.0 / duration / 1024 : 0.0;
        o1 << "Flow " << i.first
           << " (" << t.sourceAddress << " -> " << t.destinationAddress << ")"
           << "  Throughput=" << throughput << "Kbps"
           << "  Goodput="    << goodput    << "Kbps"
           << "  Lost="       << i.second.lostPackets << std::endl;
    }
    o1 << "Detection: AODV-layer per-hop RTT  (adaptive: mean+" << 2.0
       << "*stddev, win=" << 10 << ")  see rtt_aodv_node0.csv\n" << std::endl;

    monitor->SerializeToXmlFile("lab-4.flowmon", true, true);

#pragma GCC diagnostic pop

    Simulator::Destroy();
}

int
main(int argc, char* argv[])
{
    wormhole(argc, argv);
    return 0;
}

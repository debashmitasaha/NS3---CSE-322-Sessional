/*
 * CSE 322 — Wireless 802.15.4 Mobile Wormhole Detection
 * Student ID: 98 (98%8=2 → 802.15.4 mobile)
 *
 * RTT-based wormhole detection over IEEE 802.15.4 / 6LoWPAN network.
 * Uses UDP ping RTT measurement at application layer (same principle as
 * Agrawal & Mishra 2014, adapted for 802.15.4 which has no AODV).
 *
 * Topology (N nodes, 2 malicious):
 *   Node 0 (source) ... Node 1 (malicious) ... nodes ... Node N-1 (sink/malicious)
 *   Wormhole: P2P tunnel between Node 1 and Node N-1
 *
 * Detection:
 *   Node 0 sends UDP probe packets periodically.
 *   RTT = time from send to echo reply.
 *   If |A(RTT) - E(RTT)| > mu → wormhole detected.
 *   Three modifications: adaptive mu, confidence score, congestion filter.
 *
 * Parameters (all configurable via command line):
 *   --nNodes          number of nodes (default 20)
 *   --nFlows          number of UDP flows (default 10)
 *   --pktPerSec       packets per second per flow (default 100)
 *   --speed           node speed m/s (default 5)
 *   --enableWormhole  enable wormhole tunnel (default true)
 *   --simTime         simulation time seconds (default 60)
 *   --adaptiveMu      use adaptive threshold (default false)
 *   --confidenceThreshold  violations before detection (default 3)
 *   --outputPrefix    prefix for output CSV files (default "wpan")
 */

#include "ns3/core-module.h"
#include "ns3/network-module.h"
#include "ns3/internet-module.h"
#include "ns3/mobility-module.h"
#include "ns3/lr-wpan-module.h"
#include "ns3/sixlowpan-module.h"
#include "ns3/applications-module.h"
#include "ns3/flow-monitor-module.h"
#include "ns3/point-to-point-module.h"
#include "ns3/energy-module.h"

#include <fstream>
#include <deque>
#include <cmath>
#include <map>
#include <iomanip>

using namespace ns3;
using namespace ns3::energy;
using namespace ns3::energy;

NS_LOG_COMPONENT_DEFINE("Wormhole154");

// ── Global RTT detection state ────────────────────────────────────────
static std::ofstream  g_rttLog;
static std::ofstream  g_metricsLog;
static std::deque<double> g_rttWindow;
static double         g_calibratedRTT    = 0.0;
static double         g_calibratedStddev = 0.0;
static bool           g_adaptiveMu       = false;
static int            g_confidenceScore  = 0;
static int            g_confidenceThreshold = 3;
static bool           g_wormholeDetected = false;
static double         g_wormK            = 2.0;
static int            g_wormWindow       = 10;
static std::map<uint32_t, Time> g_probeSendTime; // seqNo → send time
static uint32_t       g_probeSeq         = 0;
static std::string    g_outputPrefix     = "wpan";
static bool           g_enableWormhole   = true;

//  UDP Probe packet structure 
struct ProbePayload {
    uint32_t seqNo;
    uint8_t  isReply;  // 0=probe, 1=echo reply
    double   sendTimeMs; //when probe is created
};

// ── Probe sender callback ─────────────────────────────────────────────
void SendProbe(Ptr<Socket> socket, Ipv6Address dest, uint32_t* seqPtr)
{
    ProbePayload payload;
    payload.seqNo      = (*seqPtr)++;
    payload.isReply    = 0;
    payload.sendTimeMs = Simulator::Now().GetMilliSeconds();

    g_probeSendTime[payload.seqNo] = Simulator::Now();

    Ptr<Packet> pkt = Create<Packet>(reinterpret_cast<uint8_t*>(&payload),
                                     sizeof(ProbePayload));
    socket->SendTo(pkt, 0, Inet6SocketAddress(dest, 9999));
}

// ── Echo server callback (sink replies immediately) ───────────────────
void EchoServer(Ptr<Socket> socket)
{
    Ptr<Packet> pkt;
    Address from;
    while ((pkt = socket->RecvFrom(from)))
    {
        ProbePayload payload;
        pkt->CopyData(reinterpret_cast<uint8_t*>(&payload), sizeof(ProbePayload));
        if (payload.isReply == 0)
        {
            // Send echo reply back
            payload.isReply = 1;
            Ptr<Packet> reply = Create<Packet>(reinterpret_cast<uint8_t*>(&payload),
                                               sizeof(ProbePayload));
            socket->SendTo(reply, 0, from);
        }
    }
}

// ── RTT Detection at source ───────────────────────────────────────────
void ProcessReply(Ptr<Socket> socket)
{
    Ptr<Packet> pkt;
    Address from;
    while ((pkt = socket->RecvFrom(from)))
    {
        ProbePayload payload;
        pkt->CopyData(reinterpret_cast<uint8_t*>(&payload), sizeof(ProbePayload));
        if (payload.isReply != 1) continue;

        auto it = g_probeSendTime.find(payload.seqNo);
        if (it == g_probeSendTime.end()) continue;

        double rttMs = (Simulator::Now() - it->second).GetMilliSeconds();
        g_probeSendTime.erase(it);

        double simTime = Simulator::Now().GetSeconds();

        // ── Sliding window ────────────────────────────────────────────
        g_rttWindow.push_back(rttMs);
        if ((int)g_rttWindow.size() > g_wormWindow)
            g_rttWindow.pop_front();

        double mean = 0.0;
        for (double v : g_rttWindow) mean += v;
        mean /= g_rttWindow.size();

        double variance = 0.0;
        for (double v : g_rttWindow)
            variance += (v - mean) * (v - mean);
        variance /= g_rttWindow.size();
        double rttStd = std::sqrt(variance);

        // ── E(RTT): use calibrated or rolling mean ────────────────────
        bool calibrating = false;
        double eRtt;
        if (g_calibratedRTT > 0.0)
            eRtt = g_calibratedRTT;
        else {
            calibrating = ((int)g_rttWindow.size() <= 2);
            eRtt = mean;
        }

        // ── Adaptive mu (Proposed Modification 1) ────────────────────
        double effectiveStd = (g_calibratedStddev > 0.0) ? g_calibratedStddev : rttStd;
        double mu;
        if (g_adaptiveMu) {
            mu = g_wormK * effectiveStd;
            double floor = 0.01 * eRtt;
            if (mu < floor) mu = floor;
        } else {
            mu = 2.5;
        }

        double diff = std::abs(rttMs - eRtt);

        // ── Congestion filter (Proposed Modification 3) ───────────────
        // Local variance window (last 5 samples)
        int wSz = std::min((int)g_rttWindow.size(), 5);
        double lMean = 0.0;
        auto it2 = g_rttWindow.end();
        for (int i = 0; i < wSz; i++) { --it2; lMean += *it2; }
        lMean /= wSz;
        double lVar = 0.0;
        it2 = g_rttWindow.end();
        for (int i = 0; i < wSz; i++) { --it2; lVar += (*it2-lMean)*(*it2-lMean); }
        lVar /= wSz;
        double localStd = std::sqrt(lVar);
        bool likelyCongestion = (diff > mu && localStd > 1.5 * eRtt);

        // ── Confidence Score (Proposed Modification 2) ────────────────
        std::string reason = "normal";
        if (!calibrating) {
            if (diff > mu && !likelyCongestion) {
                g_confidenceScore++;
                reason = "rtt_anomaly";
            } else if (likelyCongestion) {
                reason = "congestion";
            } else {
                g_confidenceScore = std::max(0, g_confidenceScore - 1);
            }
        } else {
            reason = "calibrating";
        }

        bool detected = !g_wormholeDetected &&
                        (g_confidenceScore >= g_confidenceThreshold);
        if (detected) {
            g_wormholeDetected = true;
            reason = "YES_WORMHOLE";
            std::cout << "\n[154] !!! WORMHOLE DETECTED at t=" << simTime
                      << "s  RTT=" << rttMs << "ms"
                      << "  E(RTT)=" << eRtt << "ms"
                      << "  |A-E|=" << diff << "ms"
                      << "  mu=" << mu << "ms"
                      << "  score=" << g_confidenceScore << "\n" << std::endl;
        }

        // ── Log to CSV ────────────────────────────────────────────────
        if (g_rttLog.is_open()) {
            g_rttLog << simTime << "," << rttMs << "," << eRtt << ","
                     << rttStd << "," << localStd << "," << mu << ","
                     << diff << "," << g_confidenceScore << ","
                     << g_confidenceThreshold << "," << reason << "\n";
        }

        std::cout << "[154] t=" << std::fixed << std::setprecision(2) << simTime
                  << "  RTT=" << rttMs << "ms"
                  << "  E=" << eRtt << "ms"
                  << "  mu(" << (g_adaptiveMu?"adaptive":"fixed") << ")=" << mu << "ms"
                  << "  |A-E|=" << diff << "ms"
                  << "  score=" << g_confidenceScore << "/" << g_confidenceThreshold
                  << "  [" << reason << "]" << std::endl;
    }
}

// ── Main ──────────────────────────────────────────────────────────────
int main(int argc, char* argv[])
{
    // Parameters
    uint32_t nNodes           = 20;
    uint32_t nFlows           = 10;
    uint32_t pktPerSec        = 100;
    double   speed            = 5.0;
    double   simTime          = 60.0;
    bool     enableMobility   = true;
    double   coverageSide     = 200.0;
    bool     enableWormhole   = true;
    bool     adaptiveMu       = false;
    uint32_t confThreshold    = 3;
    double   calibratedRTT    = 0.0;
    double   calibratedStddev = 0.0;
    std::string outputPrefix  = "wpan";

    CommandLine cmd;
    cmd.AddValue("nNodes",            "Number of nodes",            nNodes);
    cmd.AddValue("nFlows",            "Number of UDP data flows",   nFlows);
    cmd.AddValue("pktPerSec",         "Packets per second per flow",pktPerSec);
    cmd.AddValue("speed",             "Node speed m/s",             speed);
    cmd.AddValue("simTime",           "Simulation time s",          simTime);
    cmd.AddValue("mobility",          "true=RandomWaypoint, false=static nodes", enableMobility);
    cmd.AddValue("coverageSide",      "Square side length (meters)", coverageSide);
    cmd.AddValue("enableWormhole",    "Enable wormhole tunnel",      enableWormhole);
    cmd.AddValue("adaptiveMu",        "Use adaptive mu",             adaptiveMu);
    cmd.AddValue("confidenceThreshold","Score threshold",            confThreshold);
    cmd.AddValue("calibratedRTT",     "E(RTT) from normal run ms",  calibratedRTT);
    cmd.AddValue("calibratedStddev",  "RTT stddev from normal run", calibratedStddev);
    cmd.AddValue("outputPrefix",      "Output file prefix",         outputPrefix);
    cmd.Parse(argc, argv);

    // Apply globals
    g_adaptiveMu          = adaptiveMu;
    g_confidenceThreshold = (int)confThreshold;
    g_calibratedRTT       = calibratedRTT;
    g_calibratedStddev    = calibratedStddev;
    g_outputPrefix        = outputPrefix;
    g_enableWormhole      = enableWormhole;

    if (nNodes < 4) nNodes = 4;  // need at least source, 2 malicious, sink

    std::cout << "=== 802.15.4 Wormhole Simulation ===" << std::endl;
    std::cout << "Nodes=" << nNodes << " Flows=" << nFlows
              << " PktPerSec=" << pktPerSec << " Speed=" << speed << "m/s"
              << " Mobility=" << (enableMobility ? "ON" : "OFF")
              << " Area=" << coverageSide << "x" << coverageSide << "m"
              << " Wormhole=" << (enableWormhole?"ON":"OFF") << std::endl;

    // ── Nodes ─────────────────────────────────────────────────────────
    NodeContainer nodes;
    nodes.Create(nNodes);

    // Node 0 = source, Node 1 = malicious end 1,
    // Node nNodes-1 = sink/malicious end 2
    NodeContainer malicious;
    malicious.Add(nodes.Get(1));
    malicious.Add(nodes.Get(nNodes - 1));

    // ── Mobility / placement ───────────────────────────────────────────
    MobilityHelper mobilityHelper;
    ObjectFactory posFactory;
    posFactory.SetTypeId("ns3::RandomRectanglePositionAllocator");
    posFactory.Set("X", StringValue("ns3::UniformRandomVariable[Min=0.0|Max=" + std::to_string(coverageSide) + "]"));
    posFactory.Set("Y", StringValue("ns3::UniformRandomVariable[Min=0.0|Max=" + std::to_string(coverageSide) + "]"));
    Ptr<PositionAllocator> posAlloc = posFactory.Create()->GetObject<PositionAllocator>();

    mobilityHelper.SetPositionAllocator(posAlloc);
    if (enableMobility)
    {
        mobilityHelper.SetMobilityModel(
            "ns3::RandomWaypointMobilityModel",
            "Speed",  StringValue("ns3::ConstantRandomVariable[Constant=" + std::to_string(speed) + "]"),
            "Pause",  StringValue("ns3::ConstantRandomVariable[Constant=2.0]"),
            "PositionAllocator", PointerValue(posAlloc));
    }
    else
    {
        mobilityHelper.SetMobilityModel("ns3::ConstantPositionMobilityModel");
    }
    mobilityHelper.Install(nodes);

    // ── 802.15.4 Physical Layer ───────────────────────────────────────
    LrWpanHelper lrWpan;
    lrWpan.SetPropagationDelayModel("ns3::ConstantSpeedPropagationDelayModel");
    lrWpan.AddPropagationLossModel("ns3::LogDistancePropagationLossModel");
    NetDeviceContainer lrDevices = lrWpan.Install(nodes);
    lrWpan.CreateAssociatedPan(lrDevices, 0);  // PAN ID = 0

    // ── Energy Model ──────────────────────────────────────────────────
    BasicEnergySourceHelper energySrcHelper;
    energySrcHelper.Set("BasicEnergySourceInitialEnergyJ", DoubleValue(100.0));
    EnergySourceContainer energySources = energySrcHelper.Install(nodes);
    DeviceEnergyModelContainer deviceEnergyModels;
    // Attach a device energy model per node; without this, BasicEnergySource
    // has no load and energy usage stays near zero.
    const double lrWpanIdleCurrentA = 0.0174; // ~17.4 mA
    for (uint32_t i = 0; i < nodes.GetN(); ++i)
    {
        Ptr<EnergySource> source = energySources.Get(i);
        Ptr<SimpleDeviceEnergyModel> devModel = CreateObject<SimpleDeviceEnergyModel>();
        devModel->SetNode(nodes.Get(i));
        devModel->SetEnergySource(source);
        devModel->SetCurrentA(lrWpanIdleCurrentA);
        source->AppendDeviceEnergyModel(devModel);
        deviceEnergyModels.Add(devModel);
    }

    // ── 6LoWPAN Adaptation Layer ──────────────────────────────────────
    SixLowPanHelper sixlowpan;
    NetDeviceContainer sixDevices = sixlowpan.Install(lrDevices);

    // ── IPv6 Internet Stack ───────────────────────────────────────────
    InternetStackHelper internetv6;
    internetv6.SetIpv4StackInstall(false);  // 802.15.4 uses IPv6 only
    internetv6.Install(nodes);

    // ── IPv6 Addressing ───────────────────────────────────────────────
    Ipv6AddressHelper ipv6;
    ipv6.SetBase(Ipv6Address("2001:1::"), Ipv6Prefix(64));
    Ipv6InterfaceContainer ipv6Ifaces = ipv6.Assign(sixDevices);
    ipv6Ifaces.SetForwarding(0, true);
    ipv6Ifaces.SetDefaultRouteInAllNodes(0);

    // ── Wormhole P2P Tunnel ───────────────────────────────────────────
    NetDeviceContainer tunnelDevices;
    Ipv6InterfaceContainer tunnelIfaces;
    if (enableWormhole)
    {
        PointToPointHelper p2p;
        p2p.SetDeviceAttribute("DataRate", StringValue("1Gbps"));
        p2p.SetChannelAttribute("Delay",   StringValue("50ms"));
        tunnelDevices = p2p.Install(malicious);

        // Assign tunnel IPv6 addresses
        Ipv6AddressHelper ipv6tunnel;
        ipv6tunnel.SetBase(Ipv6Address("2001:2::"), Ipv6Prefix(64));

        // Need to use Ipv6 on point-to-point — add interfaces manually
        // The tunnel creates an additional interface on malicious nodes
        std::cout << "[Setup] Wormhole P2P tunnel installed between Node 1 and Node "
                  << nNodes-1 << std::endl;
    }

    // ── RTT Probe: Source (Node 0) sends UDP probes to Sink (Node N-1) ─
    // Open RTT log CSV
    std::string rttFile = outputPrefix + "_rtt_node0.csv";
    g_rttLog.open(rttFile);
    g_rttLog << "SimTime_s,RTT_ms,E_RTT_ms,RTT_Std_ms,LocalStd_ms,"
             << "Mu_ms,Diff_ms,ConfidenceScore,Threshold,Detected\n";

    // Source socket (Node 0) — sends probes + receives replies
    Ptr<Socket> srcSocket = Socket::CreateSocket(nodes.Get(0),
                                                  UdpSocketFactory::GetTypeId());
    srcSocket->Bind(Inet6SocketAddress(Ipv6Address::GetAny(), 9998));
    srcSocket->SetRecvCallback(MakeCallback(&ProcessReply));

    // Sink socket (Node N-1) — receives probes + echoes back
    Ptr<Socket> sinkSocket = Socket::CreateSocket(nodes.Get(nNodes-1),
                                                   UdpSocketFactory::GetTypeId());
    sinkSocket->Bind(Inet6SocketAddress(Ipv6Address::GetAny(), 9999));
    sinkSocket->SetRecvCallback(MakeCallback(&EchoServer));

    // Schedule probe sends every 8 seconds starting at t=10s
    Ipv6Address sinkAddr = ipv6Ifaces.GetAddress(nNodes-1, 1);
    uint32_t* seqPtr = new uint32_t(0);
    for (double t = 10.0; t < simTime - 2.0; t += 8.0)
        Simulator::Schedule(Seconds(t), &SendProbe, srcSocket, sinkAddr, seqPtr);

    // ── UDP Data Flows (for throughput/delay/PDR metrics) ─────────────
    uint16_t port = 5000;
    uint32_t nActualFlows = std::min(nFlows, nNodes - 1u);

    ApplicationContainer sinkApps, srcApps;
    for (uint32_t i = 0; i < nActualFlows; i++)
    {
        uint32_t dstIdx = (i % (nNodes - 1)) + 1;
        Ipv6Address dstAddr = ipv6Ifaces.GetAddress(dstIdx, 1);

        // Sink
        PacketSinkHelper sinkHelper("ns3::UdpSocketFactory",
                                     Inet6SocketAddress(Ipv6Address::GetAny(), port + i));
        sinkApps.Add(sinkHelper.Install(nodes.Get(dstIdx)));

        // Source
        OnOffHelper onoff("ns3::UdpSocketFactory",
                          Inet6SocketAddress(dstAddr, port + i));
        onoff.SetAttribute("PacketSize",  UintegerValue(128));
        onoff.SetAttribute("DataRate",
            DataRateValue(DataRate(std::to_string((int)(128*8*pktPerSec)) + "bps")));
        onoff.SetAttribute("OnTime",  StringValue("ns3::ConstantRandomVariable[Constant=1]"));
        onoff.SetAttribute("OffTime", StringValue("ns3::ConstantRandomVariable[Constant=0]"));
        srcApps.Add(onoff.Install(nodes.Get(0)));
    }
    sinkApps.Start(Seconds(5.0));  sinkApps.Stop(Seconds(simTime));
    srcApps.Start(Seconds(6.0));   srcApps.Stop(Seconds(simTime));

    // ── Flow Monitor ──────────────────────────────────────────────────
    FlowMonitorHelper flowmon;
    Ptr<FlowMonitor> monitor = flowmon.InstallAll();

    // ── Run ───────────────────────────────────────────────────────────
    Simulator::Stop(Seconds(simTime));
    Simulator::Run();

    // ── Collect Metrics ───────────────────────────────────────────────
    monitor->CheckForLostPackets();
    Ptr<Ipv4FlowClassifier> classifier =
        DynamicCast<Ipv4FlowClassifier>(flowmon.GetClassifier());

    // Since we use IPv6, use raw stats from FlowMonitor
    std::map<FlowId, FlowMonitor::FlowStats> stats = monitor->GetFlowStats();

    double totalTx = 0, totalRx = 0, totalDelay = 0, totalDrop = 0;
    int flowCount = 0;
    for (auto& fs : stats)
    {
        totalTx    += fs.second.txPackets;
        totalRx    += fs.second.rxPackets;
        totalDelay += fs.second.delaySum.GetMilliSeconds();
        totalDrop  += fs.second.lostPackets;
        flowCount++;
    }

    double throughput = (totalRx * 128 * 8) / (simTime * 1000.0); // Kbps
    double pdr        = totalTx > 0 ? (totalRx / totalTx) * 100.0 : 0;
    double pdropt     = totalTx > 0 ? (totalDrop / totalTx) * 100.0 : 0;
    double avgDelay   = (totalRx > 0) ? totalDelay / totalRx : 0;

    // Energy consumption
    double totalEnergy = 0.0;
    for (uint32_t i = 0; i < energySources.GetN(); i++)
    {
        Ptr<BasicEnergySource> src = DynamicCast<BasicEnergySource>(energySources.Get(i));
        if (src)
            totalEnergy += 100.0 - src->GetRemainingEnergy();
    }

    // ── Print Results ─────────────────────────────────────────────────
    std::cout << "\n=== 802.15.4 Simulation Results ===" << std::endl;
    std::cout << "Nodes=" << nNodes << " Flows=" << nActualFlows
              << " PktPerSec=" << pktPerSec << " Speed=" << speed << "m/s" << std::endl;
    std::cout << "Throughput   : " << throughput << " Kbps" << std::endl;
    std::cout << "Avg Delay    : " << avgDelay   << " ms"   << std::endl;
    std::cout << "PDR          : " << pdr        << " %"    << std::endl;
    std::cout << "Packet Drop  : " << pdropt     << " %"    << std::endl;
    std::cout << "Energy Used  : " << totalEnergy << " J"   << std::endl;
    std::cout << "Wormhole     : " << (g_wormholeDetected ? "DETECTED" : "not detected") << std::endl;

    // ── Write Metrics CSV ─────────────────────────────────────────────
    std::string metricsFile = outputPrefix + "_metrics.csv";
    std::ofstream mf(metricsFile, std::ios::app);
    // Write header if file is new
    if (mf.tellp() == 0)
        mf << "nNodes,nFlows,pktPerSec,speed,wormhole,throughput_kbps,"
           << "avgDelay_ms,PDR_pct,dropRate_pct,energy_J,detected\n";
    mf << nNodes << "," << nActualFlows << "," << pktPerSec << ","
       << speed  << "," << (enableWormhole?"yes":"no") << ","
       << throughput << "," << avgDelay << "," << pdr << ","
       << pdropt << "," << totalEnergy << ","
       << (g_wormholeDetected?"yes":"no") << "\n";
    mf.close();

    if (g_rttLog.is_open()) g_rttLog.close();
    delete seqPtr;
    Simulator::Destroy();
    return 0;
}

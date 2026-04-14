#include <a_samp>
#include <zcmd>

// ================= CONFIG =================
#define KSRTC_X 1154.7
#define KSRTC_Y -1750.0
#define KSRTC_Z 13.5

#define DEPOT_X 1154.7
#define DEPOT_Y -1750.0
#define DEPOT_Z 13.5

#define MAX_BUSES 3

// ================= DATA =================
new PlayerBus[MAX_PLAYERS];
new CurrentStop[MAX_PLAYERS];
new RouteStarted[MAX_PLAYERS];
new PlayerOldSkin[MAX_PLAYERS];
new PassengerCount[MAX_PLAYERS];

new GarageBuses[MAX_BUSES];
new Float:GaragePos[MAX_BUSES][4] = {
    {1145.0, -1750.0, 13.5, 90.0},
    {1145.0, -1755.0, 13.5, 90.0},
    {1145.0, -1760.0, 13.5, 90.0}
};

// ================= BUS STOPS =================
new Float:BusStops[][3] = {
    {1270.5, -1844.0, 13.3},   // 1
    {1098.2, -1408.5, 13.5},   // 2
    {1041.8, 951.5, 4.27},     // 3
    {2156.5, -1134.2, 25.5},   // 4
    {2300.0, -1200.0, 25.5}    // 5
};

// ================= FARES =================
new StopFare[] = {80,120,150,200,250};

// ================= INIT =================
public OnFilterScriptInit()
{
    print("KSRTC FINAL MANUAL SYSTEM LOADED");

    // Stand label
    Create3DTextLabel("KSRTC Stand\nUse /ksrtc",
    -1, KSRTC_X, KSRTC_Y, KSRTC_Z+1, 20.0, 0);

    // Garage buses
    for(new i=0;i<MAX_BUSES;i++)
    {
        GarageBuses[i] = CreateVehicle(431,
        GaragePos[i][0],
        GaragePos[i][1],
        GaragePos[i][2],
        GaragePos[i][3],
        -1,-1,0);
    }

    return 1;
}

// ================= START DUTY =================
CMD:ksrtc(playerid)
{
    if(RouteStarted[playerid])
        return SendClientMessage(playerid, -1, "Already on duty!");

    new found = -1;
    for(new i=0;i<MAX_BUSES;i++)
    {
        if(IsPlayerInRangeOfPoint(playerid, 5.0,
        GaragePos[i][0], GaragePos[i][1], GaragePos[i][2]))
        {
            found = i;
            break;
        }
    }

    if(found == -1)
        return SendClientMessage(playerid, -1, "Go to garage!");

    PlayerOldSkin[playerid] = GetPlayerSkin(playerid);
    SetPlayerSkin(playerid, 255); // uniform

    PlayerBus[playerid] = GarageBuses[found];
    PutPlayerInVehicle(playerid, PlayerBus[playerid], 0);

    CurrentStop[playerid] = 0;
    PassengerCount[playerid] = 0;
    RouteStarted[playerid] = 1;

    SetPlayerCheckpoint(playerid,
    BusStops[0][0],
    BusStops[0][1],
    BusStops[0][2], 5.0);

    SendClientMessage(playerid, -1, "Go to Stop 1");

    return 1;
}

// ================= STOP PROCESS =================
forward ProcessStop(playerid);
public ProcessStop(playerid)
{
    new passengers = random(5) + 1;
    PassengerCount[playerid] += passengers;

    new fare = StopFare[CurrentStop[playerid]];
    new money = passengers * fare;

    GivePlayerMoney(playerid, money);

    new msg[128];
    format(msg, sizeof(msg),
    "?? Stop %d | %d passengers | Earned ?%d",
    CurrentStop[playerid]+1, passengers, money);

    SendClientMessage(playerid, -1, msg);

    PlayerPlaySound(playerid, 1137, 0,0,0);

    CurrentStop[playerid]++;

    // NEXT OR DEPOT
    if(CurrentStop[playerid] >= sizeof(BusStops))
    {
        SendClientMessage(playerid, -1, "Return to Depot!");

        SetPlayerCheckpoint(playerid,
        DEPOT_X, DEPOT_Y, DEPOT_Z, 5.0);
    }
    else
    {
        SetPlayerCheckpoint(playerid,
        BusStops[CurrentStop[playerid]][0],
        BusStops[CurrentStop[playerid]][1],
        BusStops[CurrentStop[playerid]][2], 5.0);
    }

    return 1;
}

// ================= CHECKPOINT =================
public OnPlayerEnterCheckpoint(playerid)
{
    if(!RouteStarted[playerid]) return 1;

    DisablePlayerCheckpoint(playerid);

    // FINAL DEPOT
    if(CurrentStop[playerid] >= sizeof(BusStops))
    {
        SendClientMessage(playerid, -1, "?? Duty Completed!");
        GivePlayerMoney(playerid, 5000);

        RouteStarted[playerid] = 0;
        SetPlayerSkin(playerid, PlayerOldSkin[playerid]);

        return 1;
    }

    SendClientMessage(playerid, -1, "Passengers boarding...");

    // WAIT 3 seconds
    SetTimerEx("ProcessStop", 3000, false, "i", playerid);

    return 1;
}

// ================= OFF DUTY =================
CMD:offduty(playerid)
{
    if(!RouteStarted[playerid])
        return SendClientMessage(playerid, -1, "Not in duty!");

    DisablePlayerCheckpoint(playerid);
    RemovePlayerFromVehicle(playerid);

    SetPlayerSkin(playerid, PlayerOldSkin[playerid]);

    RouteStarted[playerid] = 0;

    SendClientMessage(playerid, -1, "Off Duty!");

    return 1;
}

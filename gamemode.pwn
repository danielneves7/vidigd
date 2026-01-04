#define CEF_MAX_EVENT_NAME_LENGTH 64
#define CEF_MAX_EVENT_CALLBACK_LENGTH 72
#define CEF_MAX_EVENT_DATA_LENGTH 4096

#include <a_samp>
#include <Pawn.RakNet>
#include <SAMPMobileCef>

// ================= CONFIG =================
#define CEF_PACKET_ID 252
#define CAR_DISTANCE 4.0

// ================= VARIÁVEIS =================
new bool:Logado[MAX_PLAYERS];
new bool:CefCriado[MAX_PLAYERS];

main()
{
    print("LOGIN CEF - Central RP");
}

// ================= FUNÇÕES AUXILIARES =================
// Parser JSON simples para extrair valores
stock GetJsonValue(const json[], const key[], output[], maxlen)
{
    new keySearch[64], start, end;
    format(keySearch, sizeof(keySearch), "\"%s\":\"", key);
    
    start = strfind(json, keySearch, true);
    if (start == -1) return 0;
    
    start += strlen(keySearch);
    end = strfind(json, "\"", true, start);
    if (end == -1) return 0;
    
    strmid(output, json, start, end, maxlen);
    return 1;
}

// ================= GAMEMODE =================
public OnGameModeInit()
{
    CefSetPacketId(CEF_PACKET_ID);
    
    // Registra callbacks para eventos do CEF
    CefRegisterEventCallback("onLogin", "OnPlayerCefLogin");
    CefRegisterEventCallback("onRegister", "OnPlayerCefRegister");
    
    // SPAWN EM LOS SANTOS
    AddPlayerClass(
        1,
        1958.3783, -1714.7264, 10.0,
        90.0,
        0, 0, 0, 0, 0, 0
    );
    
    return 1;
}

// ================= PLAYER =================
public OnPlayerConnect(playerid)
{
    Logado[playerid] = false;
    CefCriado[playerid] = false;
    return 1;
}

public OnPlayerDisconnect(playerid, reason)
{
    if (CefCriado[playerid])
        CefDestroyBrowser(playerid);
    
    Logado[playerid] = false;
    CefCriado[playerid] = false;
    return 1;
}

// ================= SPAWN =================
public OnPlayerSpawn(playerid)
{
    if (!Logado[playerid])
    {
        TogglePlayerControllable(playerid, false);
        
        // Abre o CEF de login
        if (CefIsPlayerHasLibrary(playerid))
        {
            if (!CefCriado[playerid])
            {
                CefInitBrowser(playerid, "https://danielneves7.github.io/login-centralrp/");
                CefCriado[playerid] = true;
            }
            else
            {
                CefSetBrowserUrl(playerid, "https://danielneves7.github.io/login-centralrp/");
            }
            CefShowBrowser(playerid);
            CefChangeBrowserFocus(playerid, true);
        }
        else
        {
            SendClientMessage(playerid, -1, "[CEF] Seu cliente não suporta CEF. Atualize o launcher.");
            Kick(playerid);
        }
        return 1;
    }
    
    TogglePlayerControllable(playerid, true);
    return 1;
}

// ================= CEF CALLBACKS =================
public OnCefBrowserInit(playerid, is_init, error_code)
{
    if (!is_init)
    {
        SendClientMessage(playerid, -1, "[CEF] Erro ao carregar tela de login.");
        return 1;
    }
    
    SendClientMessage(playerid, -1, "[CEF] Tela de login carregada.");
    return 1;
}

// Callback quando jogador tenta fazer login via CEF
forward OnPlayerCefLogin(playerid, params[]);
public OnPlayerCefLogin(playerid, params[])
{
    new username[32], password[64];
    
    if (!GetJsonValue(params, "username", username, sizeof(username)))
    {
        SendClientMessage(playerid, 0xFF0000FF, "[LOGIN] Erro ao processar dados.");
        return 1;
    }
    
    GetJsonValue(params, "password", password, sizeof(password));
    
    // Aqui você pode adicionar verificação no banco de dados
    if (strlen(username) > 0 && strlen(password) > 0)
    {
        Logado[playerid] = true;
        
        // Envia sucesso para o CEF
        new response[128];
        format(response, sizeof(response), "{\"success\":true,\"message\":\"Bem-vindo, %s!\"}", username);
        CefSendEvent(playerid, "loginResponse", response);
        
        // Esconde o CEF e libera o jogador
        CefHideBrowser(playerid);
        CefChangeBrowserFocus(playerid, false);
        TogglePlayerControllable(playerid, true);
        
        new msg[128];
        format(msg, sizeof(msg), "[LOGIN] Bem-vindo ao servidor, %s!", username);
        SendClientMessage(playerid, 0x00FF00FF, msg);
    }
    else
    {
        new response[128];
        format(response, sizeof(response), "{\"success\":false,\"message\":\"Preencha todos os campos!\"}");
        CefSendEvent(playerid, "loginResponse", response);
    }
    
    return 1;
}

// Callback quando jogador tenta registrar via CEF
forward OnPlayerCefRegister(playerid, params[]);
public OnPlayerCefRegister(playerid, params[])
{
    new username[32], password[64];
    
    if (!GetJsonValue(params, "username", username, sizeof(username)))
    {
        SendClientMessage(playerid, 0xFF0000FF, "[REGISTRO] Erro ao processar dados.");
        return 1;
    }
    
    GetJsonValue(params, "password", password, sizeof(password));
    
    // Aqui você pode adicionar registro no banco de dados
    if (strlen(username) > 0 && strlen(password) > 0)
    {
        Logado[playerid] = true;
        
        // Envia sucesso para o CEF
        new response[128];
        format(response, sizeof(response), "{\"success\":true,\"message\":\"Conta criada! Bem-vindo, %s!\"}", username);
        CefSendEvent(playerid, "registerResponse", response);
        
        // Esconde o CEF e libera o jogador
        CefHideBrowser(playerid);
        CefChangeBrowserFocus(playerid, false);
        TogglePlayerControllable(playerid, true);
        
        new msg[128];
        format(msg, sizeof(msg), "[REGISTRO] Conta criada com sucesso! Bem-vindo, %s!", username);
        SendClientMessage(playerid, 0x00FF00FF, msg);
    }
    else
    {
        new response[128];
        format(response, sizeof(response), "{\"success\":false,\"message\":\"Preencha todos os campos!\"}");
        CefSendEvent(playerid, "registerResponse", response);
    }
    
    return 1;
}

// ================= COMANDOS =================
public OnPlayerCommandText(playerid, cmdtext[])
{
    // ---------- /car ----------
    if (!strcmp(cmdtext, "/car", true, 4))
    {
        if (!Logado[playerid])
            return SendClientMessage(playerid, -1, "[CAR] Faça login primeiro.");
        
        if (strlen(cmdtext) < 6)
            return SendClientMessage(playerid, -1, "Uso: /car <id>");
        
        new carid = strval(cmdtext[5]);
        if (carid < 400 || carid > 611)
            return SendClientMessage(playerid, -1, "[CAR] ID inválido (400 a 611).");
        
        new Float:x, Float:y, Float:z, Float:a;
        GetPlayerPos(playerid, x, y, z);
        GetPlayerFacingAngle(playerid, a);
        
        x += floatsin(-a, degrees) * CAR_DISTANCE;
        y += floatcos(-a, degrees) * CAR_DISTANCE;
        
        new vehicleid = CreateVehicle(
            carid,
            x, y, z,
            a,
            -1, -1,
            -1
        );
        
        PutPlayerInVehicle(playerid, vehicleid, 0);
        SendClientMessage(playerid, -1, "[CAR] Veículo criado com sucesso!");
        return 1;
    }
    
    return 0;
}

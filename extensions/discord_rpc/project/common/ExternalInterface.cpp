#ifndef STATIC_LINK
#define IMPLEMENT_API
#endif

#if defined(HX_WINDOWS) || defined(HX_MACOS) || defined(HX_LINUX)
#define NEKO_COMPATIBLE
#endif

#include <hx/CFFI.h>
#include "discord_rpc.h"

#include <cstring>
#include <cstdio>
#include <mutex>
#include <queue>
#include <string>

static std::mutex s_eventMutex;
static std::queue<std::string> s_eventQueue;

static void HandleReady(const DiscordUser* /*request*/)
{
	std::lock_guard<std::mutex> lock(s_eventMutex);
	s_eventQueue.push("READY");
}

static void HandleDisconnected(int errorCode, const char* message)
{
	std::lock_guard<std::mutex> lock(s_eventMutex);
	char buf[512];
	std::snprintf(buf, sizeof(buf), "DISCONNECTED:%d:%s", errorCode, message ? message : "");
	s_eventQueue.push(std::string(buf));
}

static void HandleError(int errorCode, const char* message)
{
	std::lock_guard<std::mutex> lock(s_eventMutex);
	char buf[512];
	std::snprintf(buf, sizeof(buf), "ERROR:%d:%s", errorCode, message ? message : "");
	s_eventQueue.push(std::string(buf));
}

static value discord_rpc_init(value clientIdVal)
{
	const char* clientId = val_string(clientIdVal);
	if (!clientId)
		return alloc_null();

	DiscordEventHandlers handlers;
	std::memset(&handlers, 0, sizeof(handlers));
	handlers.ready = HandleReady;
	handlers.disconnected = HandleDisconnected;
	handlers.errored = HandleError;

	Discord_Initialize(clientId, &handlers, 1, nullptr);
	return alloc_null();
}
DEFINE_PRIM(discord_rpc_init, 1);

static value discord_rpc_shutdown()
{
	Discord_Shutdown();
	return alloc_null();
}
DEFINE_PRIM(discord_rpc_shutdown, 0);

static value discord_rpc_run_callbacks()
{
	Discord_RunCallbacks();
	return alloc_null();
}
DEFINE_PRIM(discord_rpc_run_callbacks, 0);

static value discord_rpc_clear_presence()
{
	Discord_ClearPresence();
	return alloc_null();
}
DEFINE_PRIM(discord_rpc_clear_presence, 0);

static const char* GetStringField(value obj, const char* name, std::string& storage)
{
	value f = val_field(obj, val_id(name));
	if (val_is_string(f))
	{
		storage = val_string(f);
		return storage.c_str();
	}
	return nullptr;
}

static value discord_rpc_update_presence(value obj)
{
	if (val_is_null(obj))
	{
		Discord_ClearPresence();
		return alloc_null();
	}

	DiscordRichPresence presence;
	std::memset(&presence, 0, sizeof(presence));

	std::string state, details, largeKey, largeText, smallKey, smallText, partyId, matchSecret, joinSecret, spectateSecret;

	presence.state = GetStringField(obj, "state", state);
	presence.details = GetStringField(obj, "details", details);
	presence.largeImageKey = GetStringField(obj, "largeImageKey", largeKey);
	presence.largeImageText = GetStringField(obj, "largeImageText", largeText);
	presence.smallImageKey = GetStringField(obj, "smallImageKey", smallKey);
	presence.smallImageText = GetStringField(obj, "smallImageText", smallText);
	presence.partyId = GetStringField(obj, "partyId", partyId);
	presence.matchSecret = GetStringField(obj, "matchSecret", matchSecret);
	presence.joinSecret = GetStringField(obj, "joinSecret", joinSecret);
	presence.spectateSecret = GetStringField(obj, "spectateSecret", spectateSecret);

	value startTs = val_field(obj, val_id("startTimestamp"));
	if (val_is_number(startTs))
		presence.startTimestamp = static_cast<int64_t>(val_number(startTs));

	value endTs = val_field(obj, val_id("endTimestamp"));
	if (val_is_number(endTs))
		presence.endTimestamp = static_cast<int64_t>(val_number(endTs));

	value partySize = val_field(obj, val_id("partySize"));
	if (val_is_int(partySize))
		presence.partySize = val_int(partySize);

	value partyMax = val_field(obj, val_id("partyMax"));
	if (val_is_int(partyMax))
		presence.partyMax = val_int(partyMax);

	value instance = val_field(obj, val_id("instance"));
	if (val_is_bool(instance))
		presence.instance = val_bool(instance) ? 1 : 0;

	Discord_UpdatePresence(&presence);
	return alloc_null();
}
DEFINE_PRIM(discord_rpc_update_presence, 1);

static value discord_rpc_poll_event()
{
	std::lock_guard<std::mutex> lock(s_eventMutex);
	if (s_eventQueue.empty())
		return alloc_null();

	std::string evt = s_eventQueue.front();
	s_eventQueue.pop();
	return alloc_string(evt.c_str());
}
DEFINE_PRIM(discord_rpc_poll_event, 0);

extern "C" void discord_rpc_main()
{
	val_int(0);
}
DEFINE_ENTRY_POINT(discord_rpc_main);

extern "C" int discord_rpc_register_prims()
{
	return 0;
}

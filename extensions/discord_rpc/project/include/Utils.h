#ifndef DISCORD_RPC_UTILS_H
#define DISCORD_RPC_UTILS_H

#include <string>
#include <cstdint>

namespace discord_rpc
{
	bool Connect();
	void Disconnect();
	bool IsConnected();
	bool WriteFrame(uint32_t opcode, const std::string& payload);
	// Returns 1 if a frame was read, 0 if no data available, -1 if disconnected/error
	int ReadFrame(uint32_t& outOpcode, std::string& outPayload);
}

#endif

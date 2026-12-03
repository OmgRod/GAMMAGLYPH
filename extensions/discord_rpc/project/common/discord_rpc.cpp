#include "Utils.h"

#include <cstring>
#include <cstdio>

#ifdef HX_WINDOWS
#define WIN32_LEAN_AND_MEAN
#include <windows.h>
#else
#include <sys/socket.h>
#include <sys/un.h>
#include <unistd.h>
#include <fcntl.h>
#include <errno.h>
#include <cstdlib>
#endif

namespace discord_rpc
{

#ifdef HX_WINDOWS
	static HANDLE s_pipe = INVALID_HANDLE_VALUE;
#else
	static int s_sock = -1;
#endif

	bool IsConnected()
	{
#ifdef HX_WINDOWS
		return s_pipe != INVALID_HANDLE_VALUE;
#else
		return s_sock >= 0;
#endif
	}

	void Disconnect()
	{
#ifdef HX_WINDOWS
		if (s_pipe != INVALID_HANDLE_VALUE)
		{
			CloseHandle(s_pipe);
			s_pipe = INVALID_HANDLE_VALUE;
		}
#else
		if (s_sock >= 0)
		{
			close(s_sock);
			s_sock = -1;
		}
#endif
	}

	bool Connect()
	{
		Disconnect();

#ifdef HX_WINDOWS
		char pipeName[64];
		for (int i = 0; i < 10; ++i)
		{
			std::snprintf(pipeName, sizeof(pipeName), "\\\\.\\pipe\\discord-ipc-%d", i);
			HANDLE h = CreateFileA(
				pipeName,
				GENERIC_READ | GENERIC_WRITE,
				0,
				nullptr,
				OPEN_EXISTING,
				0,
				nullptr
			);
			if (h != INVALID_HANDLE_VALUE)
			{
				s_pipe = h;
				return true;
			}
		}
		return false;
#else
		const char* tempDirs[] = {
			std::getenv("XDG_RUNTIME_DIR"),
			std::getenv("TMPDIR"),
			std::getenv("TMP"),
			std::getenv("TEMP"),
			"/tmp"
		};

		for (const char* dir : tempDirs)
		{
			if (!dir || dir[0] == '\0')
				continue;

			for (int i = 0; i < 10; ++i)
			{
				int sock = socket(AF_UNIX, SOCK_STREAM, 0);
				if (sock < 0)
					continue;

				struct sockaddr_un addr;
				std::memset(&addr, 0, sizeof(addr));
				addr.sun_family = AF_UNIX;
				std::snprintf(addr.sun_path, sizeof(addr.sun_path), "%s/discord-ipc-%d", dir, i);

				if (connect(sock, reinterpret_cast<struct sockaddr*>(&addr), sizeof(addr)) == 0)
				{
					int flags = fcntl(sock, F_GETFL, 0);
					if (flags >= 0)
						fcntl(sock, F_SETFL, flags | O_NONBLOCK);
					s_sock = sock;
					return true;
				}
				close(sock);
			}
		}
		return false;
#endif
	}

	static bool WriteAll(const void* data, size_t size)
	{
		const uint8_t* ptr = static_cast<const uint8_t*>(data);
		size_t remaining = size;

		while (remaining > 0)
		{
#ifdef HX_WINDOWS
			DWORD written = 0;
			if (!WriteFile(s_pipe, ptr, static_cast<DWORD>(remaining), &written, nullptr) || written == 0)
			{
				Disconnect();
				return false;
			}
			ptr += written;
			remaining -= written;
#else
			ssize_t written = send(s_sock, ptr, remaining, 0);
			if (written <= 0)
			{
				if (written < 0 && (errno == EAGAIN || errno == EWOULDBLOCK || errno == EINTR))
					continue;
				Disconnect();
				return false;
			}
			ptr += written;
			remaining -= static_cast<size_t>(written);
#endif
		}
		return true;
	}

	bool WriteFrame(uint32_t opcode, const std::string& payload)
	{
		if (!IsConnected())
			return false;

		uint32_t header[2];
		header[0] = opcode;
		header[1] = static_cast<uint32_t>(payload.size());

		if (!WriteAll(header, sizeof(header)))
			return false;

		if (!payload.empty() && !WriteAll(payload.data(), payload.size()))
			return false;

		return true;
	}

	static bool ReadAll(void* data, size_t size)
	{
		uint8_t* ptr = static_cast<uint8_t*>(data);
		size_t remaining = size;

		while (remaining > 0)
		{
#ifdef HX_WINDOWS
			DWORD bytesRead = 0;
			if (!ReadFile(s_pipe, ptr, static_cast<DWORD>(remaining), &bytesRead, nullptr) || bytesRead == 0)
			{
				Disconnect();
				return false;
			}
			ptr += bytesRead;
			remaining -= bytesRead;
#else
			ssize_t bytesRead = recv(s_sock, ptr, remaining, 0);
			if (bytesRead == 0)
			{
				Disconnect();
				return false;
			}
			if (bytesRead < 0)
			{
				if (errno == EAGAIN || errno == EWOULDBLOCK || errno == EINTR)
					continue;
				Disconnect();
				return false;
			}
			ptr += bytesRead;
			remaining -= static_cast<size_t>(bytesRead);
#endif
		}
		return true;
	}

	int ReadFrame(uint32_t& outOpcode, std::string& outPayload)
	{
		if (!IsConnected())
			return -1;

#ifdef HX_WINDOWS
		DWORD available = 0;
		if (!PeekNamedPipe(s_pipe, nullptr, 0, nullptr, &available, nullptr))
		{
			Disconnect();
			return -1;
		}
		if (available < 8)
			return 0;
#else
		uint8_t peekBuf[8];
		ssize_t peeked = recv(s_sock, peekBuf, sizeof(peekBuf), MSG_PEEK);
		if (peeked == 0)
		{
			Disconnect();
			return -1;
		}
		if (peeked < 0)
		{
			if (errno == EAGAIN || errno == EWOULDBLOCK)
				return 0;
			Disconnect();
			return -1;
		}
		if (peeked < 8)
			return 0;
#endif

		uint32_t header[2];
		if (!ReadAll(header, sizeof(header)))
			return -1;

		outOpcode = header[0];
		uint32_t length = header[1];

		if (length > 1024 * 1024)
		{
			Disconnect();
			return -1;
		}

		outPayload.resize(length);
		if (length > 0 && !ReadAll(&outPayload[0], length))
			return -1;

		return 1;
	}

}

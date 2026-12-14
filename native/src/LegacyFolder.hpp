#pragma once

#include "FileService.hpp"

namespace cpm
{
inline constexpr wchar_t kManagerFolder[] = L"V\u2019s Preset Manager";
inline constexpr wchar_t kLegacyManagerFolder[] = L"Character Preset Manager (CET)";

fs::path ManagerFolder(const fs::path& mods);
void MoveLegacyFolder();
std::vector<std::string> ImportLegacyPresets(const Paths& paths);
}

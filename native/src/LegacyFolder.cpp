#include "LegacyFolder.hpp"
#include "AcuImporter.hpp"

namespace cpm
{
namespace
{
bool HasInit(const fs::path& folder)
{
    std::error_code error;
    return fs::is_regular_file(folder / L"init.lua", error) && !error;
}

bool CopyTree(const fs::path& source, const fs::path& destination, std::size_t& copied)
{
    std::error_code error;
    if (!fs::is_directory(source, error))
        return true;
    fs::create_directories(destination, error);
    if (error)
        return false;
    bool ok = true;
    fs::recursive_directory_iterator iterator(source,
        fs::directory_options::skip_permission_denied, error);
    const fs::recursive_directory_iterator end;
    if (error)
        return false;
    for (; iterator != end; iterator.increment(error))
    {
        if (error)
            return false;
        const auto& entry = *iterator;
        if (IsReparsePoint(entry.path()))
        {
            if (entry.is_directory(error))
                iterator.disable_recursion_pending();
            continue;
        }
        const auto relative = entry.path().lexically_relative(source);
        const auto target = destination / relative;
        std::error_code itemError;
        if (entry.is_directory(itemError))
        {
            fs::create_directories(target, itemError);
            ok = ok && !itemError;
            continue;
        }
        if (!entry.is_regular_file(itemError))
            continue;
        if (fs::exists(target, itemError) || relative.filename() == L"__folder_managed_by_vortex")
            continue;
        fs::create_directories(target.parent_path(), itemError);
        if (!fs::copy_file(entry.path(), target, fs::copy_options::overwrite_existing, itemError) || itemError)
        {
            ok = false;
            continue;
        }
        ++copied;
    }
    return ok;
}

std::string Utf8(const std::wstring& text)
{
    if (text.empty())
        return {};
    const auto size = WideCharToMultiByte(CP_UTF8, 0, text.data(), static_cast<int>(text.size()),
        nullptr, 0, nullptr, nullptr);
    std::string result(static_cast<std::size_t>(size), '\0');
    WideCharToMultiByte(CP_UTF8, 0, text.data(), static_cast<int>(text.size()),
        result.data(), size, nullptr, nullptr);
    return result;
}
}

fs::path ManagerFolder(const fs::path& mods)
{
    const auto current = mods / kManagerFolder;
    if (HasInit(current))
        return current;
    const auto legacy = mods / kLegacyManagerFolder;
    if (HasInit(legacy))
        return legacy;
    return current;
}

void MoveLegacyFolder()
{
    const auto root = GameRoot();
    if (!root)
        return;
    const auto mods = *root / L"bin" / L"x64" / L"plugins" / L"cyber_engine_tweaks" / L"mods";
    const auto current = mods / kManagerFolder;
    const auto legacy = mods / kLegacyManagerFolder;
    const auto marker = legacy / L"MOVED TO V'S PRESET MANAGER.txt";
    std::error_code checkError;
    if (!fs::is_directory(legacy, checkError) || fs::exists(marker, checkError))
        return;
    if (!HasInit(current))
    {
        LogWarning("V's Preset Manager: found the old Character Preset Manager (CET) folder, but not the new V's Preset Manager folder, so nothing was copied.");
        return;
    }
    if (IsReparsePoint(current) || IsReparsePoint(legacy))
    {
        LogWarning("V's Preset Manager: the old Character Preset Manager (CET) folder is a link, so I left it alone. Move your presets by hand.");
        return;
    }
    std::size_t copied = 0;
    const auto paths = ResolvePaths();
    if (paths)
        ImportLegacyPresets(*paths);
    const bool dataOk = CopyTree(legacy / L"Data", current / L"Data", copied);
    if (!dataOk)
    {
        LogWarning("V's Preset Manager: some files could not be copied from the old Character Preset Manager (CET) folder. The old folder was left as it was.");
        return;
    }
    std::error_code error;
    if (HasInit(legacy))
        fs::rename(legacy / L"init.lua", legacy / L"init.lua.moved", error);
    if (error)
    {
        LogWarning("V's Preset Manager: copied your presets, but could not turn off the old Character Preset Manager (CET) folder. Delete that folder to stop both menus from loading.");
        return;
    }
    const std::string note =
        "This folder is from Character Preset Manager (CET), which is now V's Preset Manager.\n"
        "Your presets and settings were copied to the \"" + Utf8(kManagerFolder) + "\" folder next to this one.\n"
        "This old copy is turned off and kept as a backup. You can delete this folder once your presets look right.\n";
    if (!AtomicWrite(marker, note))
        LogWarning("V's Preset Manager: could not write the note in the old folder, so the copy will run again next start.");
    LogInfo("V's Preset Manager: copied " + std::to_string(copied) +
        " files from the old Character Preset Manager (CET) folder and turned the old copy off.");
}

std::vector<std::string> ImportLegacyPresets(const Paths& paths)
{
    std::vector<std::string> changed;
    const auto manager = paths.library.parent_path();
    const auto legacy = manager.parent_path() / kLegacyManagerFolder;
    if (manager.filename() == fs::path(kLegacyManagerFolder))
        return changed;
    const auto source = legacy / L"Character Presets";
    std::error_code error;
    if (!fs::is_directory(source, error) || error || IsReparsePoint(legacy) || IsReparsePoint(source))
        return changed;
    const auto recordPath = manager / L"Data" / L"Catalog" / L"Old Folder Import Record.txt";
    auto records = ReadRecords(recordPath);
    std::size_t skipped = 0;
    fs::recursive_directory_iterator iterator(source, fs::directory_options::skip_permission_denied, error);
    const fs::recursive_directory_iterator end;
    while (!error && iterator != end)
    {
        const auto entry = *iterator;
        const auto relative = entry.path().lexically_relative(source);
        const auto first = relative.begin() != relative.end() ? relative.begin()->wstring() : std::wstring();
        const bool hidden = !first.empty() && first.front() == L'.';
        const auto reparsePoint = IsReparsePoint(entry.path());
        if (reparsePoint || (hidden && entry.is_directory()))
            iterator.disable_recursion_pending();
        iterator.increment(error);
        std::error_code entryError;
        if (reparsePoint || hidden || first == L"Default Presets" || entry.is_symlink(entryError) ||
            !entry.is_regular_file(entryError) || entryError || !HasPresetSuffix(entry.path()))
            continue;
        if (!SafeRelativePath(relative))
        {
            ++skipped;
            continue;
        }
        const auto size = entry.file_size(entryError);
        const auto modifiedTime = entry.last_write_time(entryError);
        if (entryError || size == 0 || size > kMaximumPresetBytes)
        {
            ++skipped;
            continue;
        }
        const auto key = relative.generic_string();
        const auto modified = ModifiedValue(modifiedTime);
        const auto found = records.find(key);
        if (found != records.end() && found->second.size == size && found->second.modified == modified)
            continue;
        const auto destination = paths.library / relative;
        if (fs::exists(destination, entryError))
        {
            records[key] = Record{size, modified, key};
            continue;
        }
        if (!CopyPreset(entry.path(), destination, size, modifiedTime))
        {
            ++skipped;
            continue;
        }
        records[key] = Record{size, modified, key};
        changed.push_back(key);
    }
    if (!AtomicWrite(recordPath, BuildRecords(records)))
        LogWarning("V's Preset Manager: could not save the old folder import record.");
    if (!changed.empty() || skipped > 0)
        LogInfo("V's Preset Manager: imported " + std::to_string(changed.size()) +
            " presets from the old Character Preset Manager (CET) folder, skipped " + std::to_string(skipped) + ".");
    return changed;
}
}

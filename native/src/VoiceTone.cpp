#include "VoiceTone.hpp"

#include <intrin.h>
#include <RED4ext/RED4ext.hpp>
#include <RED4ext/Scripting/Utils.hpp>

namespace
{
constexpr const char* StateClassName = "gameuiCharacterCustomizationState";
constexpr const char* InterfaceClassName = "gameuiICharacterCustomizationState";
constexpr std::size_t LockOffset = 0x40;
constexpr std::size_t FinalizedOffset = 0x41;
constexpr std::size_t BodyOffset = 0x44;
constexpr std::size_t BrainOffset = 0x45;

enum VoiceToneResult : int32_t
{
    Changed = 0,
    AlreadySet = 1,
    MissingState = -1,
    UnexpectedClass = -2,
    UnexpectedLayout = -3,
    NotFinalized = -4,
    Rejected = -5,
    OtherChanged = -6,
    Busy = -7,
    MissingFunctions = -8,
    MissingPuppetState = -9,
    UnexpectedGender = -10
};

constexpr const char* PuppetStateClassName = "gamePuppetPS";

struct StateFunctions
{
    RED4ext::CBaseFunction* isBody = nullptr;
    RED4ext::CBaseFunction* isBrain = nullptr;
    RED4ext::CBaseFunction* setBody = nullptr;
    RED4ext::CBaseFunction* setBrain = nullptr;
};

enum class Identity
{
    Body,
    Voice
};

bool ResolveFunctions(StateFunctions& functions)
{
    auto* rtti = RED4ext::CRTTISystem::Get();
    auto* type = rtti ? rtti->GetClass(InterfaceClassName) : nullptr;
    if (!type)
        return false;
    functions.isBody = type->GetFunction("IsBodyGenderMale");
    functions.isBrain = type->GetFunction("IsBrainGenderMale");
    functions.setBody = type->GetFunction("SetIsBodyGenderMale");
    functions.setBrain = type->GetFunction("SetIsBrainGenderMale");
    return functions.isBody && functions.isBrain && functions.setBody && functions.setBrain;
}

bool ReadFlag(RED4ext::IScriptable* state, RED4ext::CBaseFunction* function, bool& value)
{
    value = false;
    RED4ext::StackArgs_t arguments;
    return RED4ext::ExecuteFunction(state, function, &value, arguments);
}

bool LockState(volatile char* lock)
{
    for (int attempt = 0; attempt < 4096; ++attempt)
    {
        if (_InterlockedCompareExchange8(lock, static_cast<char>(-1), 0) == 0)
            return true;
        _mm_pause();
    }
    return false;
}

void UnlockState(volatile char* lock)
{
    _InterlockedExchange8(lock, 0);
}

bool WriteFinalized(unsigned char* raw, unsigned char value)
{
    auto* lock = reinterpret_cast<volatile char*>(raw + LockOffset);
    if (!LockState(lock))
        return false;
    raw[FinalizedOffset] = value;
    UnlockState(lock);
    return true;
}

int32_t SwitchIdentity(RED4ext::IScriptable* state, Identity identity, bool male)
{
    if (!state)
        return MissingState;
    auto* type = state->GetType();
    if (!type || type->GetName() != RED4ext::CName(StateClassName))
        return UnexpectedClass;

    StateFunctions functions;
    if (!ResolveFunctions(functions))
        return MissingFunctions;

    bool bodyMale = false;
    bool brainMale = false;
    if (!ReadFlag(state, functions.isBody, bodyMale) || !ReadFlag(state, functions.isBrain, brainMale))
        return MissingFunctions;
    const bool body = identity == Identity::Body;
    if ((body ? bodyMale : brainMale) == male)
        return AlreadySet;

    auto* raw = reinterpret_cast<unsigned char*>(state);
    if (raw[BodyOffset] != static_cast<unsigned char>(bodyMale) ||
        raw[BrainOffset] != static_cast<unsigned char>(brainMale))
        return UnexpectedLayout;
    if (raw[FinalizedOffset] != 1)
        return NotFinalized;

    if (!WriteFinalized(raw, 0))
        return Busy;
    bool requested = male;
    RED4ext::StackArgs_t arguments;
    arguments.emplace_back(nullptr, &requested);
    RED4ext::ExecuteFunction(state, body ? functions.setBody : functions.setBrain, nullptr, arguments);
    if (!WriteFinalized(raw, 1))
        raw[FinalizedOffset] = 1;

    bool bodyAfter = bodyMale;
    bool brainAfter = brainMale;
    ReadFlag(state, functions.isBody, bodyAfter);
    ReadFlag(state, functions.isBrain, brainAfter);
    if (body)
    {
        if (brainAfter != brainMale)
            return OtherChanged;
        return bodyAfter == male ? Changed : Rejected;
    }
    if (bodyAfter != bodyMale)
        return OtherChanged;
    return brainAfter == male ? Changed : Rejected;
}

RED4ext::CProperty* PuppetGenderProperty(RED4ext::IScriptable* puppetState)
{
    auto* rtti = RED4ext::CRTTISystem::Get();
    auto* expected = rtti ? rtti->GetClass(PuppetStateClassName) : nullptr;
    auto* type = puppetState ? puppetState->GetType() : nullptr;
    if (!expected || !type || !type->IsA(expected))
        return nullptr;
    auto* property = expected->GetProperty("gender");
    if (!property || !property->type || property->type->GetName() != RED4ext::CName("CName"))
        return nullptr;
    return property;
}

int32_t SwitchSavedBody(RED4ext::IScriptable* state, RED4ext::IScriptable* puppetState, bool male)
{
    if (!state)
        return MissingState;
    auto* type = state->GetType();
    if (!type || type->GetName() != RED4ext::CName(StateClassName))
        return UnexpectedClass;
    auto* genderProperty = PuppetGenderProperty(puppetState);
    if (!genderProperty)
        return MissingPuppetState;

    StateFunctions functions;
    if (!ResolveFunctions(functions))
        return MissingFunctions;
    bool bodyMale = false;
    bool brainMale = false;
    if (!ReadFlag(state, functions.isBody, bodyMale) || !ReadFlag(state, functions.isBrain, brainMale))
        return MissingFunctions;

    const RED4ext::CName maleName("Male");
    const RED4ext::CName femaleName("Female");
    const RED4ext::CName savedGender = genderProperty->GetValue<RED4ext::CName>(puppetState);
    if (savedGender != maleName && savedGender != femaleName)
        return UnexpectedGender;
    const RED4ext::CName wantedGender = male ? maleName : femaleName;
    if (bodyMale == male && savedGender == wantedGender)
        return AlreadySet;

    auto* raw = reinterpret_cast<unsigned char*>(state);
    if (raw[BodyOffset] != static_cast<unsigned char>(bodyMale) ||
        raw[BrainOffset] != static_cast<unsigned char>(brainMale))
        return UnexpectedLayout;
    if (raw[FinalizedOffset] != 1)
        return NotFinalized;

    auto* lock = reinterpret_cast<volatile char*>(raw + LockOffset);
    if (!LockState(lock))
        return Busy;
    raw[BodyOffset] = static_cast<unsigned char>(male);
    UnlockState(lock);

    bool bodyAfter = bodyMale;
    bool brainAfter = brainMale;
    ReadFlag(state, functions.isBody, bodyAfter);
    ReadFlag(state, functions.isBrain, brainAfter);
    if (bodyAfter != male || brainAfter != brainMale)
    {
        if (LockState(lock))
        {
            raw[BodyOffset] = static_cast<unsigned char>(bodyMale);
            UnlockState(lock);
        }
        return brainAfter != brainMale ? OtherChanged : Rejected;
    }

    genderProperty->SetValue<RED4ext::CName>(puppetState, wantedGender);
    if (genderProperty->GetValue<RED4ext::CName>(puppetState) != wantedGender)
    {
        if (LockState(lock))
        {
            raw[BodyOffset] = static_cast<unsigned char>(bodyMale);
            UnlockState(lock);
        }
        return Rejected;
    }
    return Changed;
}

void CPMSwitchSavedBody(RED4ext::IScriptable* context, RED4ext::CStackFrame* frame, int32_t* out, int64_t)
{
    bool male = false;
    RED4ext::Handle<RED4ext::IScriptable> puppetState;
    RED4ext::GetParameter(frame, &male);
    RED4ext::GetParameter(frame, &puppetState);
    frame->code++;
    int32_t result = MissingState;
    try
    {
        result = SwitchSavedBody(context, puppetState.GetPtr(), male);
    }
    catch (...)
    {
        result = MissingState;
    }
    if (out)
        *out = result;
}

template<Identity Kind>
void CPMSetIdentity(RED4ext::IScriptable* context, RED4ext::CStackFrame* frame, int32_t* out, int64_t)
{
    bool male = false;
    RED4ext::GetParameter(frame, &male);
    frame->code++;
    int32_t result = MissingState;
    try
    {
        result = SwitchIdentity(context, Kind, male);
    }
    catch (...)
    {
        result = MissingState;
    }
    if (out)
        *out = result;
}

void RegisterIdentityFunction(RED4ext::CClass* type, const char* name,
                              RED4ext::ScriptingFunction_t<int32_t*> handler)
{
    RED4ext::CBaseFunction::Flags flags{};
    flags.isNative = true;
    flags.isFinal = true;
    flags.isPublic = true;
    auto* function = RED4ext::CClassFunction::Create(type, name, name, handler, flags);
    function->AddParam("Bool", "male");
    function->SetReturnType("Int32");
    type->RegisterFunction(function);
}

void PostRegisterTypes()
{
    auto* rtti = RED4ext::CRTTISystem::Get();
    auto* type = rtti ? rtti->GetClass(InterfaceClassName) : nullptr;
    if (!type)
        return;
    RegisterIdentityFunction(type, "CPMSetVoiceTone", &CPMSetIdentity<Identity::Voice>);
    RegisterIdentityFunction(type, "CPMSetBodyGender", &CPMSetIdentity<Identity::Body>);

    RED4ext::CBaseFunction::Flags flags{};
    flags.isNative = true;
    flags.isFinal = true;
    flags.isPublic = true;
    auto* function =
        RED4ext::CClassFunction::Create(type, "CPMSwitchSavedBody", "CPMSwitchSavedBody", &CPMSwitchSavedBody, flags);
    function->AddParam("Bool", "male");
    function->AddParam("handle:gamePuppetPS", "puppetState");
    function->SetReturnType("Int32");
    type->RegisterFunction(function);
}
}

namespace cpm
{
void RegisterVoiceToneFunctions()
{
    if (auto* rtti = RED4ext::CRTTISystem::Get())
        rtti->AddPostRegisterCallback(PostRegisterTypes);
}
}

-------------------------------------------------------------------------------
-- WUI | SenseiClassResourceBar
-------------------------------------------------------------------------------
local _, WUI = ...

WUI.SCRB = {}
local S = WUI.SCRB

local LibStub = LibStub
local SCRB = _G.SCRB

local DEFAULT_PROFILE =
    "SenseiClassResourceBar:1:nwvZVnXXB44U9l(oznjKeWKfkqBAfirQeCGdGTJngvBwZURjIQFszh7DS3rSENvZoMGZPQOEONnkeHeOgXFcribItOkv1pupm1n9Nup0wu6huO0EG2JTkDM9Jetto0lRMDMN3N3N3N33z3ehjtM0A659gshwd7AbiT1G(4wKAWmaYKz(GuD8TXZyGQDzFZ5QJDP6OzHJP5HrU0jmulR5xd4aL8gqaReWfK2VmKhTl1Ef)Mym1Umb3Ga99n9gZgzbZ4GMDwaXAd5RcY82vbKlI8rvDGRK2zgqBFLOx9gvWFEcOrto1qRY4zGeUcnGxLAVKqxQTOoixirTIrXZD(CRiYLqpQUAyh4w7s5LGHn)HlxlsDx)4j98n7wh54mjIaRrry3UfH1PkuSIgQHn9z1XeydcULRLoTTduth7GS6mdYIAxcBb9sP32TMYuiQTsoFFU8qahLSySJfEgx)Q2qblJ)SQGAxUhA8gupRwgfDyt0rPeGRVhGWJ1tUjW)YPDTYGjwqsauYXvkJUk0jJOo9gip)P))lT27aqtBCmkTUwGwE)Tl3oH8vtmxqdt4lDjqhafDfi33Ac92DzcQj3WvIDCfUb61FlFy8gPPoaF7ouEWPDqnCRMn35nYPDBXg5XKMa6Crn3dVg3LftcvZOAyOwAjBiWHAho5Sh2OS9YEXuSxIDe2RiX2IjBBvlGSSGUSDyZ2jBx9yjzXoysEzGKCvj5gsYejws2UzVo7n4veBFSuEP6D4PSdOnKKLBearpVcYMPiQ)TVf2(zJXoGnBpSHzJmi7WSJ0LxGz51LFqoSzdYgAnR45N1hDDf)Ycf)QMbIMT9i9Y6FRSbcfgNKGuiYgxDSdfjardGDat2b9sUjZcSrgxOiMKnBC2B6nifs4a(3YqPhJRBDGphvfplaf6BkY5CnrUtjA4j4QZBV1307eB0p9gvyGtzJCGL4oohVk5Iq(fIwoq7EkYLQgm41dbjKBKqMKiq5h957rJmU3yBUakZVlXV6IDZC8jo2Bh2mjrdpDP9c4GhFc2(9KdNQZRDU39cgtp9XmmYh02tcDb87)Qxbs49CdCJgoqZOM9oImBrZ4q2D4F8qNFtIcQwk3KNRsjElmyuEJEr1Zwunt6IN4JkemVgaWFOQfYLUOrHqKfo9))6xFX(6Rp5gfo9VEQtzkwskC6UYYk8LlfuRHbEpPDghZTdpveZhp)8F4QRUQiMNC)7)q(UbGisIdFy)9hGJhclCzmdlTodp(g34brz93)UVNVQVTDcbKVsx3mcYtMD2fJGSSHHy3DeMfoQKjJj6rlSWIrz73U1TeCUR40f9Ua1YlVmxLjeX(OtEYZW3DGyU(L7DVhgH6RNF(ffOeXMkLavYyU(8rh9mXz8U3nu6s7j(0NUV9fF6pfWrODQPju9ExR9W3QtNfJ0XpEN7iO5a)N0XRfJ6XJmsCM(IBEZheGsA84t)5Hgk2x(0Hh(mr(YNfeZl8wHOsio9hU21cDnPJgh73g4wbN(0)6VJ7GFZLU07XxMig1NSWcbDEbh)XF2xihRORwP4051sF2s8VPQVjm(Lx4cMHy96)8WzYdb0w8)BQZ)AU7qEdi(BX0LvNkN20zvlQQPB(pd"

function S:fullUpdateBars()
    if not SCRB then return end

    local LEM = LibStub and LibStub("LibEQOLEditMode-1.0", true)
    if not LEM then return end

    if LEM.eventHandlersExit then
        for _, callback in pairs(LEM.eventHandlersExit) do
            pcall(callback)
        end
    end
end

function S:ImportProfile(importString)
    if not SCRB then
        return false, "SenseiClassResourceBar 插件未加载"
    end

    local data, err = SCRB.importProfileFromString(importString)

    if data then
        if SCRB.fullUpdateBars then SCRB.fullUpdateBars() end
        return true
    else
        return false, err or "导入配置失败"
    end
end

function S:ImportDefaultProfile() return self:ImportProfile(DEFAULT_PROFILE) end


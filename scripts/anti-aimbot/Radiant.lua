local ffi = require 'ffi'
local vector = require 'vector'
local base64 = require 'gamesense/base64'
local clipboard = require 'gamesense/clipboard'
local chat = require 'gamesense/chat'
local localize = require 'gamesense/localize'
local images = require 'gamesense/images'
local c_entity = require 'gamesense/entity'
local csgo_weapons = require 'gamesense/csgo_weapons'
local ok_http, http_module = pcall(require, 'gamesense/http')
local http_get = nil
if ok_http and type(http_module) == 'table' then
    http_get = http_module.get
end
local function contains(list, value)
    for i = 1, #list do
        if list[i] == value then
            return i
        end
    end
    return nil
end
local function round(x)
    return math.floor(x + 0.5)
end
local function toticks(time)
    return math.floor((time or 0) / globals.tickinterval() + 0.5)
end
local function totime(ticks)
    return (ticks or 0) * globals.tickinterval()
end
local script do
    script = { }
    script.name = 'radiant'
    script.user = 'user'
    script.version = 'beta'
    script.updated = '9 november'
    local ok, persona = pcall(function()
        return panorama.open().MyPersonaAPI.GetName()
    end)
    if ok and type(persona) == 'string' and persona ~= '' then
        script.user = persona:gsub('%c', ''):sub(1, 64)
    end
    script.discord = 'https://dsc.gg/radiantlua'
    script.discord_short = 'https://dsc.gg/radiantlua'
end
local color do
    color = ffi.typeof [[
        struct {
            unsigned char r;
            unsigned char g;
            unsigned char b;
            unsigned char a;
        }
    ]]
    local M = { } do
        M.__index = M
        function M:__tostring()
            return string.format(
                '%i, %i, %i, %i',
                self:unpack()
            )
        end
        function M.lerp(a, b, t)
            return color(
                a.r + t * (b.r - a.r),
                a.g + t * (b.g - a.g),
                a.b + t * (b.b - a.b),
                a.a + t * (b.a - a.a)
            )
        end
        function M:unpack()
            return self.r, self.g, self.b, self.a
        end
        function M:clone()
            return color(self:unpack())
        end
        function M:to_hex()
            return string.format(
                '%02x%02x%02x%02x',
                self:unpack()
            )
        end
        function M:hsv(h, s, v)
            local r, g, b
            h = (h % 1.0) * 360
            s = math.max(0, math.min(s, 1))
            v = math.max(0, math.min(v, 1))
            local c = v * s
            local x = c * (1 - math.abs((h / 60) % 2 - 1))
            local m = v - c
            if h < 60 then
                r, g, b = c, x, 0
            elseif h < 120 then
                r, g, b = x, c, 0
            elseif h < 180 then
                r, g, b = 0, c, x
            elseif h < 240 then
                r, g, b = 0, x, c
            elseif h < 300 then
                r, g, b = x, 0, c
            else
                r, g, b = c, 0, x
            end
            self.r = (r + m) * 255
            self.g = (g + m) * 255
            self.b = (b + m) * 255
            self.a = 255
            return self
        end
    end
    ffi.metatype(color, M)
end
local motion do
    motion = { }
    local function linear(t, b, c, d)
        return c * t / d + b
    end
    local function get_deltatime()
        return globals.frametime()
    end
    local function solve(easing_fn, prev, new, clock, duration)
        if clock <= 0 then return new end
        if clock >= duration then return new end
        prev = easing_fn(clock, prev, new - prev, duration)
        if type(prev) == 'number' then
            if math.abs(new - prev) < 0.001 then
                return new
            end
            local remainder = prev % 1.0
            if remainder < 0.001 then
                return math.floor(prev)
            end
            if remainder > 0.999 then
                return math.ceil(prev)
            end
        end
        return prev
    end
    function motion.interp(a, b, t, easing_fn)
        easing_fn = easing_fn or linear
        if type(b) == 'boolean' then
            b = b and 1 or 0
        end
        return solve(easing_fn, a, b, get_deltatime(), t)
    end
end
local utils do
    utils = { }
    function utils.clamp(x, min, max)
        return math.max(min, math.min(x, max))
    end
    function utils.lerp(a, b, t)
        return a + t * (b - a)
    end
    function utils.inverse_lerp(a, b, x)
        return (x - a) / (b - a)
    end
    function utils.map(x, in_min, in_max, out_min, out_max, should_clamp)
        if should_clamp then
            x = utils.clamp(x, in_min, in_max)
        end
        local rel = utils.inverse_lerp(in_min, in_max, x)
        local value = utils.lerp(out_min, out_max, rel)
        return value
    end
    function utils.normalize(x, min, max)
        local d = max - min
        while x < min do
            x = x + d
        end
        while x > max do
            x = x - d
        end
        return x
    end
    function utils.trim(str)
        local value = tostring(str or ''):gsub('^%s+', ''):gsub('%s+$', '')
        return value
    end
    function utils.from_hex(hex)
        hex = string.gsub(hex, '#', '')
        local r = tonumber(string.sub(hex, 1, 2), 16)
        local g = tonumber(string.sub(hex, 3, 4), 16)
        local b = tonumber(string.sub(hex, 5, 6), 16)
        local a = tonumber(string.sub(hex, 7, 8), 16)
        return r, g, b, a or 255
    end
    function utils.to_hex(r, g, b, a)
        return string.format('%02x%02x%02x%02x', r, g, b, a)
    end
    local callback_state = { }
    function utils.event_callback(event_name, callback, value)
        local key = event_name .. '|' .. tostring(callback)
        local enabled = value ~= false
        if callback_state[key] == enabled then
            return
        end
        callback_state[key] = enabled
        local fn = enabled
            and client.set_event_callback
            or client.unset_event_callback
        pcall(fn, event_name, callback)
    end
    function utils.get_eye_position(ent)
        local origin_x, origin_y, origin_z = entity.get_origin(ent)
        local offset_x, offset_y, offset_z = entity.get_prop(ent, 'm_vecViewOffset')
        if origin_x == nil or offset_x == nil then
            return nil
        end
        local eye_pos_x = origin_x + offset_x
        local eye_pos_y = origin_y + offset_y
        local eye_pos_z = origin_z + offset_z
        return eye_pos_x, eye_pos_y, eye_pos_z
    end
    function utils.get_player_weapons(ent)
        local weapons = { }
        for i = 0, 63 do
            local weapon = entity.get_prop(
                ent, 'm_hMyWeapons', i
            )
            if weapon == nil then
                goto continue
            end
            table.insert(weapons, weapon)
            ::continue::
        end
        return weapons
    end
    function utils.get_player_kd(player)
        if player == nil then
            return nil
        end
        local player_resource = entity.get_player_resource()
        if player_resource == nil then
            return nil
        end
        local kills = entity.get_prop(player_resource, 'm_iKills', player)
        local deaths = entity.get_prop(player_resource, 'm_iDeaths', player)
        if deaths > 0 then
            return kills / deaths
        end
        return kills
    end
    function utils.closest_ray_point(a, b, p, should_clamp)
        local ray_delta = p - a
        local line_delta = b - a
        local lengthsqr = line_delta.x * line_delta.x + line_delta.y * line_delta.y
        local dot_product = ray_delta.x * line_delta.x + ray_delta.y * line_delta.y
        local t = dot_product / lengthsqr
        if should_clamp then
            if t <= 0.0 then
                return a
            end
            if t >= 1.0 then
                return b
            end
        end
        return a + t * line_delta
    end
    function utils.extrapolate(pos, vel, ticks)
        return pos + vel * (ticks * globals.tickinterval())
    end
    function utils.random_int(min, max)
        if min > max then
            min, max = max, min
        end
        return client.random_int(min, max)
    end
    function utils.random_float(min, max)
        if min > max then
            min, max = max, min
        end
        return client.random_float(min, max)
    end
    function utils.find_signature(module_name, pattern, offset)
        local match = client.find_signature(module_name, pattern)
        if match == nil then
            return nil
        end
        if offset ~= nil then
            local address = ffi.cast('char*', match)
            address = address + offset
            return address
        end
        return match
    end
end
local globalvars do
    globalvars = { }
    local globalvars_t = ffi.typeof [[
        struct {
            float   realtime;                     // 0x0000
            int     framecount;                   // 0x0004
            float   absoluteframetime;            // 0x0008
            float   absoluteframestarttimestddev; // 0x000C
            float   curtime;                      // 0x0010
            float   frametime;                    // 0x0014
            int     max_clients;                  // 0x0018
            int     tickcount;                    // 0x001C
            float   interval_per_tick;            // 0x0020
            float   interpolation_amount;         // 0x0024
            int     simTicksThisFrame;            // 0x0028
            int     network_protocol;             // 0x002C
            void*   pSaveData;                    // 0x0030
            bool    m_bClient;                    // 0x0031
            bool    m_bRemoteClient;              // 0x0032
        } ***
    ]]
    local globalvars_ptr = utils.find_signature(
        'client.dll', '\xA1\xCC\xCC\xCC\xCC\x5E\x8B\x40\x10', 0x1
    )
    if globalvars_ptr == nil then
        error 'Unable to find CGlobalVarsBase'
    end
    globalvars = ffi.cast(globalvars_t, globalvars_ptr)[0][0]
end
local ilocalize do
    ilocalize = { }
    local ConvertAnsiToUnicode = vtable_bind(
        'localize.dll', 'Localize_001', 15, 'int(__thiscall*)(void*, const char *ansi, wchar_t *unicode, int buffer_size)'
    )
    function ilocalize.ansi_to_unicode(ansi, unicode, buffer_size)
        return ConvertAnsiToUnicode(ansi, unicode, buffer_size)
    end
end
local surface do
    surface = { }
    local wide = ffi.new 'int[1]'
    local tall = ffi.new 'int[1]'
    local SetColor = vtable_bind('vguimatsurface.dll', 'VGUI_Surface031', 15, 'void(__thiscall*)(void* thisptr, int r, int g, int b, int a)')
    local SetTextFont = vtable_bind('vguimatsurface.dll', 'VGUI_Surface031', 23, 'void(__thiscall*)(void*, unsigned int font_id)')
    local SetTextColor = vtable_bind('vguimatsurface.dll', 'VGUI_Surface031', 25, 'void(__thiscall*)(void*, int r, int g, int b, int a)')
    local SetTextPos = vtable_bind('vguimatsurface.dll', 'VGUI_Surface031', 26, 'void(__thiscall*)(void*, int x, int y)')
    local DrawPrintText = vtable_bind('vguimatsurface.dll', 'VGUI_Surface031', 28, 'void(__thiscall*)(void*, const wchar_t *text, int maxlen, int draw_type)')
    local GetFontTall = vtable_bind('vguimatsurface.dll', 'VGUI_Surface031', 74, 'int(__thiscall*)(void*, unsigned int font)')
    local GetTextSize = vtable_bind('vguimatsurface.dll', 'VGUI_Surface031', 79, 'void(__thiscall*)(void*, unsigned int font, const wchar_t *text, int &wide, int &tall)')
    local DrawFilledRectFade = vtable_bind('vguimatsurface.dll', 'VGUI_Surface031', 123, 'void(__thiscall*)(void*, int x0, int y0, int x1, int y1, unsigned int alpha0, unsigned int alpha1, bool bHorizontal)')
    function surface.text_tall(font)
        return GetFontTall(font)
    end
    function surface.measure_text(font, text)
        local buffer = ffi.new 'wchar_t[2048]'
        ilocalize.ansi_to_unicode(text, buffer, 2048)
        GetTextSize(font, buffer, wide, tall)
        return wide[0], tall[0]
    end
    function surface.text(font, x, y, r, g, b, a, text)
        local len = #text
        if len <= 0 then
            return
        end
        local buffer = ffi.new 'wchar_t[2048]'
        ilocalize.ansi_to_unicode(text, buffer, 2048)
        SetTextFont(font)
        SetTextPos(x, y)
        SetTextColor(r, g, b, a)
        DrawPrintText(buffer, len, 0)
    end
    function surface.fade(x, y, w, h, r0, g0, b0, a0, r1, g1, b1, a1, horizontal)
        SetColor(r0, g0, b0, a0)
        DrawFilledRectFade(x, y, x + w, y + h, 255, 0, horizontal)
        SetColor(r1, g1, b1, a1)
        DrawFilledRectFade(x, y, x + w, y + h, 0, 255, horizontal)
    end
end
local icon_textures do
    icon_textures = { }
    local raw = {

        global = 'iVBORw0KGgoAAAANSUhEUgAAACAAAAAgCAYAAABzenr0AAAC5ElEQVR42u2XzU4TURTHf3egoAESBBIWFN1AUNwI5QHcsAPCOxh3sDQ+gsDGQFgANj4BNCauoJU1PAEKrFrc+RUW1hLacXH/U65DmU5rE2PCTW46c+ace07/5/PC7frHyzTG3jkGpXlgGsMQPsP6UADOPMhW4B1w3GpDp4APGHyI3sb+5kiQaoXiBLAOVKpKjJEybwtIaqdrGFPB89aA9maV3wP2wfjAT2BJ0Pp4bFxn97asgRwDy0BRiOWA3mb++b7+SQGYAGakIA901ZDpNpCXzAyQAs6EWo6njSGxroPywBCAMWZHtIWbhDz7zTeYjEjJqhGw2kjAVQT7BMAduA+UhMAhmFPgG1AGysY+nwCHUlbCyiAkikA5QWIyTmIG0f5KUO6YQHljuwRkgFnP85ZFy9ZTP+YccFzj0G1gDngI9DE+3gF0AH2izQHbNhWNHz5LKToaZcDLkMI8HgvAgd5nY7hwTrwHipe8o9wHXkThn3UYN5xoPxVtLIYBAYon9nWwC7xN59y9qLr8SUXmTejDDwkPxDBgQLzfQ/SgWH2MEj4XUzJEvxC9M07DMDb3L0L0YZ1xHkrd1vaskRHrcHw/9OVuLHm5gHSILhf0/I0L3qqORLog62TAVmuCkO6q/20j241ygVsongNHwIKBL/JCXQPaAh7DV6XwEfAMqm7JNleIrPVuIepXEeqAnn7gEW22EF3JaP951mi9cMspFZdUijPEKMXmOu0iKMXAijXG7MYJxJSaUVHP4DYj23BO1IwuwVxy1YwOHOUPnOb2S43rSdxsWhOEBacmZIzBB28xQm5RkGec3P8so17Hnwbs8CBXcAZMCkofyA/eMJBoeAl6xpSjfK+Z0awXyKmzFTVmBcG0WYM/XR3JPFYEe6C84ZEsWO14rMp/Phg32NKCeNgWGVMNRvGUBXvTQ6m7HgPv62dBdQbIym2tvpgwCsxjmNalJIkBfAryfxZ7MTm9vfP9N+s3luQyIXIQbakAAAAASUVORK5CYII=',
        ragebot = 'iVBORw0KGgoAAAANSUhEUgAAACAAAAAgCAYAAABzenr0AAADzUlEQVR42s2Xy4uVdRjHP+/lOJOlmWPNKTOFZjRDso1GJrWR2uhCqARdhQsJd0FXgiCIQMk/IQhduRHBVXSdqSmQ6DIJFlQm6TR4aaYGx2zmvG0+b/z4zfmdc7RFHTgczvu7PN/n+3yfywv/8SfrYT1L7K2C36rL+SzY2+oFQO5adR0G4stzf1s3wkAWGO0H+oBFQOnzv/z+6bc+k7cBssTzfcAs8FvoUApAA7gTeAR4GHgAaAqmBcwAl4Fx4F3gK2ASuCaIElgFbAO2AvcCg8A3wF7P5jE7NWWLgQPAT8C0m2aBC8B5YAKYAq7oyVXgDHAQuA8ogAHgpCy1gjCeAVZqp4i9rh8MAl94cQWcBrbrxT3AGmCD3r0GjAKX3HsOeAW4A3gDOGWI5oB5YAxYkQJQi6kA1gGHRP+OlKZCdSuwyX1TAjkGPA58HrA0BxwBbgn00jHtDnr4VQGUGiz85pGG+jV6UmPn1cpnMlEB+zyXp/RXLywFTkjfk9FaDLgWXU3pVuBXDU4I6i3gS2A40hspHSxTBzPAllTMgk8donXAe8Z70hAeNyMGO4RyAYAB4FtjurEDgCy4dFhBVsAHwKOGowJeCtjKewFwO/A9cBFYmwCQMj4qE0j/lNmxvgcm/1lsWgcmgNVtDobGh4ARjX8aGC8V5mHXDlgNs140cBdwVuR3R2sp46MBW2Ww5yEr349qoSMLnRjII8ENAR9rfCzyPM6oEWvB9jijUlS0rOulTaguUA1zfAh4W6GNAc8A37l/PmrXV4APvWebv1WqDoRZMK6AHow8Gw5oHwlyu2xzaR6IcRb4SEaSztcPbwM+8dATXr7EHhAKbm0H46FDG3RmHFgerpWJQ1eBH4DNwNN6sFHqVwtur6la0151yK4Z71xsCBZUsDj+DS9sGN+6pZa21Gc13rDlpvpK2PNb7WgvI/pb5uoLwFPOA+9L9ypgv8z8HNBeRBNUu3kx1/NpRdw29vWml4HfHUB22W5L4DmpPtStnEYO9gM7UiIsA7rmFcgeBXdW0Uwbuy3uW6YmJo1tPR82ZO8me/5KRTpkMVoEfG16Z6nhtAHslPZ5O+L9wG7gj2AgnRXYBVvvLxatiz6f0VA9oLZkdXdciFJD6Qp18LzDxKBeHfXMGlO1LxhU5oJJ+ZoDyWk93y/Ix9RPERSsZO4ut61WVrPX1cPN/g44+zXtHU3/DwhuqZ6ud2p+U6BZNw3lgTZ2ysCLiqmXt6l2dzUFvuB81uWlpTAcl6W1CFKsG5BeXt16fnfMrtPzdmHNbxRA8S+N/78/fwNDeP+dXmJ7RQAAAABJRU5ErkJggg==',
        antiaim = 'iVBORw0KGgoAAAANSUhEUgAAACAAAAAgCAYAAABzenr0AAADVklEQVR42tXXS2idRRQH8N98N8E0GOOVLoyPNqhg6qJY4kIxkKjFTeyyutBN9z6gYOsLzU5X1XUF6UYXttaqKGLBaF0qFUFBqaJFGsEWm/QVm8f9XHwnuTfX++ptK3hg+D7OzDnzn/OaM/yP6Vq8itfi/z+i7UrYhA9JlUQFH2AEpau9fX+WeUUygxy/xshxAi9j3ZXetJdr7iixo2azsziEm4uRDuFcDagduL2Q7WpDt2KM7EUcTvyO5djga2xFf61lgvdNsSYth8zh0DEWOtsCegFLkjw2y2PjPzCt5PE2fi6VeAJfhEwBuqpvCc/XCqQ6BZ/jgfDnj/gOR/ATjmO+01jBBtyJcdJm8pFw2TQebCY4HUgnWp0So9iP0zH2By9rJtRT6MxjjyaUOgJwD2aqZk15qmbBaAu5hgCyLoJ0d2JI7iB9w33y4Zz3cVPGrstNuU4sMBcn3lhl9Q2H3KzmPujUAqkdyDz/F+vv1bmmUkuN2Q0A5O0AfBbfPRiKsQeybHWuoQnaHi3pOAhP1NSJXEdB2DMRgdvcBbm0UFMNm9FRbKtNw4x3ewvet83FlnrlSC7WpecaCKfj5/oWACoB4tFaRqV9gN8Qp/yrBQDHwiwjDRReJ7NTxVi1HKe6mEnLpK+ovI4zdfIjsfrnVii3hcZPGsy9sVJ4Gvh/7ciKoKyjT5ErmWyac+sZOMVMWGYj/qyZPoMBTOJC1YBL9XfAx7F2sIZ/I37DRdbfwqmzzW2Q2ReFZncdwHnkPYw3CdJejBeRnubrDvlcWOetTqrhhOQcvg/kK7Svptq9jYcoD8ZJtwZvFnlWrF2hIfxAOh83bUfN5nTY9qk1QchenGzo9yLHT8qyvbF2xaTPhK4j5XJ5sNM7YQyLmIvT1Zp5S8ZUpOJcjKMyU9hidI17Hk7JXGIB91/qxfSSQvAXbO7iYrs7+sOFrOi0LpkGcDBMfAz3dirYw30BPMeB0NVdGx41YTF8vx19Ldavw2OxdhEf1TWvXVFZ5s04zXnJAX02NFi3Ee9FjcgjYMtX8n3wNKsPktmMZ3Fb9P+7pCIFU3ErPnk1XkUl3IV3wrzL0Skfj//FmNtkqqtWr2PK8Ai+jBScjXfAZDc9ZroMIP3R94t3w4VulPwDLTv8jmBQCdYAAAAASUVORK5CYII=',
        visuals = 'iVBORw0KGgoAAAANSUhEUgAAACAAAAAgCAYAAABzenr0AAACN0lEQVR42u2XMYvUUBDH/5NkFy1ExMIDa0UFr7HVRjsLSy3E4vwIIn4ALZXzGyhYiZ/ATrHRwsZGsLBTrjgUC6vbbH42E5h79/aSza67IA48JpvNy3/mP/NmJtK/JICtHRgo18nAUdfFyjz3dQp4B3wD7vh/1SoMqFzfZb9s+f1R1zuWRdVIUiNpT9JU0jNgy8wmXUZUcyRZISnN8gqQ3y/Cao2QmT0HRmY2GUJx0SergdtO/cR1A9R9wlEd8tLSzKZ+vSHpoqTTksZJCBtJV5KQ2kJMtMcIuAS8BH4xTHJMVF3gpesHgVKAqf/OremcRhRd4A/D5onrRSQacStbMQP4DX9wbwnAUVqmPkUWinDMGuCIpG1JSCozx26huuV4r0KizvS+nuFFPSAH4vHcTnOgSqy57paSWN+49UM6Xe04T83snjvbpAa0N866MZYBl6T3kr5ImgRKG0nnvRY0SXnPgpsZ2X4OfEhC0FL7Gbg8RyXM0V7mBpYYAiT9Tjw3Sd8lXTOzHffAkv21pGN9aD/geaCr1V9DDuBgjxx8bGZTM6vbJanVTdjTGzzXjt8ED0tvr6+durqjrbcs9gbP5cBxYDfE/idwYtbA6d3SgHPAju95fFjM+/SA+6ES1sAZByk6jN8ANuOoNmS+K4EKeBtOwZOuaTeZiodPWWHIPAl8DI3kZh8jhoDv2+DJYmb2Q9JVSS88uTYP1O9EzAwza5Y17Rbh+gIwXsvXzso+MHoMpqb/8pfkDyFo1Q3cskn7AAAAAElFTkSuQmCC',
        misc = 'iVBORw0KGgoAAAANSUhEUgAAACAAAAAgCAYAAABzenr0AAAAgElEQVR42u2UXQqEMAwGp+od9FDq2dUDWV+i1GVbFjZUH76B0JJOoKQ/IIQQ4mFCJtfYfAdiodbT+7qpUNG7MVhU80ISM7ABKzB+rHl7F62NvYnRYrXc6Xh71+XIEX88sr+9tC0TsFiUWuvhvecSPvYMu0xRm3wcJbw9IYQQ9TkAj8wmNrr8ClUAAAAASUVORK5CYII=',
        config = 'iVBORw0KGgoAAAANSUhEUgAAACAAAAAgCAYAAABzenr0AAACg0lEQVR42u3Wz29NURAH8M95rVdKBCESrR+tbjSxsBcrYWclURYWFv4GpIsmNk1YWrGztC97v4sFTZSUWpAIsfAzoq/0Wty5dcl76au+JxG+ycs7987cmTkzc75n+NfR0Sa7u6kcJkt4/qc201lan0YW/wUq7XR+HLdwGHdJcxHAHO5gCPdwoOWee1mB6XCYJTJJDU9INflzLkvutSUTHRyNAGZwAl0h6ornmZAfalcJ7oSDEw3kJ0N+uw3dbjhqXmPb8vpqg1V8wFxFZTi+awlGitrj6QK6kyXdkVYFsBdnottraJABVXwkzVVy/b3Nu8gk9NSRbJ5fpbwHKo174FTsfHyRG1zeh6lIXxlr8Rk3DapiKKX5U3AydixkpxIzKQ9g6Heo+kVEf07FRVzApXh3BavwsFTfLBpuEh9SwQ3579YvjLkgejCZysbTT47G0B1N9TDO+e3oiYIJx4MnpoMxF0Q1GGQ7XoWh1xjFEbmx81GCLCi2e0OeiWrDu6C3d0UTvjd14yWVi6SJoNYx1q2uo9yfeBRZGcNl3CydjlGdi+n2vDj78K2U7sdyrm+EfqnIRMpIn/PrYWnYgokI4lgT+heiLy5hzWKd1buZnpMSCW40YeO6DLzHu6UMEWX2KZpptgkbs+XmbUUGluFtrHc1YaLQ+bT0marT7vwUzJ/zq6IWDbAm8aakP9mAtpvGenzBgxIHnK0bxEYrgwmznITSC8nUAgE3gS4DsdoTN1yGazhI1wB2BKNNBUO+il13oK/VA8eeUiayH3NfKtYT6G/VKF0PV3MaThvJxuMWrGWyDDtxH8/aOW4PRE+8jNNRYCu+xvuqNmN9gxluf9yE//F34zsJgLt2nJCHugAAAABJRU5ErkJggg==',    }

    local wordmark_raw = {
        wings = 'iVBORw0KGgoAAAANSUhEUgAAA70AAABnCAYAAADMkCV4AAArJklEQVR4nO2dd5hkZZn2f9VdMzDkLCKShqiCBNFdFRAz6BoABV1U4BNd/RQT6u6aQJHPgKuiu8uaAHV1QURRgoJKEAyoMCRBgiAZZAgjMzDTaf94zv2dt06fqu6KXVV9/66rruo6dVKdrjrvc79Pqty5bApjjDHGGGOMMWYYqU5NWfQaY4wxxhhjjBlOqpa8xhhjjDHGGGOGlSpWvcYYY4wxxhhjhhR7eo0xxhhjjDHGDC3VOTpuJXkATCUPY4wxxhhjjDGDS1HvwRxqvmoP61iNZI8J6n/YCjAKTGYPY4wxxhhjjDGDwSih6capL26LurDr9MLTWyH/UBKymwCbAetkr5cBdwP3ExcIcvFr768xxhhjjDHG9C8j2fNE9lwBNgc2BdbIlj8I3EloP+nC0WSbrtHtnF59iAlgW+D1wH7ATsC6hXUfAa4HzgO+A9xc2IcxxhhjjDHGmP4i1WvPAV4H7ANsQwheMUk4Oa8EzgK+RwhhCJHcNWlaufXBrkURVwmv7YbAMcDhwJqFdXTwkcLy5cA3gGOBpcm+jDHGGGOMMcb0BxK8uwCfBF5eeD9Nay1qvruBzwJfzNYZoUsprpU/d0f0SqQ+FzgFWJwtHyc+TDGpGfILMkkedn0LcBhwKRa+xhhjjDHGGNMvSPAeSQjXRYSem6Bc80n8KoVVmu9nwJsIEdwV4VtU251glBCn/0B8gMXkicxV8gtQRLm/1Wzd8WzbC7J9jWf7NsYYY4wxxhgzd1QJcXsM8BVC8E4Qmq6e5pMIHiXXfGPAC4GLiXDoSbqgUSu3LO2okJba34sQvAuz1/XEqtR+mQgm2XYV8ALC4+scX2OMMcYYY4yZG6TH3gecQO6cLNN0aZ5uPc03Tojgm4ic4AeydTsmVDspeqXINyKSkzejXPDK5V0tWVZ2sbT8LmA3IscX3NLIGGOMMcYYY3qJBO/zgAupL3gVwjw6wzIxBiwgihrvT4fDnCs3d0706gKcTOThSrGnFN3Vy7LndRqsQ7KvU4iCWPb2GmOMMcYYY0zvkLBdHbgC2JFyJ2e6bJLQfAvIixrXi/aV5jsMOJUOar7KzQ90ZD9S4k8DlpDn56ZIzC4DvkSUqb4tW3cr4NXAO4C1KBe+mhnYFbiWLlb3MsYYY4wxxhhTgwoLH0nk8ZY5OSV4bwROBC4C7iVyfp9CCNrXZetOUSt8J7PXtxK68vFkvbao3NQZ0asL8EXgKKZfAInYG4ADiH68ZewMnEn09C0KX+3zROBduJqzMcYYY4wxxvQKFaK6HNid0GvF8OURQs8dTh7VW+Qg4JvAakyv8Kx9HAD8gA55eztRGatCnqP70pL9SrEvBV5GCN4F1JaxHsmWXUPEcD/E9AbF2udLyauF1UuGNsYYY4wxxhjTGUYIbbYDEXkLtYJXbYp+BbyWPKQ51Xyj2bIzCFGsfaYouvdV2euO6L3qVNvO4v9fWWub7KFlQn13jwf+THzQscI+1J93IVG163iiUXHqMdY+twG2ztYru1DGGGOMMcYYYzqHUkv3JG9Rm0b2yhH6LnKHaFHzTWSPBcBpwD8SrWnTHGCJ5D2yvzsS2dspTy/AlsSHm0yWqTfvY8Dp5BejHuPZOZ2WbaP+TTqOBPSWhWMbY4wxxhhjjOku25UsU0jyVcDvmVmsKpf3lJL3pO+eBKxfWNYynfL0AmyQPad71Ae6k0hgnuloU9njnmyb7ahNcNb2GxaObYwxxhhjTD9R1pZFKITTmEFjg5JlEr3XMT1Htwx9/28kzwsuFrVaRHT4Wcr0tNemKVbbaodGXuMxmjvRKaa7w2d7LGOMMcYYY+Yat9c0w0gjHdZsKHKj30hZN6CWqXZgikm7KKvOJbW+GbAuUaBqJirZupsV9pHySOHYZnioFB4pE/h/bowxxpj+RR6pNYHnMN2WkTfrWuAuWvNgqSBQcb/pw5hu0Ujzbc3svoOy8zcjzxUuCtyVwPLWT7OWagd+FtrDndnf6Y9QebjrAfsC36dxqyElRb8g26bY7Fiu77sKxzaDywj5l1yi1v9XY4wxxgwiErFbAj9tsN6bga+T277NMDXDNvKQyQ6fbHL/xjTitpJlKi68J5GLew+5mC1jhLD7D8hep6JXE0N/BR5MlrVFJz29NxMfcDOmn/gU8DHgbEK1q+VQWqRKP/rVs3XLylePZMe4uXBsM1jo/z3B9JvxOsSP5UnAE4GNgbWJGdPTyZPjfQM3xhhjTL8yCaxieq6iHDqN0vjqIftnMfBPwArgb8ADhH18N+GEeojasFHZXRbAph2ku67InouOzgnCXv8EcASh94pFjCtE5eZVwFOBw5juNFVR5GvJf0Ntpwp0IqdXJ7ocuAQ4mFrRqx/ZzsB/E6WpV2bvaZ1JQvAuzNZ5KuXNjivZMZbToQtgeopmHSfIZyi3Bp6dPXYnWlJtRHkM/01Y9BpjjDGm/1E/Unl+K4X3WmnDon1sBRxdZ52lRIvQJUS/1MsI+0nHkwi3HWWaRVpsCXAr8T0sar4Jov/uTcD/S7aVJ3iKELJbA2cCazA9tFmhz+cmr9umE9WbU74OHML0k5ML+0BgC8KTezExQwXxgfcGjgWeyfSwZsgvwNc7esamFyjMRpMUmwGvJr4Pf0dUZyuiqm5T5N+Hx7t+psYYY4wxrSPjfhvyif6iRwzCOwutRS2OESJWYkH7HCU6nGxIhJkeSQiM3xEC4wzg9mRdV5A2zaBWtCsJJ+WHie93Klj1vToe2BX4DHA1eWTDxsCrgI8DmzJd8E5lrx8mvrPQISdn5Y/3dsxZqh/5xcBelAvXdNlfiB+e8h62LFmnuN0vgX3IcxRM/5N6ZbcHjgJeR225c4W6p1Xa0jZV+v8fBnyTxnnhxhhjjDFzxQLCwD8LeAW1dq1snZXADoQt3Ez0mjxp+wAXMl30SsBKzBYLXi0jUsW+QLSWSfdpzGyQ3nsCcD2RlqjlKamYvYFoXbs60Y52w5J1xDhh5x8HfIQOfj8r13VO9OqkdgUuJy9QVPT66odddnHKlisEY5LwAi/BP9BBQf+nNYEPAe8E1sreG6e20IK8uvoepO+Jw4km1ha9xhhjjOk3FhKe1YOB/2G6US+v2G+Iys7QnKdVdtXzCNGbktbKkf0k+0oiWGmNjwP/TnjblmG72jSHvi9vBU4iJnkWlKxX5sjU8jKNqPVvIlIeV9DBAredqN4sdKJLgHcTP6bxbFn6odI83rSQVVkOp7x8VUIwLcE/zEFBwnQP4GQipxvy74RuvJPk/+Oy78EY8Fj2t8ObjTHGGNNvyKO6CngJYfco/zFF3tcvkdfEacWmHSPad1YI79lC6osLqPU0T2bbvA/Ynyg49BvsUDCzR5rvv4jo3n+kXPgqfzwVriPU/66OEjb/64FHyb3KHaFy7T0d/37rR3MMkbsrcVv2ARsxQS6Cjs325x/kYKD/06uBbxM528UJkKJnf5IIk7gSuIqY5bmHiOl/lPwGv6rrZ2+MMcYYMztS4Xok4fRZwPTiVQrbvIhozQmtp+pVidaeVSKabj0i3HRb4GmEl2xnQgxDLnZT8SuHw0rgTcBp2M42s0eRBKPAD4CXEd+dtBXpbNFvY4xoYXQ2XXBydkP0pkWL3gN8ltoTL3NnizS8VdscTeQe2MM7GOj/dBCRN1JWxCF9fSURAnQOIXqdq22MMcaYfiftSLEO8Dmi9y7UF7y3E2HNd9H9+jSLCXF9CLBvtkze52L7JAhv3XewvW1mj75HVcLre3j2WuI3/a4VkeaTbrwHeCPwM7r0Haxcc3fXJnR0wnsBJxD5uKKsT1hxZuByQvD+Ev8ABwX9n55FFDRbSF6FDWrD2f9AJKn/iNrvgrzBU8k2U4XtjTHGGGPmgmJHipcTdu4OlOcqpoL3JURRn060XqyUPMt+KtrMewP/mh0fanONJ5PnfYFLsd1tZk9qsx9BROdunryf5ppr/eJv5HvA+4nCbl377nVT9EJ+4qPAa4gZgGeTFzMq8ijRU+xk4gJM4B/eoKCb7VpE0+rFTK9YKD5ClDBX+fIqtS2Kek2xumGzOBTIGGOMGW5kK2jM3xH4KNGRAnJxK9IQ4iVEytdt9M6ulTMpdTQdRuQTr8V04TtCiI5dieJWc2WTmcFDGmCSqMx8BBFhsAu1v4mU+4CfA18lQv6hy7+NytXdFb0wfTZrcyLfYBtg/WzZQ0Qj7WuBOxtsa/oXfVE/DXyA2pt/2m/3YCL2vzhTaowxxhjTj6TG+BOIIlBvJ/Jpy7qPpJP+pwFvYW6rJOtcJojIy3OAjagNw5bd9gUiPdFOJ9Msxe/MDsBTiLa0axPfsfuIuj3XEHV7YHrUQVeoXH1XT5xUEjhpzm495PJ2w+zBQZMTTyLCdtagPGfkjcC3iLDnMeb+/6uQjC2AQ8mLp80GhW0vA75CfJ40xMMYY4wxg02at7sQeBvwz8Cm2fvFmiVpwajl2bpfTvY1144c9RDem8idTNuLykGxEtiJ5nsIGwPTIyIakU7GdJ1qjyz0NL+gXmJzsU+rGRx0U3wDETKTenk1IJxGCN4F9E8FZnmatwU+2eI+VhGfa2ymFY0xxhgzMKReq5cCxwO7Za/VkaKsSOcocD7hDb6W2Tt9eoHaylxC5CH/C/l5S9wvIsKgj8Wi1zTPFPH7qBQexXXUsrRnVK660+mIpm30Zf4NsCfTy+KPEXH9N9JfIc26mT8D+DXTqy02Qus+RoRu3Ik9vcYYY8ygk4ZabkFMih+aLSsrVJW25rwP+DDwtey9fmwBJBGyDhFmmoY56/MtIWwj5/WaoaFXnl4zvEg4bk70hFMoO+SzhxcDf6K/BG/KMuK8qzQvfNcmwrrvpH8/nzHGGGNmJvXuvpXoMrERte00U9LItm8RntO7yO2gfhO8kKdnPUzUWDmSvOCWBP1TiTzMW7G31wwJzTYPNqaIBOKOREjMZLJMcyrnUyuG+wWd3wOE8G0WDYy70LgXmTHGGGP6F018K+XpHOAkQvDK+5naMGll5tuAg4i6JXcRwrisNWc/IZvl/OS1nieJ/OWdCu8ZM9BUp+zqNe2hm+FW2XNaAl/PV9OfITI6n4eJgWp9mvP0iucRJdf77fMZY4wxpjHKuR0n2qx8mWi7Upa3C7W5u6cQ/UUfIBe7gxDxpZDsG6hNSdN7I8DW2WuLXjMU9JvnzQwuG5Ys0/fr/uy5H0WhBqkbstfNzMxqkHgBEebcTPVnY4wxxswtsgEqwOeB7xL2jLy46Zgu7+4ocA8hkA8nF7wT9KedU0Ya6baisEyU2XXGDCzO6TWdYrXCa3lMJ+mfas1laEC7nAhPanbbCaJn337A6cy+TLsxxhhj5g4J1Q2JfNz9yEOZi97dyWT5D4GjgDsYLO9uGSupb7Ms7OWJGNNtqgMzJ2X6nWLLHonJEaI8fr+iX8DF2XNxoJst7yBEbz/n8BhjjDEmF7xbAz8mCjelRalS5N1dCXwAODFb3o+VmZtlIfXtHrdiNENFdcqq13SGh0uWaWZUITL9GPqrsKYlwM1EAYs0L3kmNMu7F/BCotl7Wv3RGGOMMf2DxuinE4L3ydQXvFp+A/AmIipslDwHeFBRi8UNgDXqrPNI707HmO7jnF7TLpo1uTN7Lvaug+hj26/VjdVbbxVRuh+a99bqGnyKfMa0Hz+rMcYYM5+R4N0FuIAQvMrfTZGorQI/Ap5DCF5VeB70qC7ZZNuSX5O0gjPkdp0xQ4GrN5t20TfoJvIQoGIF5H2Jaoj9+m3T4HUq8B6aD3HWgLEHkefzeYYj7MkYY4wZFkaIsfrJREuijcntlpQpwi6oEuP5e7Plw1SzQ57efbPXqX2matY3Zq8HXeAbA9jTa9pHN8pbiCbm6TINJC8CnkhzYcO9ROd1HXAeeYGqZtBg+kngaeStDowxxhgzt8izuRrwPWBzysdpCd5RIn/3veQ9eoclbUlFRhcBB2bLZJsp5esOwpkB/euwMKYpXL15uCjLR2mWZmcxp7LjjhH5rGlOrMTj2sDRwPuydftx1lCe6U8AL29x+woxiHwX+DvgMeI69OPnNcYYY+YLEq2fA55FeQ5vKnjfBpxEHs48TOayPNZHAltQ6+2W6L2QsGEGuUZJhfadD2pTZYaAyu9uc3E20za6KT4L+A21Ht0p8pvGPsCv6d/QX32OU4E3Ur+wRSM0eJxJzKCq0NUwDZjGGGPMoKCx/XmEmJupaNX/Bf6D6DwxbEayrsVi4A+EUyKtuSIbZl/gIgZb9BpTQ+Vyi95BR3kZi4h80kVMz6mdCa3/V+A/yWf6mhFq8mieS/S6SwcVieDbiWIQd9Kfg4mE+ibANURVw3T5bNFn/3eildEwzhQbY4wx/Y4E3QJC5D2V8jxejdsfBz5Gf9oo7SKHwzqEoN2NWieFrsslxASBwqAHDdmjWxMVt5u1iSG/LkuIvsyO2hsCLHoHn7Ts/NI293UPeSXDVkTvFLADcCXR+y2dPdQN5HrgH4gcYIU699ONRLOaBxF5P2O01mdYA+gJwPuxx9cYY4zpNRJ6bycmossEr5b9CHglwzdRrZzkcWAjIhJtL2qvhUK7AZ4JXMHgenl13i8Gftrmvs4AXsPgXguT4OrNw8MU4aldn+ZntSRIH2jj+MqDuQH4J+AU8iIRFfJ8mp2AS4kBSC2ClP/bD6JQrQvOIKo2vofWhK8G2qOJz6d85mEaSI0xxph+Ja0r8i+U20aKbLufyHHtF1ukXWR3Qd5iaW/gq8D2TBe844Sd8y4GW/CmrCI+VytFVOW4cK/iIcKFrIaLavZoVfS2WwhLN9FTgScAnyYfPEbIvZ2bEjONpxO9ba9M9iGRPFV49BJ9jvcC2xAzv60K37FsP+PAB+nffGZjjDFmmFDBpkOJas312hONAh8ihO8gjtGy9+RAUB0VidbtiIizN5NPBKSCd4Kwbz4FnMhgXoMyKuQRha10DqniLhxDRXXg57JMvyFP6WeAx4EvJstHycOgp4DXAgcAPyY8wxcCf6uz33S7bqMwnxHgdcDZwPNprbCVBo8PAPfiHr7GGGNML5A98jbKbQdFqF1L2CCD1JZI6WOpVzo999WB5xJFOQ8A1syW6zNr/VHiGh0DHMtweHiNKcWeXtMNJA5PBP5ChNOoCbxCbjTbWAVenT3uAC7LHlcRfX+XEmXze533K2/5Y0QO8g+JfsPNCl+VzJ8A/o3oBXw+HliMMcaYbqEx9u+BnakVe0Im8OfJx/ZBmZBOnQCrEaltWwFPB56dPbZN1k8dDxLKo8CjRLXqb+LaI2bI6URfV2PK0AByFnA1Mai8MntPgnKU3KtaIYpoHZI9AFYQecb3E+LzOHorGOXtXUEI3zOB/WlN+Crk6FRiUHoAVwM0xhhjuoFCfg/KnoshrhJ9fwW+ny0bhIlo2Q1PJxwLi4jiVBsDaxXWTaPW0nBmXYefA+8mPN2eiDdDjwtZtU6j/AALmUCFrG4FXkWEM/8rcbMWafNwzTBqMFqDaJy+Rfb+k5NteoUGjJVEiNC5RKhzWW5QI1Q5cVNioDqkye2NMcYYMzs0Rr8we1202RRpdh5RrKhZ0ZfaIb20pHXcDYnCVCnKz4W8YnPRzqgQXTQ+TUzCgwVvv2Kd0WFaSew2wWSDh8mZIL5nC4jCVbsS+TWPMn2g0A26Su4ZnSSvwLeqJ2c8naLwvZo8DKgZVL35YCJUulnhbIwxxpjGqAbIYqJSMUyfLNfr86htrzhb0kKbmrxXMVEV5Owm49ljjNxhoMJNVabb95PAcsKz+xRC8Go9C97+xDqjw1SnHLrfDBJi2wJfL7wnYfQX4DDykN35foF14x8jqie+gwg3WoPyQUFCVzdw3cQ1a9kMrWwjiq2FlA/0CCF8LydyaFqtCng88Av8/TDGGGM6iUKAdyWfbE4nmBVNtgr4HbU9ameLRK5EZ5lwLEaxdRJ13NB+i3ZT0S4ZIUKh3wVsCXwZ+HPynoVUf2Cd0UVcvbk59OVam+lhJeJ2eht+288oZGaK6Mv7MWCTkvUUklMvHGeMGJzGmjx+p2fEFA51C3A4ka/cykA5ATwDeClwDg4tMsYYYzqNUqmKlq7E4e3Zo2ydekggnkoUyVpOdJ14ELgZuJFow3gdtd0oOl0kapzokDFKRNKVFelK7Sqd+9bAewjR9Cngc+STArZD5h7rjC7i6s2tkfY/E5qBqddyZ76hG+imwFeIQlCQ5/mmpfY1YwrR1ucqYtC4nryC8wqioJX20QgNSgcRYcRjNB9GfDxRTbo4i6YiVj/KPtdbaC1MeQo4ihC9/hkaY4wxnUFj6vYzvH8LYR/M1tMpu2V9wqZZp8G6dwOXEJ0fziFSuqB9caltfwfsSHhvNyRqn+xIeLd3zV5Xk23k/ZUYXp/I690f+D/EtRik6tXDjnVGF3D15tZIiy+ly9oJpx0mdON8OlHxeBtysZvehHUN7wV+kD0uJ0KI20EzYIcTN/RW+GSyr6Io1Y3ng8DLgSfSXJizqlY/j2gafxMOLzLGGGM6gcbSLbPn4tisMf3W5P3ZjL/Kf92NELzj5EIy3e8osBl5N4pbgZOA/yQESye8qiuJMFdxWfL3msDuRMeMA4lWRpB7fhUWPQHsA1xK1Bq5BAvffsE6owu4erPpNKPEDfNZxOzmhtS2+EkHhb8AXwC+TbTwEemPOu1Fl/7dCOU5bJode7aCVOv9CbincL7F9UaBh4FPEANZs4J1AlgIvIIIL7LoNcYYY9pDE9WrEa18GnF3C/uGEIqinm2R5glvTXhVjwDeR9hGEsvtWOE6dlqIa4oIuf5l9jiWiHp7L/C0bB3ZOhK4mwI/Ibps9LItpDE9xbMFppNoFnQncsGrPFioLbJwAhGC8wVC8KYVDyfJKxNOkOfmzmZw0IC3Dnl4zwLyioaNHvJE30U+I1rvmBLWpxDFIJqt5qwB6iXJ/owxxhjTPmsA62V/18t/XNrkPjVO783M9og8dbINxoEdgLOB48iFZzu5mbKNJqi1mdJq0n8DTgb2BP6Z8BCnk+wq9LWIiLbbk9z+MWaocE6v6RS6ca8JnMF0D69u8MuBQ4k8F8hvuJ0Kp5Ho3RzYoHBuM6Gfw43ZcyPv6xRx7o8DXyNygJsJcdZ6uxMD88O4Cp8xxhjTDhpH1wJWb7AOwLIm9it7YCNgD/LOElBbNLMs/HQk2X4K+BCwLvBOuuNVTfv1SgA/TnibLwO+R3h3ZbPoHNYgWkvuTqSZOQLNDBWu3jxcKPFdHtXZohtxOzdeeXk/RPSAGyM8rJCH8DxOhPP+IntPM5OdRJ97q+Scmi0ydePMqwD5YHA6UZl6IbO/9hqYNyRmf3+L++UZY4wxnWARuQ1Sj8ey59lGkQE8kxDTK7L9L2C60E0FcIqix8aI9o23ENFu3QwnniLsLIn0S4EXAxcSjoG0z/A4YTt9nFyQDzKya1upmi2PuUX/EGFP7/BQITyGrdyktM26LR5bYu1JxI1yktoiacqBfTO54G22/dBs0cC0XfbczFdcA9RNs9xWIc63AFcQ7QuaEdm6LhK9LkFvjDHGtE+VmSOvmhGaEj+XEylcE4Qtsxbh/d2e8ADvDSxO9l9WjEgRbp8GfgrcQPe9qhLbC4BrgNcRebzpeSkU+0hCjN/Sg/PqJmrl1I5dvGbnTsfMNa7ePDyMAecSvb1a8fSq4XUr8yC6KR5KDABpWLNu+mcR+a/dFLwp9VoV1GOKXLzfliybCc2OXkaI3maun9bdpoltjDHGGNOYdvNli2i8foDawpvigux5EbAf8GGiynM94TtFRId9HHhNh8+1ERK+FwD/QXicdY6V7O/VgDcBH2UwRa/+V38lPNrNpJ4JXZMrCvs0A4yrNw8++g/+jShP3+n9zgbNlr6K6YJ7hBCFH6E3oSLavzy9zQ4kDxCFrKC5a3BVi8eDaHnU7PGMMcYYU47CWht5+RZmz82M22ml5OKyKSJk+kyimOdJwGGUC1+1DXolvW9dqEJVxwFvIAp/poVGp4g+xMcwmClXuoZLgOd3eJ9mgJnP1dkqbT66te92GOnAo5VjThE96XYh7yMGeU7Er4lwGs0idguJ6ip5f75mi1jdQUwgzLaolNa5vcnjpeuu38Q2xhhjjGnMGDMLlTVa2K9aEaUPFeOUzVMlqiQfDvyc+jm7CpE+MHvdK5tcqVn3EeI8tc3kId+J6IChKLhBJO1r2+qjHbt8GHXGQDOfPb2tfHLdFBqF56poQKvHaIe5mInSD2gHYgBJw0j0+c8nv/l08xzT4lCbFs5vJnTet2SvZ1tUSp9RVSBbGRwWtbCNMcYYY2rRmLwcWEV5MSuts16Xjq8Ur3HgKODKOuch++T5wKforQ0nAfQT4PWF5ZNEiPOORLrXoAqldvsgd+L4zdLvOmOgmc85vWsTIq2Z/FeF6m7SYJ0FRLjqTH1e6/EQcaMeFHTt5FmdKnlvCb29+ajnbissb3G7VCA3m1M9qAOKMcYY048sJyosNypEtHEXjz9O2CF/BC4GXsT0MGdNkj+FsEdX0LvWhapofF32PFp4b4TmI+ZMLdYZfUZ1av5NEmj27aPAW6ktujQbijcHoZvXYuBPLZyXbjIvBy6huyXsu4EGj/QLpWtyT8l73UD7X0nzrZB0Q2q1Ul86i9vsANHptk3GGGPMfGY5sJSwTeqJjidnz92yTeRN/TkheusdZ2NCxNxC70SvjnE/kYdcJs426sF5DCPWGX3KfO7TuwatVTqeiZFsv60yqN73YhN4XVcVduglK7NjrtPCtsqvne0vQ98d5QY1UyUwDcMyxhhjTHuknRjuI0J0i+O5xm11TuhWWLEi3K4vHDc9D1Vx3oBc9PaSFYTXryy/uWjXmeawzugz5nOf3glqcy+apdEXuJXLKrE0qP+SRoNGr4sgPAY8DDyB2d9stM4mtFZluszTPVseKpyDMcYYY1pD9UNuBvahvuhdTLRZfJTuelgfLBw3RTZKK0W1OkGjYk2uWNwe1hl9xqBWZOsErqrWWZYVXks4VsiLRXT782mGd5zoz6Zls0Hn9mRg3cKy2Wy3VZPHS7ln5lWMMcYY0wTX1lkuw/8JRBFO6K59IvHYTzaezmVd6gvuol1nmsM6o8+Y79WblcjfylXo9AzMXFeZaxWd853Zc3pdNKu0GLiM3vzYdIxbgefSnOhV5eftgcuZfQVngJ2bOMf0mBDVEY0xxhjTPhr3r8iey/IjJwjv217AH+hudwmJyrLIM71+vEvHrkdahHQBtalZeu+uHp/TsGGd0WfMZ0/vAuLzL6A/ZmBGs+dB+5/oB3QT9RvB70Xvfmz631zXwrYSuPsU9jXTNqPA32evm/n/ad2bsud5fTMyxhhjOoDE69XAA5SHLmt8f1Vhm06iY2xR5xgSwRNESpaW9QKdm2yX9NzkCf9TyXtm9lhn9BnzMadXwuYzwLdprnKZZgK3A75ZeE83r9uAQ8mblDdziUfIw3EG5SaTit6/AFuTzxjqh7U/kTfTi3L82vcfsudWROjBwGeZ+X8wmq2zBxEi1UwTd31flgI3ZssG5X9ujDHG9CuqfvswEWX2CnLPrhjN1nsO8FSitVC3qtnuPsP7DwH3Zn/3yixX+tmB2euRZPkIEb0n0TsPpUJbWGf0KfOxerM+8a3ZoxWW1tlvhajEe1mL+y3ubxDQ4LKSKMv/ZmpF7wRRiv8I4ERixqtR0+120Y/4SmLAW4/ZF7PSzWYPoqT72TQ+X32+d5HP1s62P7C84ldl59nN0CpjjDFmPqEx/0zglZTbABLC7wcOq7NOO2j/L8peFyfFZQfcDDxC950CQi11XgbsRm1os8TwhYSjYt61tekA1hl9ynz09IpGFesabTNJeC0brbOQ1mZgII//H0ROJURvemPXNfsY8EPgdvIbbjeQt3Up8CtgP+qHXTfaxxez7R8kz3fR/0XhIWPZ/g9p8RgA52fPFr3GGGNMZ5BQ+zFhD2zA9JaCitY6FPgKMeZ3yj7Rfl5M1Akpa2eotK9fJefTLdtIaLJ+TeDfKA/7rgCndPk85gPWGX3GvI3rJv7pEy0+ZhInre5X5c0HjQniu3QpcBG1BaD0g98AOIOoFDhOnuPQDfS9Pr2FYyiXZRvgXGBbQtzq/67vjQTvd2itIp4Gt7Oy1xa8xhhjTGeYIoTnQ4SAqzB9nNW4PQp8i2hZ2Gp7mRTZIKPAccn5lK1XAX7UYJ1OUiW/Bt9iuhhXtNplhKe3mWKeZjrWGX3GfK7ebDqLBo/3A7/N/lYohm6cewIXAK8nwnkgbsKd/hHqJn0WcD/RQ7dslrUemml7FvA7Iq/iAqKS4SghiA8gcn+h+cbjmiS4CLgBe3mNMcaYTqNQ3S8AbyG8m8XxWuOvJrpfAdxNnvPb7NisiK9xojbIbpSnPskOuJa8u0U3BKZsMPWL3QD4BhHynZ5XWmz0/TRXo8SYgcBfaNMpdPP8PRHKXAzTUV7InoQofiewWraObq5V8upy7XiBNcP7MHAS5TO8M6GBcD3gKCJE6gpCBJ9G64JXVIATkr+NMcYY0znSokyfob7nUsv3IAToS6j1tsk2GSWvV6KHlss7LG/ascDR1K/1IdvhM4Qd1Al7XLZTak9NJZ/lNYT9VRS8kHu4jwN+jXN5zRBS+cm1K+f6HAYJCaGnA0sK7+nmej3Rs7XVWPtBRzfK/yY8umNEKLNIPa7XAv8F/IDyfnBpPoRmQZvpuwuwPtG+aJNkn82gAUPl3iEfCFrJ19BA8zOiuIW9vMYYY0x3SEXgbwn7rZ4QTZd/F/gSIQCbOda+wIeA51M/wkzH+RWwN615lGWTyCaqt4/1gJcCb8uOlR5fyE47gxDGynWeb/ZrP2Cd0UUqP7nGorcJ/GWcmbQn2HeA15JfC938dXPWTfdh4BJCCP6eCH1+kPZnGSXADyEGsKIA7zX63KuIGeUbaM0LbYwxxpjZIdttZ+A3wOrJ8iIKidaE9h+AXxBRXrcRRbFWZtsuAjYkWjU+kxC8u2Tb1RPW2v9yIvKt0ylO6wGLgV2z89kX2Cw5NtRWap4kJgR+SG6vpaHOprdYZ3SR+Vy92XSHdNbxYOAO4H3ZsnHy8OV0JnE9Io/mFdl6jxA5NfcSA8xD2bYnEwPPbAcIDTr/Q8y6HsncCV/l0ywgwqWvx+FDxhhjTLfRJPs1wBuA75MLvqLwLRZ12iN7iJXk4cgLmF70qjipXzwPCBvoDYTgbdYOkP2zLfCe7PjrEuJ7E0LgblTYRvtP83fVTmmE8Gi/m1yQWxqYoaSKK1mZzpMWsDqaCOE5gZgNhXzAKHp+1fN33eyxU2G/V9Kc6IV88Hk78CRgf0L4VuldLq0+2wLgeOBrdLdtkzHGGGNyJPLOBN5ItFisUL9aswSixLFsmtWyh0jtlzTPt4iOM5kd/4e0ZgfIbtmSsGvqIY+tco7Tz1LNHncAHyAcA/JuWxSYocWeXtMtFB4zSgwyFwLvBd5KVFMW4+SDSaWw7VSyzijweIvnIYF8AJFrfCD5TGczvXVbObYGWoBjiOIWvejFZ4wxxpgcCc9vEVFkJxPe0aInNCWdoIfyvraN7AiFoFaJ6LUjgPNof+J7LNte3upK4ZFWn5Ytps/yEPBVorr0AziH18wTXL25dSbrPHzTqEXC8iHgI0S+ywfIcxXSis0KAU4LVkkQa51W0L5WAgcR4lPnpT5qnfy/TZKL+SpwH5FXLMHrkGZjjDGm90j4nku0JfwBuTdUNkijSLKiuCwioSlBK7F5ena88+jMxLeEbTFqboL8M2gdRbZdB3yYsMM+SC5453Xv1j7GOqPDuE9va6RFmYRer4YpkhayupeYXTyBKOKwH5FvuzNRabkszGik8NwKaWuhY4mB5ziignJ6nmloNswstKcKj7SVweNEj9+Pk/f4teA1xhhj5g5Fj91GRIC9jKg9si+1NkhqE6S2QBoGnD5LZKY2xPnA57Jn6JwdoHMqs5nE3wiheyFh8/yKWq/2JLZJ+hXrjC7Q6Mdi6rOK6PuWThkofOT2OTmj/qfY+mccuDx7HEuEPO8APA3Yjqg+uAlR5GoNYG1aC28ungPZ8S8HXgy8EHhz9vf6Jds0mlVLQ4pS/kzMHn8D+GNyTA8uxhhjzNwzQS4izskezyaisl4CbE/jsOV6E+KTRKHKcwnv7u+z5SPkdlAnGCO6XCwHVhBdMP5K2B83Ey0hbwDuKWxXJe8lbPoX64wuUDn7qnZ1xLxkhLzkvdAs3yTti7P5QNpEvVFozSiwkJjZWkHcCDqBBiAd94nAPtljN6Lo1gbMPDG0Argf+BMhpC8i+vo9lpy/w1GMMcaY/qQ4TleJCfhnEKHA2xGT8OsStt8IMXH/GJG6dR9wI3AVUXDzemorNcvO6SRVYE1C/K6ifrh0WX6v6X+sM7pA5ewlvm6mLygrZtWLG7RmcosD0jrApoQHej1gLaL68iSRG7yMmFm9l5hdLf6Q0kHGGGOMMf2NQpPrCciF5G1+JsiLSZWhSs29sgHmyoYyZmBw9ebWaZTr6cvaPPXCfiqFdTqNjpkOGBOEqF1GzN7OBuXxaqBx6JAxxhgzOKT2QJpTKftkFdOjzYpiU0KzFx0aivaR7Y7hwjqjwzint3X8hesNvbrOxQGjWJ2xnvhWiHQvZ3SNMcYY0x3ScT2lXrXmuRKbtkOHG/9/O4yrNxtTTprva4wxxpj5jW0CYwYY9+k1xhhjjDHGGDO0OKfXGGOMMcYYY8zQUnWwhjHGGGOMMcaYYcWeXmOMMcYYY4wxQ4tzeo0xxhhjjDHGDC3/C/G0HIgr4sxPAAAAAElFTkSuQmCC',
        word = 'iVBORw0KGgoAAAANSUhEUgAAA70AAABnCAYAAADMkCV4AAAhLklEQVR4nO3deZhsdXng8W9333vZ7oV7ERAQXEE2IxoEwkPGLYhkNCNmYpzgaMZMHMFBTKLJM2biNj6TmMFkokncRqKCUeOjRKOMEpUg44ZKIgoYXMYBg6yK7HBvL/PHe97nnC6qu6vOOd11qur7eZ7zVHd1naXO+VX17z3vb5lZWlpCkiRJkqRJNDvqA5AkSZIkab0Y9EqSJEmSJpZBryRJkiRpYhn0SpIkSZImlkGvJEmSJGliGfRKkiRJkiaWQa8kSZIkaWIZ9EqSJEmSJpZBryRJkiRpYhn0SpIkSZImlkGvJEmSJGliGfRKkiRJkiaWQa8kSZIkaWIZ9EqSJEmSJpZBryRJkiRpYhn0SpIkSZIm1qZRH4AkSYWZFraxNAHHIEmSWmTQK0nqii4Ei104BkmS1CKDXklSF2wCthFB57DZ1lxnJ3BPg2OYA/ZueAwPAPc2OAZJktQyg15J0ijNAQvAccCnqBdwLhTb+Sjwkso2hz2GY4HPDrnv3mN4D/BK4v/rfM1tSZKkFhn0SpK6YDOwo+E29m64/qYWjmFbw/UlSVLLDHolSV2wVCyLDD+zwDztZFaXKsuw2ea2jkGSJLXMoFeS1BUzlWUj1ltpW9XHURyD1M8czcvXAg7WJmkKGfRKkiR13zD91CVJFQa9kiRJ3TVLNPv/ZeDxDN8FIJvrLwFvB26p/C5JU8GgV5IkqbuySfMLgdMbbutjGPRKmkIGvZIkSd13BzFQWg6aNqhqpteB1iRNJYNeSZKk7pujrLfVDXodaE3SVBp2WghJkiRJksaGQa8kSZIkaWLZvFmSpLBEOY/psM1AF4p1Fts+KEmS1IxBryRJYRPRb7KOXG/Plo5FkiS1xKBXkjTtcuqW24F/oH6mdw64smebkiRpxAx6JUnTLpskXws8vaVtLrS0HUmS1JBBryRJpaYDPC5hlleSpE4x6JUkqeRAVJIkTRiDXknjYqZnqWbTqn0w829tNS+tbneGB/f17M3q5e/V1830/L26jJN8/5kNXao8Vs9TPrfI+L3HcdJbJnvLGX1+n8Ry2ZTlWpImnEGvpLpmqD/SbRokOJ0tlnnWv6KZFd9qBXeh8nPb5iinuelysJHXOafzGSYbmuuOQ6CwUWV6WP2CsrwW63FO8zM3qgAvPxdN5PlZTe93yzDlOtcdZD+DWqlOluejadP73MemYlt1WzUsNlhXkkbCoFdSXUtEZXG9ZCVvgbKCdQTwM8AxwKHA/sAexevuBW4DbgKuAD7KgzPCvbLiCmXltTdgmQH2BR4KHAAcXDzuB+wAtgLbgN0oK5SLxLm5D7gL+AlwK3ADcF2x3ADs7NlXrtuVCuUccSx5TrYAjwN+lrgWhwDbgc3ALuAO4n19nxjF+FvAnT3b6/IAT+tdpgdVvfmS5aFfULY38Rk4sLLsR5TXbcWyB2W5hHh/9wP3EKNV3wbcSFkury/+Vt1X9abHRljv/eRnPs/tJuI75QnAUcR3yw6ivC8Qn+GbgB8AVwHfJM5ZnqO2yvVKZS+fv6+Ffdy2yn4kaWIZ9EoaVmYIHga8hHrTuywW2/k68EkenHXISuQC8BjgBcDpRMA7yPfWPzFY0NsbYO4HHA4cXSxHAQ8nAt19aCfTAhF03EBUnr8IXFocc1ZG5xg+89Sm6g0HgJOJa3AqcT0G9SPg88CHgIuK7WXWsiuBPWxMmR5G782XrcBhwJFEcHYMUS4PJW46bKm5n14LwM3At4GvEOXyK8Ddxd97y0Xb8pw9n/js5TkdVF63BeAviZtN1e+A3uM/nijXpxE3cQZ1B/Bl4G+I75m7qF+u8/h2B84h5nnuLX/5muOL34f9Hqo20f594BbW/m7sJ6/Hp4ly0aSMS9KGmlla6nprM0kdkwHpScCXGm7rAuBFRCA7z/JK6aHAfwX+PbBXZZ1qc8LewGS+OL4vAE9j9UrZLPBY4ATivfwsEfDuWOV4V2qGvFqAVH1tbzPVqquJCvT7ge8Wz40iM1o9Z08mrsGpPa9Z7Rrk871NVL8BnAt8oPL3hcrjycR1GzbQgbjum4APAmcw/HlbzzI9jAxEDgGeVBzPk4hg9+BV1lupGfKg5TJf269p9/XAp4j39cXiuWz63HYFIq/DZ4BTGm7rCOA7lOW5WiZOBl4NPKtnnUHKdbV1CET291zg7cXvw5a9vObbKYP0rns18CbqlXFJGgkzvZLq2kXZF27YiloGKdWmr7mNBeDXgTcTmdd8fTb3XKvP5dwar8lK5n5EtmKfnr9XA4jegYLayvT2DhqUzSuPAV5FZEb/mKi0V/sXr7essG8r9n9WZd8LlBX+Qfu95rmcIZqO/jXwQiKj9V3ifXfpzmvbZXpYWTYvAJ7a5+8ZlPUbwKppX2Qor0WW/1kio/zSYvkMEexcUrxuvTJ9PyXOZ94UGVSem50sD8YyONubOP4zWT7gXd1yDfAo4G3ALwO/STQRr3OzaonIwD6Elctfb8BdR5MgNcv4vQ2PQZI2XFsVOEnTZ4ayr2DdZa6yrayE/hnwXiIozQAkB14ZNBAZ5HUZKCwQwU41oJirHF/ut80MTGZ7cz9Q9gPeE/gNopns71EGxuv9fb2JOAfHENnOsyiDgrzWdZpV5jnMvsGnETcbnkuZme+KNst0E9mX9AGWZx83olxWy39et/wcPgP4HHAe0SIiM6hty/03WfK8ZMB7AlHu8kZOG+U6+7zPE5npLwBPZPhgPa31ntocyKrJYt1R0tjxi0tSV2SG6xUsD3brVOoHXScr7RlIjLJp4Sxl5nOeMtv6CaLpY51mv4OaK/b5FOAyYrCqbG7eVlCTQf4CMdDShcDLiayc/4uW62K5zL6yi8RNmS8Dx1I/wNsIs0T5+lWib/lRrE+5zsD6EOBioml1ZpAlSR3gF7KkUZslMq3vIvrv7qJ+sDusLvafy+zTEnEung38PdHsMZsKtykD0Z8nBpvat/h9vbq/VEeEfivwSsoRdBW6WC6hzDDPE4HdJcCJdDPw3USUq5cSA07tzvqW6wx89ydu6Gyl/Uy8JKkmg15Jo5QV0z8g+sPtIqa/aWoj+8GulxnKqYCOJyrSWxiumfdactCwI4CPEwOGbUQAU53j9M1EU+db1nmfak8GePsSLREeTbcym3PEKNS/BryDso/yepfrPC9HA/+Dbp0TSZpqfhlLGqUfE33g3kg5SIqWy8D3yURz57Yq0pmF2gv4CGWGd6MydtmveQk4H/g3lAOWqfuqmc0PEOW0K5nNu4jB8N5H2Tpio44rW06cSYy83cUsuCRNHSsXkkYhK6CHAO8ufm4zg7keFdwcsTXnD55fZcnXtJVpzgDjt4jpVtqoSGem9X9S9uHd6Mp5XqetwB/i/6Q66pTLftMb1ZHl8kTgtxl9ZrNanv6M0QTiOSDfDPC64rlxbnEiSRPBCoakUcjg6vnE/LjQ7vdR00puBhIZKGQlNgdjWmt02XxNVoDnaTa1S7Xi/seV7daV2ahTgZfQbpY9A7DegGulQCvfSxvTsUyDLJd5TuuUy7zBlEFwE9lH+/eBA1nfAdcGlWV5kKmnqlOHtbn/JWKk8mPoxjmRpKlmU0JJo5SVw7oV0975Spuozs+bA2lVK6p3ADcCNwG3Ek2z7wbup8y87kbM+/tQ4CDgkcABLJ+WqO7xZnBxMvB0YuqYOvOBZpC5G5Hlzeeayilg1qrcZ0a5us9qdkwPtkg52FfvzYF7if6rNxL9om8jmvfeRzSLnyX6gm8lmiIfDDyCaGWRN5+aTIuVwfM+wMuA11KW1VHrV56qc+z2lsM8z22MmJ2DZr2AuCEwyJzGeTOjy/P0QjeurSQNxaBX0qitVLlcrXLaKyurSwO8tt9+5ommkBkEzANXEfN6Xg5cDfwAuJ3hgsx9iGlSTiGmTfmZyvHWqbxm0HwmEfTWkdMTvYgYcKdpU+kMmHIb1wFXEufrLuK8HlTs61jKgcp6z4EB73I5R/Isy4Od7wBfJcrllcD/JQLdB4bY9p7E4FMnA88DfoE4/3XLZfbN/nXgj4gbQU1bI6yHLOvV8n538fzuxI2gfP9Ns7O57i8Br2Ht740Z4gbZen8OmtT7ct092zgQSdpIBr2Suqi3cjpPZLJuBu4pntuDyFw9lKiEZSUzg4VB5Jydm4t1LiVGSf4ccO0K62TT0NUqpxmw30EEzl8B3gS8kBiteF/qZTYzoD+VqCDfwvDBxQJRuf/dmsdQlfudBT5LZI4/T3mNej2WyHy9grgh4CA//WXWfEvx+5XA3xJTSl1JZHB7VbPsq91IWiKyw1cVyzuBpwJvAR5PvWAvs5gPL7b1Keq1QlhPWdbuJ0Yqvwj4FtFyYxflDarTiTK6B83KZ94IOBI4jPg+WS3bez/wX4jvst7PZX7Gn0v9a5TeTr3vDSr7vbTyuySNBYNeSV1TrWj+b2Jk4S8D1xOV9ardiODvaOApRDB4HBFUrmUG2EFUAN8LXEAEAVXVvoFZwRumopfBcQ4a9R7gCiJA3I/hK6/ZlHRvIrj4MGXmdhAZiPxr4PAa+6/KCvMiMcDWX/TsZ6bntYtElvJ1wF8T5/wkDHz72UGclw8Af0XcSKgGKNX+4tVl0CCzWi4XiSDmXxGft5OpVy6yFcKziaC3S5n7LGMfJ5oaX9PnNT8msuYXETcAzgNOoNlnJJukH8/KQW9e1/uJaY5Wcwj1gt4MopeIAeP+ZYh1V2PQK2lsGPRK6pLsT/dZYu7ey3v+Xs2wLhFNOn9YLBcTFdonE5XVtfrQLQCvIoLdnCN2hrI/Yg4Y1EQGI3kcW4BvAmcRwXyd5p+5zacRQe+w6wK8uHJcTSr0s8AZlMF3Pr9S8JUDLn0HeAZxzeoGWZMo+9X+L+AyIqubck7rYYLb1fZTLZebgTuJa/ktYBvDtwLIFhA/T3mTpwsy4H0j0d8YHtyXGZaPD3AV0SXhUmKgvbrlM7f9ROD9A7x+pTpZ3qzao8Yx9NqPyG4P0sd4Jfn9KEljw0qGpC6o9l98AxEQXV78noP3ZKai2n+3OnJtVhgvI5oQr1Qpy4rorcCfEAFv7qONkZZXs7M41guJ4KJOxTPPxXHF78Nk9xaJ/rVPowzw68hA4g1EwLuFwaZpWiSakm4imkA/j2iynn+bdlm+/5wIeHub+Lc11VCvvCbXAx+kbFEwjAyQDycGy6o7MFabspy+mXKArQzIq1M3Vad9yv79dxHdEe6jfv/kPCdHFo9rbWO16aba+l5aax+DLH5WJY2dUf9DkiQoM7y/B7yesrKf2daVKvu9lVVYHiisJZuJbmRFLivQlxa/D7vfrEg/GtjO4Bm5PCdPJ0byzX6jw8qbE1cB/73Ybr8+pqvJKZJuJPox5g0Hhd7gbKPMAJ+p/DzsuotENvKxNbfRpgx4v0T0X89M+SCft7wJcA3wSerdBIDy/T+sso0uNfuWpKlh0Ctp1LJyej5wLpFlWa2J7CDbG3TdtTKTVb1Z5d65TzNQGWSZA24YcL/9jgOi3/IhPc8N4heKxyZB5gwR8OZAYHW2NU+ci/cD36Y709x0QWYhBzFIuRykbGbT3puK7dYdXRzgMZVjG5UMMl9e/F5nLt4Zon9yk2MAeAgxOrQkaUQMeiWNUvaVuwE4hzK71YWsXzWQqDatzqxyLgssby651rKzeO2dDY4tBw06qPh9kOAig8zjK++vzn7niIFw/o76GbA0WxzXX1W2r9Vls/Rqk/y1yuUgZXMX5YjjTR3awjaayNYInwD+kXojSWfrkquL35sMtrYNp/mRpJFyICtJo5T9/t5EVLY30XzwqCZ6B7Kq2oeozB9SPB5EZHC2E82F9yCy1Jk1W20fS5RZ2jqV6bwpcEBlm6vJvsMHEc2iB1mnn7xJ8WliJO2m09LkOf4kMb/rHM2nUZpE1emIelsy7EE0nz20WA4mBivaQRlsbWHw+au3VfZZ10OLx1HdvMpjfxf130ce+4+Ifr17UL9sbqYchKqL8xdL0sQz6JU0KktERfwWYgTlplnDJqrTCmXQ/XBiZOGTiRFcDyOCibYDsjrby0rz9iH38Wj6zwM6qFznEtaeq3gQGfR+t1iOosxiK+SNhfxs7ABOJKYYOh44AjiQck7fUcrrtn2Ex5A3Zm4C/g/LR6mu405iUKsmIyfPEYGvJGlEDHoljcoC8R30CSLL2zRrWFc1qNgOnA48n5h6ZWuf1/drfl03gGzaxWTQJpN5fI8qHrOZ8rAyY/xNmgcTKc//NyiDXrvelE2Xs6nuacCvEX2yD+rz+upIxGlU5XKvhus3ke//cuBumk3NAzEt2j2VbY/qnEqSGjDolTQqWXn8NO1kDevIgGsbMeDNmSzvj5gBbrXS2qRvX9uGzR5lk+q68wPPAD8m+vTW3U6vvO7XtrCtSVG9AXQG8DuUU1RB2fy+Ordsl4KqUWY1s0xeUTw2DXp3Ec2bJUljzKBX0ihk0+adROW0razhMDKweBbwp5TTrGSwkQNZddmwgc4Ba79kRRn03kSzQbhW8sPicdqbNme5PAp4K3BK8XxmcqsjLnfVqEdthuY3UTJ4zsHnJEljzKBX0ihkAHUD5dQ9GzW4S7X/7muA/1Y8P89wc/yOk2H7AK+2jTsor18b1yy3cWsL2xp3OZDbc4D3EYOn5dyuXQ5yuyTP04+Kx6ZTcy1RzkPtAFSSNKYMeiWNQlYebyCyKE2bIA5jjggszgVeRRlUTMP3YXUE2bqyf2PeOGjL3cXjtGZ6s1z+KvAh4jzMMx3lsi3VmzF3VJ5ryqm0JGnMeedY0ijdUjxuVKCTgcXZRMC7i+43FW1TGwHUrrVfUssop6oatWzSfAIxkjlEoGXAW88CMQBVWwx6JWnM+Q9V0ihk9mU9+oauJOfffRzwJ5SjR7cx7U5Wimd6HlczisG72sh6rdcNgmm58dArM5N7AucTUw8t0LyZffaTr444PGh5G/drsUi7rRAMeiVpzBn0ShqlHCBmI4K/nM7lXCKwmG+435xKZpwyxZn9ahL87t7CNvrZbZ2223XZTPwcYs7dpk2aM9Cd1P7pG6mtfuuSpBEz6JU0ShvZj3cBOJGY77RJ09EMnjOguBb4OnAVMZXP7cD9rPze8lh+BXgZ7WT11pLB/V0tbGtb8dh2MLCj5e2Ngxni+u9NBL05OnNd1bJ0I/A14ErgOmKgsHtZOQOa5fJI4G3Un5NWkqTOMeiVNA2y8v7i4nGResFFBnqzwMeBtwBfoF4/1yN6trkRftJg3TyHDyEy5TtpJxOW2z2weJymzFr2MX8WcBDNboDkulcAbwYuJm7ADOvmmvuXJKmzDHolTbocBXc34JnFc3UD3lzOBN5d+dscZfC2VtCW09JsW+N16+HGButWg9P9KaeaasujW97eOMiy8hzKslXHIlEG/xx4JeVNmGHKZWZ6t9c8BkmSOsugV9Kky2zkkcAjqN+ENNc7hwh4N1EOFjTMoDnZpHVrjWOoKwOe/1c5hmHNEO91D+BwIuhtY9qibAb+uAbHNo6yHGwhRm2uOxdvZng/TJTNnH5rgeGvzQLltFY2b5YkTYxxGXxFkurK77ljKAO3YWVz6CuJbFo1qBg2O5evf2SN46gr9/kDyqxgHXnufq54bBoU5fXYDhxbPDct/5fy3B0KHNLz3KDyRsy9wO9SBs7zDF8uc9+PKB4dsViSNDGmpXIhSY8qHus0Ic0A4G8rzzVpijoLPKH4fSO+h6uZ3pt7nhtGBka/WDw2DYxmi22eRPQVXmR6sov5Ph8GbKbee891vgJcT5k9buJJDdeXJKlzDHolTYsDGqybwci3i8e6AW9+5x4JHE3z0XoHlfu5G7i6eK5OwDpXbOskYiCu6ijWTY7thQ2OadztXzzWKVO5zj9Tv3k0lMHyZuDU4jnrB91T94ZGdZ5mu7VJmkr+U5M06TIw2KuFbT2w9ktWNUscz29QNpHeKPl9f1nxWDdwz+Dot2jW73OWCHIfA5xOOwH0OMnz1ka5vJ9mo17nzYxnEtej7ujmWh9ZVnau+qrV5Q2l7T3blKSp4D81SdOiSSUvA4oDiu3U2Vb2tXwE8J/Y+CAv38Nnise6+54jKtAvJvrhzlMve5SB1puIwZOmqWlzVRvvOVsxNGmyPgu8vsF2tP6azLOdQW+ObTCNnzVJU8ygV9Kky8rdvS1s62TqBxZ5HO8ipiva6CBvodjfFcB3qD+oVx7zbsD5RKZymMB3hsgU7yKC/1+h2fy0465Jucz/4SdQ3kQYVk6h9QfAcUz3tei62xqsm5/b51FOj7WJuNbZt36QRZLGkkGvpGlxS4N1M6A4HTiI4YK8DCAWgLcQfSZHFVjMEcHmh4vf6/ahzamKHg98jGgyOV88368iPVs8l9M87SL68b6t2M40/i/KAPXW4rFu64FF4LHAs4uftwyx7ibiWrwAeAPTey3Gxb8Uj3XKSrbQeArw28S1ni8eF1k+D/lqiySNJf+5SZoW3y8em8xRuw9wHmVT5bUCvAwONwPvIOZRnWd0mbQMct9H9E+umx2kWHcBOAX4ItEfdJH+Femcy3geeCgR/J9PnJ88d9Mmz/sPicBzlvrXYgl4KzH90U6i7GX5q2bpsmxmADQPvAy4gLIf7zRei66rTjkG9etuWcb+FPg08JvAiUSXi/2AHSss24vHfbB8SBpTjuInadJloPdNmg3Qk4HCLwIXAS8Hvtfndb2By9OJfqvHE4HfKL93c47e7wEfBc6gWdY5A9+jiUr054ELga8CNxBNdzcRFeojiSz3c4kRi/M8TWslOt//9cB1wGHUGxgss70PB/4BeEnxuNo+Ia7H64B/V9nvtF6Lrsvr9l1iBPat1B9EboZy0LJnFs/dT9wEWyubezvwRODOynYkaSwY9EqadFk5vJbI9h5O/eA3M7enAf9IBI4XEVMZ3UpkzvYk5l49kQjwnlqs26W+kjPAHxL9+zLbWzfgyZsBM0TTyacUz99HZB1niX6/1fPdpXMxKjmQ2S7gyzQbNbk6EvYlRJm8EPgGcCMR0GwBDiSapD8b+CVgd8prZ8DbXXmNbgauIfpwN/nM5hRVWQZ3L5a12BJA0tgy6JU06XLAll3AJ4DfoXnGd4EYjOo/FMsikYHJPpV79uy/d6TmUWY5M+C8GngncDb1R2BOeS6rFek9ioU+f+sX8E7jNDl5/T9C9HFu8v4z8J0FnlUsEOUyr+/WnnX63XyYxuswDuaI63gJEfQ2vU79vo9WkgH2rgb7k6SR8h+bpGmQTZzPoxxwqYnMjmb/1Vlgb6Lv2549f8u+lFWjzqwtEcf0GqJPaWZrm8q+zNn0sbpU/9ZrWgOtLB8XE60Q6o6onao3H3IO6K1Eudza87d+U2ZlubDZavdkufgI5XVqy6AjN5vllTS2prGSIWn6ZF/Wa4C/oRyIqokZyoGsegO86t+qclCnO4mm0XlsGy2bS/6UGMwmg602g51BK8sZ8H6N6cskZeD5APBHNA96UzWb3jvybv6t95pkAP7h4njULfk5uQL4AmVXC0nSAAx6JU2LDEZfDdxB2Ry0DYMGeJllPhv4u+K5UQS9UA6q9ffAaynna91IeT4+CbyCckqjaZItBd5L9O3dRLvBzKDlcg54D/B6BuvfqY2X1/D1xeO0fVYkqTaDXknTIjMlPwTOpMyUbFTFcRcxddG7iCli9t+g/a4mA983EgHPZjYu25r9TP+ZmCd2nukcETbf7wLwYqIVQJs3ZNaS1+HrxOci+2FP23UYB9kH+xLg3ZRjFUiS1mDQK2maZKXxQ8AbiCBvvQPf7N+7mQh2X8rGBjWrWaLMNP5H4IPEcc6zvudkF2XA+0wi0Ntz1TUmWza/v5ZyCqGNaL6a1+FKYkTnncRAbOquLCvnEFOE5Y2qLnyfSFJnGfRKmjaZ3Xw9keHMwZXWI8DIfpKbgL8EXkRUUtvuP9tEtR/yGcRxrtc5WSy2uRn4IjGH8fXFvja6aXXXZLn8FPBviX61OWJv26rX4TLgGcR0OOv1OVB7clyA+4hppy4krmOOU7CRrVckaWwY9EpqoncApzrLKGQfxtcSAzndSzmCcdNKY2ZPMyNzH/Byoh9v73duV85fbiv7G59FTHXT1jlZpOy/Owe8AziFmEN2S2XbXTgfozyGbGr8MeKGwPcop5JqI5jpdx1OJeaY3lzZ/qivw6j3Pw7HMwPcRdwgOYu4eZSD5+XNiwyC8/sob7Z15X1I0oYx6JVUVw6OM8uDB3Jaa9lMmQEdlWzqfB7wc8S0MRkMZOYxK4srVfayIrjI8imK5optXQycBPwFy0d5hvK85bmoc/76zXdbVx5bBkMnEoNt1TknGShnlnKWuNZXAacTlfT7Wd6EN9/bHKMrT10o0xn4fom4Bm+nvElTDWaqAUyvarnsdx2uBp5LXIcHWN7cvsk52EQ756C6nWH23/uZakvXjgfKwHeG+LweS/TJvpS40ZZThOVo3bPUu6a970OSxtIoK5ySxts8cHvNdTPgvKu9w2l0HN8CTiP6Nf5nIgvZ7/ux2m8uK4T5c95EvA/4HPA2oqkqxT56m43eR5y/PIY6x33vkOutZamy7WuA5xBNX88mMoL9RvWtnpNqpbrqq8TAOxcQwW5mkDMbDtEv8XbKyvww8pjvHHK9Xl0p0xnk/gR4GXFj5mzieuzo8/pq8NtbLqsuL7b1fsrAqPc6NDkHOVjcHTXXT3cWx1B3/uZdtNtM+6cdO56U13yOOMZ3FssjgeOAJwJHAgcD+wLbgN2on/DIz6ckjZ2ZpSW/vyTVMgfsTb0gJdd5gPYDtzpmWR44HEkEe08FHkdUGrf2WW+eCHKuI7KYlxEjq36/+HsGIP0GmdmNGLypyfm7jwgi10NWjPPYDyPOydOIrNJK5+Re4BZikKovEFMifa3y9343ACBuMmyj2fnYCdwz5LpVXSvTeTMlz9fBlNfgCURws43+zebvBn4EfJvoP/054J8qr1npOrRxDnYV+69rL8pm78McQ75+iQic2xrcaRvldFpdOJ5+spXESs3gNxHfOdVs9aDyfeQc41YcJY0dg15JKmUT5GrldDOwH3AAUfnNEZ8fILIrtxIZuarMeE7CoEArnZP9Kc9JzvF7D3E+buXBwXhmFf2nM7yVylOWy32IgGaJCPzvIq7Bj3nwQFheh8lXbXGRn12vt6SpZtArqYk2+ql18Uso+79lc99BZJ/LbC46iHE6f8Oek3z9uJ2PLhzDSjKbN+nlctT779W146mjrT7Fo34fklSLQa8kra7aP7K34jito5qudE6WKo/Tdk422iDlErwOkiQZ9EqSJEmSJpdTFkmSJEmSJpZBryRJkiRpYhn0SpIkSZImlkGvJEmSJGliGfRKkiRJkibW/wcbS/nAkMVKCQAAAABJRU5ErkJggg=='
    }
    local cache = { }
    local function load_icon(name)
        if cache[name] ~= nil then
            return cache[name]
        end
        local body = raw[name]
        if body == nil then
            return nil
        end
        local ok, data = pcall(base64.decode, body)
        if not ok or data == nil then
            return nil
        end
        local ok2, tex = pcall(renderer.load_png, data, 32, 32)
        if not ok2 or tex == nil then
            return nil
        end
        cache[name] = tex
        return tex
    end
    local wordmark_cache = nil

    function icon_textures.wordmark()
        if wordmark_cache ~= nil then
            return wordmark_cache or nil
        end
        local out = { }
        local names = { 'wings', 'word' }
        for i = 1, #names do
            local name = names[i]
            local body = wordmark_raw[name]
            if body == nil then
                wordmark_cache = false
                return nil
            end
            local ok, data = pcall(base64.decode, body)
            if not ok or data == nil then
                wordmark_cache = false
                return nil
            end
            local ok2, tex = pcall(renderer.load_png, data, 957, 103)
            if not ok2 or tex == nil then
                wordmark_cache = false
                return nil
            end
            out[name] = tex
        end
        wordmark_cache = out
        return out
    end
    function icon_textures.get(name)
        return load_icon(name)
    end

    function icon_textures.load(name)
        return load_icon(name)
    end
    function icon_textures.draw(name, x, y, size, alpha, r, g, b)
        local tex = load_icon(name)
        if tex == nil then
            return false
        end
        local ok = pcall(renderer.texture, tex, x, y, size, size,
            r or 255, g or 255, b or 255, alpha or 255, 'f')
        return ok
    end

end
local software do
    software = { }
    software.ragebot = {
        weapon_type = ui.reference('Rage', 'Weapon type', 'Weapon type'),
        aimbot = {
            enabled = { ui.reference('Rage', 'Aimbot', 'Enabled') },
            double_tap = { ui.reference('Rage', 'Aimbot', 'Double tap') },
            force_body_aim = ui.reference('Rage', 'Aimbot', 'Force body aim'),
            minimum_hit_chance = ui.reference('Rage', 'Aimbot', 'Minimum hit chance'),
            minimum_damage = ui.reference('Rage', 'Aimbot', 'Minimum damage'),
            minimum_damage_override = { ui.reference('Rage', 'Aimbot', 'Minimum damage override') }
        },
        other = {
            quick_peek_assist = { ui.reference('Rage', 'Other', 'Quick peek assist') },
            duck_peek_assist = ui.reference('Rage', 'Other', 'Duck peek assist')
        }
    }
    software.antiaimbot = {
        angles = {
            enabled = ui.reference('AA', 'Anti-aimbot angles', 'Enabled'),
            pitch = { ui.reference('AA', 'Anti-aimbot angles', 'Pitch') },
            yaw_base = ui.reference('AA', 'Anti-aimbot angles', 'Yaw base'),
            yaw = { ui.reference('AA', 'Anti-aimbot angles', 'Yaw') },
            yaw_jitter = { ui.reference('AA', 'Anti-aimbot angles', 'Yaw jitter') },
            body_yaw = { ui.reference('AA', 'Anti-aimbot angles', 'Body yaw') },
            freestanding_body_yaw = ui.reference('AA', 'Anti-aimbot angles', 'Freestanding body yaw'),
            edge_yaw = ui.reference('AA', 'Anti-aimbot angles', 'Edge yaw'),
            freestanding = { ui.reference('AA', 'Anti-aimbot angles', 'Freestanding') },
            roll = ui.reference('AA', 'Anti-aimbot angles', 'Roll')
        },
        fake_lag = {
            enabled = { ui.reference('AA', 'Fake lag', 'Enabled') },
            amount = ui.reference('AA', 'Fake lag', 'Amount'),
            variance = ui.reference('AA', 'Fake lag', 'Variance'),
            limit = ui.reference('AA', 'Fake lag', 'Limit'),
        },
        other = {
            slow_motion = { ui.reference('AA', 'Other', 'Slow motion') },
            on_shot_antiaim = { ui.reference('AA', 'Other', 'On shot anti-aim') },
            leg_movement = ui.reference('AA', 'Other', 'Leg movement'),
            fake_peek = { ui.reference('AA', 'Other', 'Fake peek') }
        }
    }
    software.visuals = {
        effects = {
            remove_scope_overlay = ui.reference('Visuals', 'Effects', 'Remove scope overlay')
        }
    }
    software.misc = {
        miscellaneous = {
            draw_console_output = ui.reference('Misc', 'Miscellaneous', 'Draw console output')
        },
        settings = {
            menu_color = ui.reference('Misc', 'Settings', 'Menu color'),
            dpi_scale = ui.reference('Misc', 'Settings', 'DPI scale')
        }
    }
    function software.get_dpi()
        local matched = string.match(
            ui.get(software.misc.settings.dpi_scale), '(%d+)%%'
        )
        if not matched then
            return 0
        end
        return matched * 0.01
    end
    function software.get_color(to_hex)
        if to_hex then
            return utils.to_hex(ui.get(software.misc.settings.menu_color))
        end
        return ui.get(software.misc.settings.menu_color)
    end
    function software.get_override_damage()
        return ui.get(software.ragebot.aimbot.minimum_damage_override[3])
    end
    function software.get_minimum_damage()
        return ui.get(software.ragebot.aimbot.minimum_damage)
    end
    function software.is_freestanding()
        return ui.get(software.antiaimbot.angles.freestanding[1])
            and ui.get(software.antiaimbot.angles.freestanding[2])
    end
    function software.is_slow_motion()
        return ui.get(software.antiaimbot.other.slow_motion[1])
            and ui.get(software.antiaimbot.other.slow_motion[2])
    end
    function software.is_double_tap_active()
        return ui.get(software.ragebot.aimbot.double_tap[1])
            and ui.get(software.ragebot.aimbot.double_tap[2])
    end
    function software.is_override_minimum_damage()
        return ui.get(software.ragebot.aimbot.minimum_damage_override[1])
            and ui.get(software.ragebot.aimbot.minimum_damage_override[2])
    end
    function software.is_on_shot_antiaim_active()
        return ui.get(software.antiaimbot.other.on_shot_antiaim[1])
            and ui.get(software.antiaimbot.other.on_shot_antiaim[2])
    end
    function software.is_duck_peek_assist()
        return ui.get(software.ragebot.other.duck_peek_assist)
    end
    function software.is_quick_peek_assist()
        return ui.get(software.ragebot.other.quick_peek_assist[1])
            and ui.get(software.ragebot.other.quick_peek_assist[2])
    end
end
local event_system do
    event_system = { }
    local function find(list, value)
        for i = 1, #list do
            if value == list[i] then
                return i
            end
        end
        return nil
    end
    local EventList = { } do
        EventList.__index = EventList
        function EventList:new()
            return setmetatable({
                list = { },
                count = 0
            }, self)
        end
        function EventList:__len()
            return self.count
        end
        function EventList:set(callback)
            if not find(self.list, callback) then
                self.count = self.count + 1
                table.insert(self.list, callback)
            end
            return self
        end
        function EventList:unset(callback)
            local index = find(self.list, callback)
            if index ~= nil then
                self.count = self.count - 1
                table.remove(self.list, index)
            end
            return self
        end
        function EventList:fire(...)
            local list = self.list
            for i = 1, #list do
                list[i](...)
            end
            return self
        end
    end
    local EventBus = { } do
        local function __index(list, k)
            local value = rawget(list, k)
            if value == nil then
                value = EventList:new()
                rawset(list, k, value)
            end
            return value
        end
        function EventBus:new()
            return setmetatable({ }, {
                __index = __index
            })
        end
    end
    function event_system:new()
        return EventBus:new()
    end
end
local ui_callback do
    ui_callback = { }
    local lookup = { }
    function ui_callback.set(item, callback, force_call)
        if lookup[item] == nil then
            local list = { }
            ui.set_callback(item, function()
                for i = 1, #list do
                    list[i](item)
                end
            end)
            lookup[item] = list
        end
        local index = contains(lookup[item], callback)
        if index == nil then
            table.insert(lookup[item], callback)
        end
        if force_call then
            callback(item)
        end
        return item
    end
    function ui_callback.unset(item, callback)
        local list = lookup[item]
        if list == nil then
            return
        end
        local index = contains(list, callback)
        if index ~= nil then
            table.remove(list, index)
        end
        return item
    end
end
local ragebot do
    ragebot = { }
    local item_data = { }
    local ref_weapon_type = ui.reference('Rage', 'Weapon type', 'Weapon type')
    local e_hotkey_mode = {
        [0] = 'Always on',
        [1] = 'On hotkey',
        [2] = 'Toggle',
        [3] = 'Off hotkey'
    }
    local function get_value(item)
        local type = ui.type(item)
        local value = { ui.get(item) }
        if type == 'hotkey' then
            local mode = e_hotkey_mode[value[2]]
            local keycode = value[3] or 0
            return { mode, keycode }
        end
        return value
    end
    function ragebot.set(item, ...)
        local weapon_type = ui.get(ref_weapon_type)
        if item_data[item] == nil then
            item_data[item] = { }
        end
        local data = item_data[item]
        if data[weapon_type] == nil then
            data[weapon_type] = {
                type = weapon_type,
                value = get_value(item)
            }
        end
        ui.set(item, ...)
    end
    function ragebot.unset(item)
        local data = item_data[item]
        if data == nil then
            return
        end
        local weapon_type = ui.get(ref_weapon_type)
        for k, v in pairs(data) do
            ui.set(ref_weapon_type, v.type)
            ui.set(item, unpack(v.value))
            data[k] = nil
        end
        ui.set(ref_weapon_type, weapon_type)
        item_data[item] = nil
    end
end
local override do
    override = { }
    local item_data = { }
    local e_hotkey_mode = {
        [0] = 'Always on',
        [1] = 'On hotkey',
        [2] = 'Toggle',
        [3] = 'Off hotkey'
    }
    local function get_value(item)
        local type = ui.type(item)
        local value = { ui.get(item) }
        if type == 'hotkey' then
            local mode = e_hotkey_mode[value[2]]
            local keycode = value[3] or 0
            return { mode, keycode }
        end
        return value
    end
    function override.get(item)
        local value = item_data[item]
        if value == nil then
            return nil
        end
        return unpack(value)
    end
    function override.set(item, ...)
        if item_data[item] == nil then
            item_data[item] = get_value(item)
        end
        ui.set(item, ...)
    end
    function override.unset(item)
        local value = item_data[item]
        if value == nil then
            return
        end
        ui.set(item, unpack(value))
        item_data[item] = nil
    end
end
local logging do
    logging = { }
    local SOUND_SUCCESS = 'ui\\beepclear.wav'
    local SOUND_FAILURE = 'resource\\warning.wav'
    local play = cvar.play
    function logging.log(msg) end
    function logging.success(msg)
        play:invoke_callback(SOUND_SUCCESS)
    end
    function logging.error(msg)
        play:invoke_callback(SOUND_FAILURE)
    end
end
local localdb do
    localdb = { }
    local BASE64_KEY = 'BqvbCHsU5NwhxAzGKjFgytIT0oXlurekOdS8ZiPVaEnR7219Q6mM3DfLW4YpcJ+/='
    local PATH = '.'
    local FILE = PATH .. '\\radiant_.dat'
    local store = { }
    local function read_file()
        local ok, contents = pcall(readfile, FILE)
        return ok and contents or nil
    end
    local function write_file(str)
        local ok, result = pcall(writefile, FILE, str)
        return ok and result ~= false
    end
    local function encode_data(data)
        local ok, result = pcall(
            json.stringify, data
        )
        if not ok then
            return false, result
        end
        ok, result = pcall(
            base64.encode, result, BASE64_KEY
        )
        if not ok then
            return false, result
        end
        return true, result
    end
    local function decode_data(data)
        local ok, result = pcall(
            base64.decode, data, BASE64_KEY
        )
        if not ok then
            return false, result
        end
        ok, result = pcall(
            json.parse, result
        )
        if not ok then
            return false, result
        end
        return true, result
    end
    local function write_storage(data)
        local ok, result = encode_data(data)
        if not ok then
            logging.error(
                'Unable to encode data'
            )
            return false
        end
        return write_file(result)
    end
    local function parse_storage()
        local content = read_file()
        if content == nil then
            if not write_storage { } then
                logging.log 'Unable to create db'
            end
            return { }
        end
        local ok, result = decode_data(content)
        if not ok or type(result) ~= 'table' then
            logging.error 'Unable to decode db; preserving the original file'
            return { }
        end
        return result
    end
    local M = { } do
        function M:__index(key)
            return store[key]
        end
        function M:__newindex(key, value)
            store[key] = value
            write_storage(store)
        end
    end
    store = parse_storage()
    setmetatable(localdb, M)
end
local config_system do
    config_system = { }
    local BASE64_KEY = 'bjW9MagJsut5xDz36Hvl74nC8Eoy0GIUVX2NLQepckFfrBYOhRZKAwmSqidP1T+/='
	local HOTKEY_MODE = {
        [0] = 'Always on',
        [1] = 'On hotkey',
        [2] = 'Toggle',
        [3] = 'Off hotkey'
    }
    local item_list = { }
    local item_data = { }
    local export_callbacks = { }
    local function get_item_value(item)
        if item.type == 'hotkey' then
            local _, mode, key = item:get()
            return { HOTKEY_MODE[mode], key or 0 }
        end
        return { item:get() }
    end
    local function get_key_values(arr)
        local list = { }
        if arr ~= nil then
            for i = 1, #arr do
                list[arr[i]] = i
            end
        end
        return list
    end
    function config_system.push(tab, name, item)
        if item_data[tab] == nil then
            item_data[tab] = { }
        end
        local data = {
            tab = tab,
            name = name,
            item = item
        }
        if item_data[tab][name] ~= nil then
            client.error_log(string.format(
                'config collision: [ %s, %s ]',
                tab, name
            ))
        end
        item_data[tab][name] = item
        table.insert(item_list, data)
        return item
    end
    function config_system.on_export(callback)
        table.insert(export_callbacks, callback)
    end
    function config_system.encode(data)
        local ok, result = pcall(
            json.stringify, data
        )
        if not ok then
            return false, result
        end
        ok, result = pcall(
            base64.encode,
            result,
            BASE64_KEY
        )
        if not ok then
            return false, result
        end
        return true, string.format(
            '[radiant] %s_', result
        )
    end
    function config_system.decode(str)
        local data = type(str) == 'string' and str:match('%[radiant%] (.-)_')
        if data == nil then
            return false, 'Invalid config'
        end
        local ok, result = pcall(
            base64.decode,
            data,
            BASE64_KEY
        )
        if not ok then
            return false, result
        end
        ok, result = pcall(
            json.parse, result
        )
        if not ok then
            return false, result
        end
        return true, result
    end
    function config_system.import(data, categories)
        if type(data) ~= 'table' then
            return false, 'config is not a table'
        end
        local features = data.Features
        if type(features) == 'table' then
            local old_mode = features['legit_aa.mode']
            if features['legit_aa.enabled'] == nil and type(old_mode) == 'table' and type(old_mode[1]) == 'string' then
                features['legit_aa.enabled'] = {old_mode[1] ~= 'Off'}
            end
            local fixes = features['legit_aa.fixes']
            if type(fixes) == 'table' and type(fixes[1]) == 'table' then
                for i, name in ipairs(fixes[1]) do
                    if name == 'Generic' then fixes[1][i] = 'General'
                    elseif name == 'Bombsite' then fixes[1][i] = 'Bomb' end
                end
            end
        end
        local keys = get_key_values(categories)
        for category, values in pairs(data) do
            if categories == nil or keys[category] ~= nil then
                local items = item_data[category]
                if items ~= nil then
                    if type(values) ~= 'table' then
                        return false, 'invalid section: ' .. tostring(category)
                    end
                    for name, value in pairs(values) do
                        if items[name] ~= nil and type(value) ~= 'table' then
                            return false, 'invalid value: ' .. tostring(name)
                        end
                    end
                end
            end
        end
        local failed = 0
        for category, values in pairs(data) do
            if (categories == nil or keys[category] ~= nil) and item_data[category] ~= nil then
                local items = item_data[category]
                for name, value in pairs(values) do
                    local item = items[name]
                    if item ~= nil then
                        local ok = pcall(item.set, item, unpack(value))
                        if not ok then failed = failed + 1 end
                    end
                end
            end
        end
        if failed > 0 then
            return false, tostring(failed) .. ' settings could not be applied'
        end
        return true
    end
    function config_system.export(categories)
        local list = { }
        local keys = get_key_values(categories)
        for k, v in pairs(item_data) do
            if categories ~= nil and keys[k] == nil then
                goto continue
            end
            local values = { }
            for m, n in pairs(v) do
                values[m] = get_item_value(n)
            end
            list[k] = values
            ::continue::
        end
        for i = 1, #export_callbacks do
            export_callbacks[i](list, categories)
        end
        return list
    end
end
local menu do
    menu = { }
    local event_bus = event_system:new()
    local Item = { } do
        Item.__index = Item
        local function pack(ok, ...)
            if not ok then
                return nil
            end
            return ...
        end
        local function get_value_array(ref)
            return { pack(pcall(ui.get, ref)) }
        end
        local function get_key_values(arr)
            local list = { }
            for i = 1, #arr do
                list[arr[i]] = i
            end
            return list
        end
        local function update_item_values(item, initial)
            local value = get_value_array(item.ref)
            item.value = value
            if initial then
                item.default = value
            end
            if item.type == 'multiselect' then
                item.key_values = get_key_values(unpack(value))
            end
        end
        function Item:new(ref)
            return setmetatable({
                ref = ref,
                type = nil,
                list = { },
                value = { },
                default = { },
                key_values = { },
                callbacks = { }
            }, self)
        end
        function Item:init(...)
            local function callback()
                update_item_values(self, false)
                self:fire_events()
                event_bus.item_changed:fire(self)
            end
            self.type = ui.type(self.ref)
            local can_have_callback = (
                self.type ~= 'label' and
                self.type ~= 'unknown'
            )
            if can_have_callback then
                update_item_values(self, true)
                pcall(ui.set_callback, self.ref, callback)
            end
            if self.type == 'multiselect' or self.type == 'list' then
                self.list = select(4, ...)
            end
            if self.type == 'button' then
                local fn = select(4, ...)
                if fn ~= nil then
                    self:set_callback(fn)
                end
            end
            event_bus.item_init:fire(self)
        end
        function Item:get(key)
            local have_update_callback = (
                self.type ~= 'hotkey' and
                self.type ~= 'textbox' and
                self.type ~= 'unknown'
            )
            if not have_update_callback then
                return ui.get(self.ref)
            end
            if key ~= nil then
                return self.key_values[key] ~= nil
            end
            return unpack(self.value)
        end
        function Item:set(...)
            ui.set(self.ref, ...)
            update_item_values(self, false)
        end
        function Item:update(...)
            ui.update(self.ref, ...)
        end
        function Item:reset()
            pcall(ui.set, self.ref, unpack(self.default))
        end
        function Item:set_enabled(value)
            return ui.set_enabled(self.ref, value)
        end
        function Item:set_visible(value)
            return ui.set_visible(self.ref, value)
        end
        function Item:set_callback(callback, force_call)
            local index = contains(self.callbacks, callback)
            if index == nil then
                table.insert(self.callbacks, callback)
            end
            if force_call then
                callback(self)
            end
            return self
        end
        function Item:unset_callback(callback)
            local index = contains(self.callbacks, callback)
            if index ~= nil then
                table.remove(self.callbacks, index)
            end
            return self
        end
        function Item:fire_events()
            local list = self.callbacks
            for i = 1, #list do
                list[i](self)
            end
        end
    end

    local function icon_for_control(fn, name)
        return name
    end
    function menu.new(fn, ...)
        local argv, argc = { }, select('#', ...)
        for i = 1, argc do
            argv[i] = select(i, ...)
        end
        if fn == ui.new_button and type(argv[4]) ~= 'function' then
            argv[4] = function () end
        end
        argv[3] = icon_for_control(fn, argv[3])
        local ref = fn(unpack(argv, 1, argc))
        local item = Item:new(ref) do
            item:init(...)
        end
        return item
    end
    function menu.get_event_bus()
        return event_bus
    end
end
local menu_logic do
    menu_logic = { }
    local item_data = { }
    local item_list = { }
    local is_updating = false
    local update_locked = 0
    local update_pending = false
    local pending_item = nil
    local logic_events = event_system:new()
    function menu_logic.get_event_bus()
        return logic_events
    end
    function menu_logic.set(item, value)
        if item == nil or item.ref == nil then
            return
        end
        item_data[item.ref] = value
    end
    function menu_logic.force_update()
        for i = 1, #item_list do
            local item = item_list[i]
            if item == nil then
                goto continue
            end
            local ref = item.ref
            if ref == nil then
                goto continue
            end
            local value = item_data[ref]
            if value == nil then
                goto continue
            end
            item:set_visible(value)
            item_data[ref] = false
            ::continue::
        end
    end
    function menu_logic.lock_updates()
        update_locked = update_locked + 1
    end
    function menu_logic.unlock_updates()
        update_locked = math.max(0, update_locked - 1)
        if update_locked == 0 and update_pending then
            menu_logic.update()
        end
    end
    function menu_logic.update(item)
        pending_item = item or pending_item
        if is_updating or update_locked > 0 then
            update_pending = true
            return
        end
        repeat
            update_pending = false
            local changed_item = pending_item
            pending_item = nil
            is_updating = true
            logic_events.update:fire(changed_item)
            menu_logic.force_update()
            is_updating = false
        until not update_pending
    end
    local menu_events = menu.get_event_bus() do
        local function on_item_init(item)
            item_data[item.ref] = false
            item:set_visible(false)
            table.insert(item_list, item)
        end
        local function on_item_changed(item)
            menu_logic.update(item)
        end
        menu_events.item_init:set(on_item_init)
        menu_events.item_changed:set(on_item_changed)
    end
end
local drag_layout do
    drag_layout = { }
    local function hidden_offset_slider(name)
        return config_system.push('Interface', 'drag_layout.' .. name, menu.new(
            ui.new_slider, 'AA', 'Anti-aimbot angles',
            'draggable layout\n' .. name, -4000, 4000, 0
        ))
    end
    local offsets = {
        watermark = {
            x = hidden_offset_slider('watermark_x'),
            y = hidden_offset_slider('watermark_y')
        },
        hitlogs = {
            x = hidden_offset_slider('hitlogs_x'),
            y = hidden_offset_slider('hitlogs_y')
        }
    }
    local ORDER = { 'watermark', 'hitlogs' }
    local boxes = { }
    local frame = 0
    local active = nil
    local prev_down = false
    function drag_layout.offset(id)
        local o = offsets[id]
        if o == nil then
            return 0, 0
        end
        return o.x:get(), o.y:get()
    end
    function drag_layout.begin_frame(id)
        boxes[id] = nil
    end
    function drag_layout.track(id, x, y, w, h)
        if w == nil or h == nil or w <= 0 or h <= 0 then
            return
        end
        local b = boxes[id]
        if b == nil or b.stamp < frame - 1 then
            boxes[id] = { x = x, y = y, x2 = x + w, y2 = y + h, stamp = frame }
        else
            if x < b.x then b.x = x end
            if y < b.y then b.y = y end
            if x + w > b.x2 then b.x2 = x + w end
            if y + h > b.y2 then b.y2 = y + h end
            b.stamp = frame
        end
    end
    local user32 = nil
    pcall(ffi.cdef, 'short radiant_drag_get_key(int key);')
    pcall(function()
        user32 = ffi.load('user32')
    end)
    local function vk_down(code)
        local ok, state = pcall(client.key_state, code)
        if ok and type(state) == 'boolean' then
            return state
        end
        if user32 ~= nil then
            local ok2, val = pcall(user32.radiant_drag_get_key, code)
            if ok2 then
                local n = tonumber(val) or 0
                if n < 0 then
                    return true
                end
                return n % 65536 >= 32768
            end
        end
        return false
    end
    local function hint_box(b, label)
        local x = math.floor(b.x + 0.5)
        local y = math.floor(b.y + 0.5)
        local w = math.floor(b.x2 - b.x + 0.5)
        local h = math.floor(b.y2 - b.y + 0.5)
        renderer.rectangle(x, y, w, h, 120, 200, 255, 18)
        renderer.rectangle(x, y, w, 1, 120, 200, 255, 190)
        renderer.rectangle(x, y + h - 1, w, 1, 120, 200, 255, 190)
        renderer.rectangle(x, y, 1, h, 120, 200, 255, 190)
        renderer.rectangle(x + w - 1, y, 1, h, 120, 200, 255, 190)
        renderer.text(x, math.max(0, y - 11), 170, 215, 255, 220, '', 0, label)
    end
    client.set_event_callback('paint_ui', function()
        frame = frame + 1
        local ok_menu, menu_open = pcall(ui.is_menu_open)
        if not ok_menu or not menu_open then
            active = nil
            prev_down = false
            return
        end
        local ok_mouse, mx, my = pcall(ui.mouse_position)
        if not ok_mouse or mx == nil then
            return
        end
        local shift = vk_down(0x10)
        local down = vk_down(0x01)
        if active == nil and shift and down and not prev_down then
            for i = #ORDER, 1, -1 do
                local id = ORDER[i]
                local b = boxes[id]
                if b ~= nil and b.stamp >= frame - 1
                    and mx >= b.x and mx <= b.x2
                    and my >= b.y and my <= b.y2 then
                    local ox, oy = drag_layout.offset(id)
                    active = {
                        id = id,
                        smx = mx, smy = my,
                        sox = ox, soy = oy,
                        bx = b.x - ox, by = b.y - oy,
                        w = b.x2 - b.x, h = b.y2 - b.y
                    }
                    break
                end
            end
        end
        if active ~= nil and (not down or not shift) then
            active = nil
        end
        if active ~= nil then
            local sw, sh = client.screen_size()
            local nx = active.sox + (mx - active.smx)
            local ny = active.soy + (my - active.smy)
            nx = math.max(-active.bx, math.min(sw - active.bx - active.w, nx))
            ny = math.max(-active.by, math.min(sh - active.by - active.h, ny))
            offsets[active.id].x:set(math.floor(nx + 0.5))
            offsets[active.id].y:set(math.floor(ny + 0.5))
        end
        prev_down = down
        if shift and ui.is_menu_open() then
            for i = 1, #ORDER do
                local b = boxes[ORDER[i]]
                if b ~= nil and b.stamp >= frame - 1 then
                    hint_box(b, ORDER[i])
                end
            end
        end
    end)
end
local text_anims do
    text_anims = { }
    local function u8(str)
        local chars = { }
        local count = 0
        for c in string.gmatch(str, '.[\128-\191]*') do
            count = count + 1
            chars[count] = c
        end
        return chars, count
    end
    function text_anims.gradient(str, time, r1, g1, b1, a1, r2, g2, b2, a2)
        local list = { }
        local strbuf, strlen = u8(str)
        local div = 1 / (strlen - 1)
        local delta_r = r2 - r1
        local delta_g = g2 - g1
        local delta_b = b2 - b1
        local delta_a = a2 - a1
        for i = 1, strlen do
            local char = strbuf[i]
            local t = time do
                t = t % 2
                if t > 1 then
                    t = 2 - t
                end
            end
            local r = r1 + t * delta_r
            local g = g1 + t * delta_g
            local b = b1 + t * delta_b
            local a = a1 + t * delta_a
            local hex = utils.to_hex(r, g, b, a)
            table.insert(list, '\a')
            table.insert(list, hex)
            table.insert(list, char)
            time = time + div
        end
        return table.concat(list)
    end
    function text_anims.cosmic(str, time, h, s, v, scale)
        local list = { }
        local strbuf, strlen = u8(str)
        local div = 1 / math.max(strlen - 1, 1)
        local col = color()
        local step = 0
        for i = 1, strlen do
            local wave = math.sin((time * 2) + step * 3.4) * 0.5 + 0.5
            col:hsv(0.72 - wave * 0.20, 0.55 + wave * 0.35, 1.0)
            table.insert(list, '\a')
            table.insert(list, col:to_hex())
            table.insert(list, strbuf[i])
            step = step + div
        end
        return table.concat(list)
    end
    function text_anims.astolfo(str, time, h, s, v, scale)
        local list = { }
        local strbuf, strlen = u8(str)
        local div = 1 / (strlen - 1)
        local col = color()
        for i = 1, strlen do
            local char = strbuf[i]
            local angle = (time - math.floor(time)) % 1.0
            if angle > 0.5 then
                angle = 1.0 - angle
            end
            col:hsv(h + angle, s, v)
            local hex = col:to_hex()
            table.insert(list, '\a')
            table.insert(list, hex)
            table.insert(list, char)
            time = time + div * scale
        end
        return table.concat(list)
    end
end
local text_fmt do
    text_fmt = { }
    local function decompose(str)
        local result, len = { }, #str
        local i, j = str:find('\a', 1)
        if i == nil then
            table.insert(result, {
                str, nil
            })
        end
        if i ~= nil and i > 1 then
            table.insert(result, {
                str:sub(1, i - 1), nil
            })
        end
        while i ~= nil do
            local hex = nil
            if str:sub(j + 1, j + 7) == 'DEFAULT' then
                j = j + 8
            else
                hex = str:sub(j + 1, j + 8)
                j = j + 9
            end
            local m, n = str:find('\a', j)
            if m == nil then
                if j <= len then
                    table.insert(result, {
                        str:sub(j), hex
                    })
                end
                break
            end
            table.insert(result, {
                str:sub(j, m - 1), hex
            })
            i, j = m, n
        end
        return result
    end
    function text_fmt.color(str)
        local list = decompose(str)
        local len = #list
        return list, len
    end
end
local const do
    const = { }
    const.teams = {
        'Terrorist',
        'Counter-Terrorist'
    }
    const.crouch_dirs = {
        'Forward',
        'Forward-Left',
        'Forward-Right',
        'Backward',
        'Backward-Left',
        'Backward-Right',
        'Left',
        'Right'
    }
    const.states = {
        'Default',
        'Standing',
        'Moving',
        'Slow Walk',
        'Air',
        'Air-Crouch',
        'Crouch',
        'Move-Crouch',
        'Legit AA',
        'Manual AA',
        'Freestanding',
        'Roll AA',
    }
end
local session do
    session = { }
end
local localplayer do
    localplayer = { }
    local pre_flags = 0
    local post_flags = 0
    localplayer.is_moving = false
    localplayer.is_onground = false
    localplayer.is_crouched = false
    localplayer.body_yaw = 0
    localplayer.sent_packets = 0
    localplayer.duck_amount = 0.0
    localplayer.velocity = vector()
    localplayer.velocity2d_sqr = 0
    localplayer.move_dir = vector()
    local function get_body_yaw(player)
        local entity_info = c_entity(player)
        if entity_info == nil then
            return
        end
        local anim_state = entity_info:get_anim_state()
        if anim_state == nil then
            return
        end
        local eye_angles_y = anim_state.eye_angles_y
        local goal_feet_yaw = anim_state.goal_feet_yaw
        return utils.normalize(
            eye_angles_y - goal_feet_yaw, -180, 180
        )
    end
    local function on_pre_predict_command(cmd)
        local me = entity.get_local_player()
        if me == nil or not entity.is_alive(me) then
            return
        end
        pre_flags = entity.get_prop(me, 'm_fFlags')
    end
    local function on_predict_command(cmd)
        local me = entity.get_local_player()
        if me == nil then
            return
        end
        post_flags = entity.get_prop(me, 'm_fFlags')
    end
    local function on_setup_command(cmd)
        local me = entity.get_local_player()
        if me == nil then
            return
        end
        local is_onground = bit.band(pre_flags, 1) ~= 0
            and bit.band(post_flags, 1) ~= 0
        local velocity = vector(entity.get_prop(me, 'm_vecVelocity'))
        local duck_amount = entity.get_prop(me, 'm_flDuckAmount')
        local velocity2d_sqr = velocity:length2dsqr()
        localplayer.is_moving = velocity2d_sqr > 5 * 5
        localplayer.is_onground = is_onground
        localplayer.pre_flags = pre_flags
        localplayer.post_flags = post_flags
        if cmd.chokedcommands == 0 then
            localplayer.body_yaw = get_body_yaw(me)
            localplayer.sent_packets = (
                localplayer.sent_packets + 1
            )
            localplayer.is_crouched = duck_amount > 0.5
            localplayer.duck_amount = duck_amount
        end
        localplayer.velocity = velocity
        localplayer.velocity2d_sqr = velocity2d_sqr
        localplayer.move_dir = vector(
            cmd.forwardmove, cmd.sidemove, 0
        )
    end
    client.set_event_callback('pre_predict_command', on_pre_predict_command)
    client.set_event_callback('predict_command', on_predict_command)
    client.set_event_callback('setup_command', on_setup_command)
end
local exploit do
    exploit = { }
    local data = { shift = false }
    function exploit.get()
        return data
    end
    client.set_event_callback('run_command', function()
        local me = entity.get_local_player()
        if me ~= nil then
            local tickbase = entity.get_prop(me, 'm_nTickBase')
            data.shift = tickbase ~= nil and globals.tickcount() > tickbase
        else
            data.shift = false
        end
    end)
end
local statement do
    statement = { }
    local list = { }
    local count = 0
    local function add(state)
        count = count + 1
        list[count] = state
    end
    local function clear_list()
        for i = 1, count do
            list[i] = nil
        end
        count = 0
    end
    local function update_onground()
        if not localplayer.is_onground then
            return
        end
        if localplayer.is_moving then
            add 'Moving'
            if localplayer.is_crouched then
                return
            end
            if software.is_slow_motion() then
                add 'Slow Walk'
            end
            return
        end
        add 'Standing'
    end
    local function update_crouched()
        if not localplayer.is_crouched then
            return
        end
        add 'Crouch'
        if localplayer.is_moving then
            add 'Move-Crouch'
        end
    end
    local function update_in_air()
        if localplayer.is_onground then
            return
        end
        add 'Air'
        if localplayer.is_crouched then
            add 'Air-Crouch'
        end
    end
    function statement.get()
        return list
    end
    local function on_setup_command()
        clear_list()
        update_onground()
        update_crouched()
        update_in_air()
    end
    client.set_event_callback(
        'setup_command',
        on_setup_command
    )
end
local menu_animation_controller do
    menu_animation_controller = { }
    local cast = ffi.cast
    local PAGE_EXECUTE_READWRITE = 0x40
    local MEM_COMMIT_RESERVE = 0x3000
    local CAVE_SIZE = 0x1000
    local MAX_ALPHA = 0xff
    local NO_TAB = 0xffffffff
    local HOVER_SLOT_COUNT = 16
    local HOVER_BASE_ALPHA = 0x64
    local HOVER_ACTIVE_ALPHA = 0xc8
    local HOVER_ALPHA_RANGE = HOVER_ACTIVE_ALPHA - HOVER_BASE_ALPHA
    local INCOMING_BASE_ALPHA = 0x64
    local TAB_TIME_MS = 350
    local CONTENT_TIME_MS = 250
    local ADDRESS = {
        select_patch = 0x433B75F9,
        select_return = 0x433B75FF,
        draw_patch = 0x433AC656,
        draw_return = 0x433AC676,
        content_patch = 0x433AC782,
        content_return = 0x433AC78D
    }
    local initialized = false
    local callbacks_registered = false
    local patched = false
    local winapi
    local cave_ptr
    local cave_base
    local region
    local state_addr
    local state
    local tab_progress
    local content_progress
    local hover_down
    local hover_alpha
    local original
    local patch_sites
    local renderer_hooks_applied = false
    local renderer_hooks_failed_vtable = 0
    local renderer_vtable = 0
    local wrapper_offset = 0
    local last_time = 0
    local last_tab_progress = MAX_ALPHA
    local last_content_progress = MAX_ALPHA
    local last_update_frame = -1
    local old_protection = ffi.new('unsigned long[1]')
    local u32_buffer = ffi.new('uint32_t[1]')
    local renderer_hooks = {
        { offset = 0x10, colors = { 20 } },
        { offset = 0x18, colors = { 20, 24 } },
        { offset = 0x28, colors = { 28 } },
        { offset = 0x3c, colors = { 12 } },
        { offset = 0x5c, colors = { 12 } },
        { offset = 0xa4, colors = { 20 } },
        { offset = 0xa8, colors = { 20, 24 } }
    }
    local function log_error(message)
        client.error_log('Radiant menu animations: ' .. message)
    end
    local function find_signature(module, pattern, offset)
        local address = client.find_signature(module, pattern)
        if not address then
            return nil
        end
        return tonumber(cast('uintptr_t', address)) + (offset or 0)
    end
    local function read_import_target(call_site)
        return cast('uint32_t**', cast('uint32_t', call_site) + 2)[0][0]
    end
    local function resolve_winapi()
        local jmp_ecx = find_signature('engine.dll', '\xFF\xE1')
        local get_proc_call = find_signature('engine.dll', '\xFF\x15\xCC\xCC\xCC\xCC\xA3\xCC\xCC\xCC\xCC\xEB\x05')
        local get_module_call = find_signature('engine.dll', '\xFF\x15\xCC\xCC\xCC\xCC\x85\xC0\x74\x0B')
        if not jmp_ecx or not get_proc_call or not get_module_call then
            return nil, 'WinAPI resolver signatures failed'
        end
        local get_proc_address = read_import_target(get_proc_call)
        local get_module_handle = read_import_target(get_module_call)
        local call_get_proc_address = cast('uint32_t(__fastcall*)(unsigned int, unsigned int, uint32_t, const char*)', jmp_ecx)
        local call_get_module_handle = cast('uint32_t(__fastcall*)(unsigned int, unsigned int, const char*)', jmp_ecx)
        local call_virtual_protect = cast('int(__fastcall*)(unsigned int, unsigned int, void*, unsigned long, unsigned long, unsigned long*)', jmp_ecx)
        local call_virtual_alloc = cast('void*(__fastcall*)(unsigned int, unsigned int, void*, unsigned long, unsigned long, unsigned long)', jmp_ecx)
        local kernel32 = call_get_module_handle(get_module_handle, 0, 'kernel32.dll')
        local virtual_protect = call_get_proc_address(get_proc_address, 0, kernel32, 'VirtualProtect')
        local virtual_alloc = call_get_proc_address(get_proc_address, 0, kernel32, 'VirtualAlloc')
        if kernel32 == 0 or virtual_protect == 0 or virtual_alloc == 0 then
            return nil, 'VirtualProtect/VirtualAlloc resolve failed'
        end
        return {
            protect = function(address, size, protection, old_protection)
                return call_virtual_protect(virtual_protect, 0, address, size, protection, old_protection)
            end,
            alloc = function(size)
                return call_virtual_alloc(virtual_alloc, 0, cast('void*', 0), size, MEM_COMMIT_RESERVE, PAGE_EXECUTE_READWRITE)
            end
        }
    end
    local function byte_array(values)
        local buffer = ffi.new('uint8_t[?]', #values)
        for i = 1, #values do
            buffer[i - 1] = values[i]
        end
        return buffer
    end
    local function buffer_size(buffer)
        return ffi.sizeof(buffer)
    end
    local function put_u32(buffer, offset, value)
        if value < 0 then
            value = value + 0x100000000
        end
        buffer[offset] = value % 0x100
        value = math.floor(value / 0x100)
        buffer[offset + 1] = value % 0x100
        value = math.floor(value / 0x100)
        buffer[offset + 2] = value % 0x100
        value = math.floor(value / 0x100)
        buffer[offset + 3] = value % 0x100
    end
    local function patch_u32(buffer, patches)
        for i = 1, #patches do
            put_u32(buffer, patches[i][1], patches[i][2])
        end
        return buffer
    end
    local function make_jmp(from_address, to_address, size)
        local patch = ffi.new('uint8_t[?]', size)
        patch[0] = 0xE9
        put_u32(patch, 1, to_address - (from_address + 5))
        for i = 5, size - 1 do
            patch[i] = 0x90
        end
        return patch
    end
    local function bytes_equal(address, expected)
        local ptr = cast('uint8_t*', address)
        for i = 0, buffer_size(expected) - 1 do
            if ptr[i] ~= expected[i] then
                return false
            end
        end
        return true
    end
    local function site_accepts_patch(address, original_bytes, patch)
        if bytes_equal(address, original_bytes) or bytes_equal(address, patch) then
            return true
        end
        return false
    end
    local function write_bytes(address, data, size)
        local ptr = cast('void*', address)
        if winapi.protect(ptr, size, PAGE_EXECUTE_READWRITE, old_protection) == 0 then
            return false
        end
        ffi.copy(ptr, data, size)
        winapi.protect(ptr, size, old_protection[0], old_protection)
        return true
    end
    local function write_u32(address, value)
        u32_buffer[0] = value
        return write_bytes(address, u32_buffer, 4)
    end
    original = {
        select = byte_array({
            0x89, 0x7E, 0x64, 0x8B, 0x46, 0x54
        }),
        draw = byte_array({
            0x3B, 0xC1, 0x75, 0x07, 0x83, 0x4C, 0x24, 0x08,
            0xFF, 0xEB, 0x15, 0x80, 0x7F, 0x16, 0x00, 0xBA,
            0xFF, 0xFF, 0xFF, 0xC8, 0xB8, 0xFF, 0xFF, 0xFF,
            0x64, 0x0F, 0x44, 0xD0, 0x89, 0x54, 0x24, 0x08
        }),
        content = byte_array({
            0xFF, 0x75, 0x0C, 0x8B, 0x01, 0xFF, 0x75, 0x08,
            0xFF, 0x50, 0x10
        })
    }
    local function reset_hover_state()
        for i = 0, HOVER_SLOT_COUNT - 1 do
            hover_down[i] = 0
            hover_alpha[i] = HOVER_BASE_ALPHA
        end
    end
    local function reset_state()
        state[0] = 0
        state[1] = NO_TAB
        state[2] = NO_TAB
        state[3] = MAX_ALPHA
        state[4] = MAX_ALPHA
        state[5] = MAX_ALPHA
        state[6] = 0
        state[7] = 0
        reset_hover_state()
    end
    local function make_cave_code()
        return {
            select = patch_u32(byte_array({
                0x89, 0x35, 0x11, 0x11, 0x11, 0x11,
                0x8B, 0x46, 0x64,
                0xA3, 0x22, 0x22, 0x22, 0x22,
                0x89, 0x3D, 0x33, 0x33, 0x33, 0x33,
                0xC7, 0x05, 0x44, 0x44, 0x44, 0x44,
                MAX_ALPHA, 0x00, 0x00, 0x00,
                0xC7, 0x05, 0x55, 0x55, 0x55, 0x55,
                0x00, 0x00, 0x00, 0x00,
                0x89, 0x7E, 0x64,
                0x8B, 0x46, 0x54,
                0x68, 0xFF, 0x75, 0x3B, 0x43,
                0xC3
            }), {
                { 2, state_addr.menu },
                { 10, state_addr.old_tab },
                { 16, state_addr.new_tab },
                { 22, state_addr.progress },
                { 32, state_addr.content_progress },
                { 47, ADDRESS.select_return }
            }),
            draw = patch_u32(byte_array({
                0x80, 0x7F, 0x16, 0x00, 0xBA, 0xFF, 0xFF, 0xFF,
                0xC8, 0xB8, 0xFF, 0xFF, 0xFF, 0x64, 0x0F, 0x44,
                0xD0, 0x89, 0x54, 0x24, 0x08, 0x8B, 0x77, 0x0C,
                0x83, 0xFE, HOVER_SLOT_COUNT, 0x73, 0x57, 0x8B, 0x47, 0x60,
                0x8B, 0x40, 0x64, 0x39, 0xF0, 0x74, 0x4D, 0x80,
                0x7F, 0x16, 0x00, 0x74, 0x18, 0xC7, 0x04, 0xB5,
                0x11, 0x11, 0x11, 0x11, 0x01, 0x00, 0x00, 0x00,
                0xC7, 0x04, 0xB5, 0x22, 0x22, 0x22, 0x22, HOVER_ACTIVE_ALPHA,
                0x00, 0x00, 0x00, 0xEB, 0x15, 0x83, 0x3C, 0xB5,
                0x11, 0x11, 0x11, 0x11, 0x00, 0x74, 0x0B, 0xC7,
                0x04, 0xB5, 0x11, 0x11, 0x11, 0x11, 0x00, 0x00,
                0x00, 0x00, 0x8B, 0x04, 0xB5, 0x22, 0x22, 0x22,
                0x22, 0x83, 0xF8, HOVER_BASE_ALPHA, 0x76, 0x0E, 0xC1, 0xE0,
                0x18, 0x0D, 0xFF, 0xFF, 0xFF, 0x00, 0x89, 0xC2,
                0x89, 0x54, 0x24, 0x08, 0x8B, 0x47, 0x60, 0x3B,
                0x05, 0x33,
                0x33, 0x33, 0x33, 0x75, 0x60, 0x8B, 0x0D, 0x44,
                0x44, 0x44, 0x44, 0x81, 0xF9, 0xFF, 0x00, 0x00,
                0x00, 0x73, 0x52, 0x8B, 0x47, 0x0C, 0x3B, 0x05,
                0x55, 0x55, 0x55, 0x55, 0x74, 0x0A, 0x3B, 0x05,
                0x66, 0x66, 0x66, 0x66, 0x74, 0x18, 0xEB, 0x50,
                0xB8, INCOMING_BASE_ALPHA, 0x00, 0x00, 0x00,
                0xBA, 0xFF, 0x00, 0x00, 0x00, 0x29, 0xC2, 0x0F,
                0xAF, 0xD1, 0xC1, 0xEA, 0x08, 0x01, 0xD0, 0xEB,
                0x19, 0x89, 0xD0, 0xC1, 0xE8, 0x18, 0xBA, 0xFF,
                0x00, 0x00, 0x00, 0x29, 0xC2, 0x0F, 0xAF, 0xD1,
                0xC1, 0xEA, 0x08, 0xB8, 0xFF, 0x00, 0x00, 0x00,
                0x29, 0xD0, 0xC1, 0xE0, 0x18, 0x0D, 0xFF, 0xFF,
                0xFF, 0x00, 0x89, 0x44, 0x24, 0x08, 0xEB, 0x13,
                0x8B, 0x47, 0x60, 0x8B, 0x40, 0x64, 0x3B, 0x47,
                0x0C, 0x75, 0x08, 0xC7, 0x44, 0x24, 0x08, 0xFF,
                0xFF, 0xFF, 0xFF, 0x68, 0x76, 0xC6, 0x3A, 0x43,
                0xC3
            }), {
                { 48, state_addr.hover_down },
                { 59, state_addr.hover_alpha },
                { 72, state_addr.hover_down },
                { 82, state_addr.hover_down },
                { 93, state_addr.hover_alpha },
                { 121, state_addr.menu },
                { 129, state_addr.progress },
                { 146, state_addr.new_tab },
                { 154, state_addr.old_tab },
                { 243, ADDRESS.draw_return }
            }),
            content = patch_u32(byte_array({
                0x8B, 0x45, 0x08, 0x8B, 0x00, 0xA3, 0x66, 0x66,
                0x66, 0x66, 0xA1, 0x22, 0x22, 0x22, 0x22, 0x3D,
                0xFF, 0x00, 0x00, 0x00, 0x73, 0x2A, 0x85, 0xC0,
                0x74, 0x4D, 0x8B, 0x57, 0x60, 0x3B, 0x15, 0x11,
                0x11, 0x11, 0x11, 0x75, 0x1B, 0x8B, 0x57, 0x0C,
                0x3B, 0x15, 0x33, 0x33, 0x33, 0x33, 0x75, 0x10,
                0x83, 0x3D, 0x77, 0x77, 0x77, 0x77, 0x01, 0x75,
                0x2E, 0xA3, 0x44, 0x44, 0x44, 0x44, 0xEB, 0x0A,
                0xC7, 0x05, 0x44, 0x44, 0x44, 0x44, 0xFF, 0x00,
                0x00, 0x00, 0xFF, 0x75, 0x0C, 0x8B, 0x01, 0xFF,
                0x75, 0x08, 0xFF, 0x50, 0x10, 0x50, 0xC7, 0x05,
                0x44, 0x44, 0x44, 0x44, 0xFF, 0x00, 0x00, 0x00,
                0x58, 0x68, 0x8D, 0xC7, 0x3A, 0x43, 0xC3, 0xC7,
                0x05, 0x44, 0x44, 0x44, 0x44, 0xFF, 0x00, 0x00,
                0x00, 0x68, 0x8D, 0xC7, 0x3A, 0x43, 0xC3
            }), {
                { 6, state_addr.renderer_vtable },
                { 11, state_addr.content_progress },
                { 31, state_addr.menu },
                { 42, state_addr.new_tab },
                { 50, state_addr.renderer_ready },
                { 58, state_addr.render_alpha },
                { 66, state_addr.render_alpha },
                { 88, state_addr.render_alpha },
                { 98, ADDRESS.content_return },
                { 105, state_addr.render_alpha },
                { 114, ADDRESS.content_return }
            })
        }
    end
    local function append_u32(out, value)
        if value < 0 then
            value = value + 0x100000000
        end
        out[#out + 1] = value % 0x100
        value = math.floor(value / 0x100)
        out[#out + 1] = value % 0x100
        value = math.floor(value / 0x100)
        out[#out + 1] = value % 0x100
        value = math.floor(value / 0x100)
        out[#out + 1] = value % 0x100
    end
    local function emit(out, ...)
        for i = 1, select('#', ...) do
            out[#out + 1] = select(i, ...)
        end
    end
    local function make_alpha_wrapper(original_func, color_offsets)
        local out = { }
        emit(out, 0x50, 0xA1)
        append_u32(out, state_addr.render_alpha)
        emit(out, 0x3D)
        append_u32(out, MAX_ALPHA)
        local skip_opcode = #out + 1
        emit(out, 0x73, 0x00)
        for i = 1, #color_offsets do
            local color_offset = color_offsets[i]
            emit(out, 0x8B, 0x44, 0x24, color_offset + 4)
            emit(out, 0xC1, 0xE8, 0x18)
            emit(out, 0x0F, 0xAF, 0x05)
            append_u32(out, state_addr.render_alpha)
            emit(out, 0xC1, 0xE8, 0x08)
            emit(out, 0x88, 0x44, 0x24, color_offset + 7)
        end
        out[skip_opcode + 1] = #out - (skip_opcode + 1)
        emit(out, 0x58, 0x68)
        append_u32(out, original_func)
        emit(out, 0xC3)
        return byte_array(out)
    end
    local function align_wrapper_offset()
        local align = wrapper_offset % 16
        if align ~= 0 then
            wrapper_offset = wrapper_offset + 16 - align
        end
    end
    local function restore_renderer_hooks()
        state[5] = MAX_ALPHA
        state[7] = 0
        renderer_hooks_applied = false
        renderer_hooks_failed_vtable = 0
        if renderer_vtable == 0 then
            return
        end
        local vtable = cast('uint32_t*', renderer_vtable)
        for i = 1, #renderer_hooks do
            local hook = renderer_hooks[i]
            local index = hook.offset / 4
            if hook.original and hook.wrapper and vtable[index] == hook.wrapper then
                write_u32(renderer_vtable + hook.offset, hook.original)
            end
        end
    end
    local function apply_renderer_hooks()
        if renderer_hooks_applied then
            return true
        end
        local captured_vtable = tonumber(state[6])
        if not captured_vtable or captured_vtable == 0 then
            return true
        end
        if renderer_hooks_failed_vtable == captured_vtable then
            return false
        end
        renderer_vtable = captured_vtable
        local vtable = cast('uint32_t*', renderer_vtable)
        for i = 1, #renderer_hooks do
            local hook = renderer_hooks[i]
            local index = hook.offset / 4
            if not hook.original then
                hook.original = tonumber(vtable[index])
                hook.wrapper = region.wrapper + wrapper_offset
                local wrapper = make_alpha_wrapper(hook.original, hook.colors)
                ffi.copy(cast('void*', hook.wrapper), wrapper, buffer_size(wrapper))
                wrapper_offset = wrapper_offset + buffer_size(wrapper)
                align_wrapper_offset()
            end
            if vtable[index] ~= hook.wrapper and not write_u32(renderer_vtable + hook.offset, hook.wrapper) then
                log_error('renderer hook write failed')
                renderer_hooks_failed_vtable = captured_vtable
                restore_renderer_hooks()
                renderer_hooks_failed_vtable = captured_vtable
                return false
            end
        end
        renderer_hooks_applied = true
        renderer_hooks_failed_vtable = 0
        state[7] = 1
        return true
    end
    local function create_patch_sites()
        return {
            {
                name = 'select',
                address = ADDRESS.select_patch,
                original = original.select,
                patch = make_jmp(ADDRESS.select_patch, region.select, buffer_size(original.select)),
                owns = false
            },
            {
                name = 'draw',
                address = ADDRESS.draw_patch,
                original = original.draw,
                patch = make_jmp(ADDRESS.draw_patch, region.draw, buffer_size(original.draw)),
                owns = false
            },
            {
                name = 'content',
                address = ADDRESS.content_patch,
                original = original.content,
                patch = make_jmp(ADDRESS.content_patch, region.content, buffer_size(original.content)),
                owns = false
            }
        }
    end
    local function reset_animation_progress()
        last_time = globals.realtime()
        last_tab_progress = MAX_ALPHA
        last_content_progress = MAX_ALPHA
        tab_progress[0] = MAX_ALPHA
        content_progress[0] = MAX_ALPHA
        tab_elapsed = 0
        content_elapsed = 0
        state[5] = MAX_ALPHA
        state[7] = 0
        reset_hover_state()
    end
    local function rollback_patch_sites(from_index)
        for i = from_index, 1, -1 do
            local site = patch_sites[i]
            if site.owns then
                write_bytes(site.address, site.original, buffer_size(site.original))
                site.owns = false
            end
        end
    end
    local function apply_patch()
        if patched then
            return true
        end
        for i = 1, #patch_sites do
            local site = patch_sites[i]
            if not site_accepts_patch(site.address, site.original, site.patch) then
                log_error(site.name .. ' byte check failed')
                return false
            end
        end
        for i = 1, #patch_sites do
            local site = patch_sites[i]
            if not write_bytes(site.address, site.patch, buffer_size(site.original)) then
                rollback_patch_sites(i - 1)
                log_error(site.name .. ' patch write failed')
                return false
            end
            site.owns = true
        end
        patched = true
        reset_animation_progress()
        return true
    end
    local function restore_patch()
        if not initialized then
            return
        end
        restore_renderer_hooks()
        for i = #patch_sites, 1, -1 do
            local site = patch_sites[i]
            if site.owns and bytes_equal(site.address, site.patch) then
                write_bytes(site.address, site.original, buffer_size(site.original))
            end
            site.owns = false
        end
        patched = false
        reset_animation_progress()
    end
    local tab_elapsed = 0
    local content_elapsed = 0
    local function ease_in_out(t)
        return t * t * (3 - 2 * t)
    end
    local function eased_progress(elapsed, duration_ms)
        local duration = duration_ms * 0.001
        if elapsed >= duration then
            return MAX_ALPHA
        end
        local value = math.floor(ease_in_out(elapsed / duration) * MAX_ALPHA + 0.5)
        if value < 1 then
            value = 1
        end
        if value > MAX_ALPHA then
            value = MAX_ALPHA
        end
        return value
    end
    local function subtract_hover_alpha(current, duration_ms, dt)
        local sub = math.floor(dt * HOVER_ALPHA_RANGE * 1000 / duration_ms + 0.5)
        if sub < 1 then
            sub = 1
        end
        local next_value = current - sub
        return next_value > HOVER_BASE_ALPHA and next_value or HOVER_BASE_ALPHA
    end
    local function update_animation()
        if not patched then
            return
        end
        if globals.framecount ~= nil then
            local frame = globals.framecount()
            if frame == last_update_frame then
                return
            end
            last_update_frame = frame
        end
        apply_renderer_hooks()
        local now = globals.realtime()
        local current_tab_progress = tab_progress[0]
        local current_content_progress = content_progress[0]
        local tab_just_reset = current_tab_progress == 0 and last_tab_progress ~= 0
        local content_just_reset = current_content_progress == 0 and last_content_progress ~= 0
        if tab_just_reset or content_just_reset then
            last_time = now
            if tab_just_reset then
                tab_elapsed = 0
            end
            if content_just_reset then
                content_elapsed = 0
            end
            last_tab_progress = current_tab_progress
            last_content_progress = current_content_progress
            return
        end
        local dt = now - last_time
        last_time = now
        if dt <= 0 then
            last_tab_progress = current_tab_progress
            last_content_progress = current_content_progress
            return
        end
        if current_tab_progress < MAX_ALPHA then
            tab_elapsed = tab_elapsed + dt
            tab_progress[0] = eased_progress(tab_elapsed, TAB_TIME_MS)
        end
        if current_content_progress < MAX_ALPHA then
            content_elapsed = content_elapsed + dt
            content_progress[0] = eased_progress(content_elapsed, CONTENT_TIME_MS)
        end
        for i = 0, HOVER_SLOT_COUNT - 1 do
            if hover_down[i] == 0 and hover_alpha[i] > HOVER_BASE_ALPHA then
                hover_alpha[i] = subtract_hover_alpha(hover_alpha[i], TAB_TIME_MS, dt)
            end
        end
        last_tab_progress = tab_progress[0]
        last_content_progress = content_progress[0]
    end
    local function register_callbacks()
        if callbacks_registered then
            return
        end
        client.set_event_callback('paint', update_animation)
        client.set_event_callback('paint_ui', update_animation)
        callbacks_registered = true
    end
    local function initialize()
        if initialized then
            return true
        end
        local ok, success, message = pcall(function()
            local resolved_winapi, resolve_error = resolve_winapi()
            if resolved_winapi == nil then
                return false, resolve_error
            end
            local allocated_cave = resolved_winapi.alloc(CAVE_SIZE)
            if allocated_cave == nil then
                return false, 'VirtualAlloc failed'
            end
            local allocated_base = tonumber(cast('uintptr_t', allocated_cave))
            if allocated_base == nil or allocated_base == 0 then
                return false, 'VirtualAlloc failed'
            end
            winapi = resolved_winapi
            cave_ptr = allocated_cave
            cave_base = allocated_base
            region = {
                select = cave_base,
                draw = cave_base + 0x080,
                content = cave_base + 0x180,
                state = cave_base + 0x300,
                wrapper = cave_base + 0x400
            }
            state_addr = {
                menu = region.state,
                old_tab = region.state + 0x04,
                new_tab = region.state + 0x08,
                progress = region.state + 0x0c,
                content_progress = region.state + 0x10,
                render_alpha = region.state + 0x14,
                renderer_vtable = region.state + 0x18,
                renderer_ready = region.state + 0x1c,
                hover_down = region.state + 0x20,
                hover_alpha = region.state + 0x60
            }
            state = cast('uint32_t*', region.state)
            tab_progress = cast('uint32_t*', state_addr.progress)
            content_progress = cast('uint32_t*', state_addr.content_progress)
            hover_down = cast('uint32_t*', state_addr.hover_down)
            hover_alpha = cast('uint32_t*', state_addr.hover_alpha)
            renderer_hooks_applied = false
            renderer_hooks_failed_vtable = 0
            renderer_vtable = 0
            wrapper_offset = 0
            for i = 1, #renderer_hooks do
                renderer_hooks[i].original = nil
                renderer_hooks[i].wrapper = nil
            end
            reset_state()
            local cave_code = make_cave_code()
            ffi.copy(cast('void*', region.select), cave_code.select, buffer_size(cave_code.select))
            ffi.copy(cast('void*', region.draw), cave_code.draw, buffer_size(cave_code.draw))
            ffi.copy(cast('void*', region.content), cave_code.content, buffer_size(cave_code.content))
            patch_sites = create_patch_sites()
            patched = false
            last_time = globals.realtime()
            last_tab_progress = MAX_ALPHA
            last_content_progress = MAX_ALPHA
            last_update_frame = -1
            initialized = true
            return true
        end)
        if not ok then
            initialized = false
            patched = false
            log_error('initialization failed: ' .. tostring(success))
            return false
        end
        if not success then
            initialized = false
            patched = false
            log_error(message or 'initialization failed')
            return false
        end
        return true
    end
    function menu_animation_controller.set_enabled(value)
        if not value then
            restore_patch()
            return true
        end
        if not initialize() then
            return false
        end
        if not apply_patch() then
            restore_patch()
            return false
        end
        register_callbacks()
        return true
    end
    function menu_animation_controller.shutdown()
        restore_patch()
    end
end
local jumpscout_fix_controller do
    jumpscout_fix_controller = { }
    local cast = ffi.cast
    local PATCH_ADDR = 0x43372D89
    local PAGE_EXECUTE_READWRITE = 0x40
    local original_bytes = ffi.new('uint8_t[13]', {
        0xF7, 0x40, 0x04, 0x00, 0x00, 0x02, 0x00,
        0x0F, 0x84, 0x94, 0x04, 0x00, 0x00
    })
    local patch_bytes = ffi.new('uint8_t[13]')
    ffi.fill(patch_bytes, ffi.sizeof(patch_bytes), 0x90)
    local initialized = false
    local callbacks_registered = false
    local enabled = false
    local owns_patch = false
    local winapi
    local old_protection = ffi.new('unsigned long[1]')
    local function log_error(message)
        client.error_log('Radiant jumpscout fix: ' .. tostring(message))
    end
    local function find_signature(module, pattern)
        local address = client.find_signature(module, pattern)
        if address == nil then
            return nil
        end
        return tonumber(cast('uintptr_t', address))
    end
    local function read_import_target(call_site)
        return cast('uint32_t**', cast('uint32_t', call_site) + 2)[0][0]
    end
    local function resolve_winapi()
        local jmp_ecx = find_signature('engine.dll', '\xFF\xE1')
        local get_proc_call = find_signature('engine.dll', '\xFF\x15\xCC\xCC\xCC\xCC\xA3\xCC\xCC\xCC\xCC\xEB\x05')
        local get_module_call = find_signature('engine.dll', '\xFF\x15\xCC\xCC\xCC\xCC\x85\xC0\x74\x0B')
        if not jmp_ecx or not get_proc_call or not get_module_call then
            return nil, 'WinAPI resolver signatures failed'
        end
        local get_proc_address = read_import_target(get_proc_call)
        local get_module_handle = read_import_target(get_module_call)
        local call_get_proc_address = cast('uint32_t(__fastcall*)(unsigned int, unsigned int, uint32_t, const char*)', jmp_ecx)
        local call_get_module_handle = cast('uint32_t(__fastcall*)(unsigned int, unsigned int, const char*)', jmp_ecx)
        local call_virtual_protect = cast('int(__fastcall*)(unsigned int, unsigned int, void*, unsigned long, unsigned long, unsigned long*)', jmp_ecx)
        local kernel32 = call_get_module_handle(get_module_handle, 0, 'kernel32.dll')
        if kernel32 == 0 then
            return nil, 'kernel32.dll resolve failed'
        end
        local virtual_protect = call_get_proc_address(get_proc_address, 0, kernel32, 'VirtualProtect')
        if virtual_protect == 0 then
            return nil, 'VirtualProtect resolve failed'
        end
        return {
            protect = function(address, size, protection, old_protection)
                return call_virtual_protect(virtual_protect, 0, address, size, protection, old_protection)
            end
        }
    end
    local function bytes_match(address, data, size)
        local ptr = cast('uint8_t*', address)
        for i = 0, size - 1 do
            if ptr[i] ~= data[i] then
                return false
            end
        end
        return true
    end
    local function write_bytes(address, data, size)
        local ptr = cast('void*', address)
        if winapi.protect(ptr, size, PAGE_EXECUTE_READWRITE, old_protection) == 0 then
            return false
        end
        ffi.copy(ptr, data, size)
        winapi.protect(ptr, size, old_protection[0], old_protection)
        return true
    end
    local function apply_patch()
        local size = ffi.sizeof(original_bytes)
        if bytes_match(PATCH_ADDR, patch_bytes, size) then
            return true
        end
        if owns_patch then
            owns_patch = false
            log_error('patch ownership lost')
            return false
        end
        if not bytes_match(PATCH_ADDR, original_bytes, size) then
            log_error('byte check failed')
            return false
        end
        if not write_bytes(PATCH_ADDR, patch_bytes, size) then
            log_error('VirtualProtect failed')
            return false
        end
        owns_patch = true
        return true
    end
    local function restore_patch()
        if not initialized or not owns_patch then
            return
        end
        local size = ffi.sizeof(original_bytes)
        if bytes_match(PATCH_ADDR, patch_bytes, size) then
            if not write_bytes(PATCH_ADDR, original_bytes, size) then
                log_error('patch restore failed')
                return
            end
        end
        owns_patch = false
    end
    local function should_patch()
        local local_player = entity.get_local_player()
        if not local_player or local_player == 0 or not entity.is_alive(local_player) then
            return false
        end
        return entity.get_prop(local_player, 'm_bIsScoped') == 1
    end
    local function update_patch()
        if not enabled or not should_patch() then
            restore_patch()
            return true
        end
        if apply_patch() then
            return true
        end
        enabled = false
        restore_patch()
        return false
    end
    local function register_callbacks()
        if callbacks_registered then
            return
        end
        client.set_event_callback('setup_command', update_patch)
        client.set_event_callback('paint', update_patch)
        callbacks_registered = true
    end
    local function initialize()
        if initialized then
            return true
        end
        local ok, success, message = pcall(function()
            local resolved_winapi, resolve_error = resolve_winapi()
            if resolved_winapi == nil then
                return false, resolve_error
            end
            winapi = resolved_winapi
            initialized = true
            return true
        end)
        if not ok then
            winapi = nil
            initialized = false
            log_error('initialization failed: ' .. tostring(success))
            return false
        end
        if not success then
            winapi = nil
            initialized = false
            log_error(message or 'initialization failed')
            return false
        end
        return true
    end
    function jumpscout_fix_controller.set_enabled(value)
        if not value then
            enabled = false
            restore_patch()
            return true
        end
        if not initialize() then
            enabled = false
            return false
        end
        enabled = true
        if not update_patch() then
            return false
        end
        register_callbacks()
        return true
    end
    function jumpscout_fix_controller.shutdown()
        enabled = false
        restore_patch()
    end
end
local session_stats do
    session_stats = { }
    local KEY = 'radiant_stats'
    local stored = database.read(KEY)
    if type(stored) ~= 'table' then
        stored = { }
    end
    session_stats.total = {
        kills   = tonumber(stored.kills)   or 0,
        deaths  = tonumber(stored.deaths)  or 0,
        assists = tonumber(stored.assists) or 0,
        hours   = tonumber(stored.hours)   or 0
    }
    session_stats.session = { kills = 0, deaths = 0, assists = 0 }
    local started_at = globals.realtime()
    local accounted = 0
    local last_flush = globals.realtime()
    local function uptime()
        return globals.realtime() - started_at
    end
    local function ratio(kills, deaths)
        return deaths > 0 and kills / deaths or kills
    end
    local function format_uptime()
        local total = math.floor(uptime())
        return string.format('%02d:%02d:%02d',
            math.floor(total / 3600),
            math.floor(total % 3600 / 60),
            total % 60
        )
    end
    function session_stats.flush()
        local elapsed = uptime() - accounted
        accounted = uptime()
        last_flush = globals.realtime()
        session_stats.total.hours = session_stats.total.hours + elapsed / 3600
        database.write(KEY, {
            kills   = session_stats.total.kills,
            deaths  = session_stats.total.deaths,
            assists = session_stats.total.assists,
            hours   = session_stats.total.hours
        })
    end
    function session_stats.tick()
        if globals.realtime() - last_flush > 60 then
            session_stats.flush()
        end
    end
    function session_stats.reset()
        session_stats.session = { kills = 0, deaths = 0, assists = 0 }
        session_stats.total = { kills = 0, deaths = 0, assists = 0, hours = 0 }
        accounted = uptime()
        session_stats.flush()
    end
    session_stats.ref = nil
    function session_stats.display()
        local ref = session_stats.ref
        if ref == nil then
            return
        end
        local s, total = session_stats.session, session_stats.total
        ref.session:set(string.format('Session: %d kills / %d deaths / %d assists', s.kills, s.deaths, s.assists))
        ref.session_kd:set(string.format('Session K/D: %.2f', ratio(s.kills, s.deaths)))
        ref.total:set(string.format('Total: %d kills / %d deaths / %d assists', total.kills, total.deaths, total.assists))
        ref.total_kd:set(string.format('Total K/D: %.2f', ratio(total.kills, total.deaths)))
        ref.hours:set(string.format('Playtime: %.1f h', total.hours + (uptime() - accounted) / 3600))
        ref.uptime:set(string.format('Uptime: %s', format_uptime()))
    end
    client.set_event_callback('player_death', function (e)
        local me = entity.get_local_player()
        if me == nil then
            return
        end
        local victim = client.userid_to_entindex(e.userid)
        local attacker = e.attacker ~= 0 and client.userid_to_entindex(e.attacker) or nil
        local assister = e.assister ~= nil and e.assister ~= 0 and client.userid_to_entindex(e.assister) or nil
        if attacker == me and victim ~= me then
            session_stats.session.kills = session_stats.session.kills + 1
            session_stats.total.kills = session_stats.total.kills + 1
        end
        if victim == me then
            session_stats.session.deaths = session_stats.session.deaths + 1
            session_stats.total.deaths = session_stats.total.deaths + 1
        end
        if assister == me then
            session_stats.session.assists = session_stats.session.assists + 1
            session_stats.total.assists = session_stats.total.assists + 1
        end
    end)
    client.set_event_callback('shutdown', function ()
        session_stats.flush()
    end)
end
local resource do
    resource = { }
    local function new_key(str)
        if str:find '\n' == nil then
            str = str .. '\n'
        end
        return str
    end
    local function get_selection(item)
        local value = item:get()
        if item.type == 'multiselect' then
            if type(value) ~= 'table' then
                return { }
            end
            local list = { }
            for i = 1, #value do
                list[i] = value[i]
            end
            return list
        end
        if value == nil then
            return { }
        end
        return { value }
    end
    local function lock_unselection(item, default_value)
        local old_value = get_selection(item)
        if #old_value == 0 then
            if default_value == nil then
                if item.type == 'multiselect' then
                    default_value = item.list
                elseif item.type == 'list' then
                    default_value = { }
                    for i = 1, #item.list do
                        default_value[i] = i
                    end
                end
            end
            old_value = default_value
            item:set(unpack(default_value))
        end
        item:set_callback(function()
            local value = get_selection(item)
            if #value > 0 then
                old_value = value
            else
                item:set(unpack(old_value))
            end
        end)
    end
    local function new_category_item(tab, container, name, list)
        local ref_menu_color = ui.reference('Misc', 'Settings', 'Menu color')
        local lookup = { } do
            local count = 0
            for i = 1, #list do
                local value = list[i]
                local title = value[1]
                local array = value[2]
                local index = count
                if title ~= nil then
                    index = index + 1
                end
                lookup[count] = index
                count = index + #array
            end
        end
        local function get_hex_color(r, g, b, a)
            return string.format(
                '%02x%02x%02x%02x',
                r, g, b, a
            )
        end
        local function get_render_list(r, g, b, a)
            local result = { }
            local hex = get_hex_color(
                r, g, b, a
            )
            for i = 1, #list do
                local value = list[i]
                local title = value[1]
                local array = value[2]
                if title ~= nil then
                    table.insert(result, string.format(
                        '\a%s%s', hex, title
                    ))
                end
                for j = 1, #array do
                    local str = array[j]
                    table.insert(result, string.format(
                        ' -  %s', str
                    ))
                end
            end
            return result
        end
        local render_list = get_render_list(
            ui.get(ref_menu_color)
        )
        local category_item = menu.new(
            ui.new_listbox,
            tab, container, name,
            render_list
        )
        local callbacks do
            local function on_menu_color(item)
                category_item:update(
                    get_render_list(
                        ui.get(item)
                    )
                )
            end
            local function on_category(item)
                local value = item:get()
                local new_value = lookup[value]
                if new_value == nil then
                    return
                end
                item:set(new_value)
            end
            ui_callback.set(
                ref_menu_color,
                on_menu_color
            )
            category_item:set_callback(
                on_category
            )
        end
        return category_item
    end
    local function new_selector_item(tab, container, name, list)
        local lookup = { } do
            for i = 1, #list do
                local value = list[i]
                local title = value[1]
                local array = value[2]
                lookup[title] = true
            end
        end
        local function get_render_list()
            local result = { }
            for i = 1, #list do
                local value = list[i]
                local title = value[1]
                local array = value[2]
                table.insert(result, title)
                for j = 1, #array do
                    local str = array[j]
                    table.insert(result, string.format(
                        ' -  %s', str
                    ))
                end
            end
            return result
        end
        local selector_item = menu.new(
            ui.new_multiselect,
            tab, container, name,
            get_render_list()
        )
        local callbacks do
            local function on_category(item)
                local value = item:get()
                local new_value = { }
                for i = 1, #value do
                    local str = value[i]
                    if not lookup[str] then
                        table.insert(new_value, str)
                    end
                end
                item:set(new_value)
            end
            selector_item:set_callback(
                on_category
            )
        end
        return selector_item
    end
    local general = { }
    local ok_general, err_general = pcall(function ()
        local char_cache = { }
        local function to_chars(text)
            local cached = char_cache[text]
            if cached ~= nil then
                return cached
            end
            local chars = { }
            local i = 1
            while i <= #text do
                local byte = text:byte(i)
                local size = 1
                if byte >= 0xF0 then size = 4
                elseif byte >= 0xE0 then size = 3
                elseif byte >= 0xC0 then size = 2 end
                chars[#chars + 1] = text:sub(i, i + size - 1)
                i = i + size
            end
            char_cache[text] = chars
            return chars
        end
        local function radiant_gradient(text, duration)
            local output = { }
            local chars = to_chars(text)
            local count = #chars
            local phase = (globals.realtime() % duration) / duration
            local highlight_center = -0.22 + phase * 1.44
            for idx = 1, count do
                local position = (idx - 1) / math.max(1, count - 1)
                local r1, g1, b1 = 232, 244, 255
                local r2, g2, b2 = 160, 210, 250
                local r3, g3, b3 = 244, 220, 150
                local r4, g4, b4 = 190, 225, 255
                local r, g, b
                if position <= 0.33 then
                    local t = position / 0.33
                    r = r1 + (r2 - r1) * t
                    g = g1 + (g2 - g1) * t
                    b = b1 + (b2 - b1) * t
                elseif position <= 0.66 then
                    local t = (position - 0.33) / 0.33
                    r = r2 + (r3 - r2) * t
                    g = g2 + (g3 - g2) * t
                    b = b2 + (b3 - b2) * t
                else
                    local t = (position - 0.66) / 0.34
                    r = r3 + (r4 - r3) * t
                    g = g3 + (g4 - g3) * t
                    b = b3 + (b4 - b3) * t
                end
                local glow = math.max(0, 1 - math.abs(position - highlight_center) / 0.26)
                glow = glow * glow * (3 - 2 * glow)
                r = r + (255 - r) * glow
                g = g + (255 - g) * glow
                b = b + (245 - b) * glow
                output[#output + 1] = string.format(
                    '\a%02X%02X%02XFF%s',
                    math.floor(r + 0.5), math.floor(g + 0.5), math.floor(b + 0.5),
                    chars[idx]
                )
            end
            return table.concat(output)
        end
        local function radiant_wordmark()

            local wing_color = '\aD8EAFFFF'
            return wing_color .. '˚₊‧꒰ა ' .. radiant_gradient(script.name, 12)
                .. wing_color .. ' ໒꒱ ‧₊˚'
        end
        local function welcome_label(name, text)
            local item = menu.new(ui.new_label, 'AA', 'Fake lag', name)
            local ok, err = pcall(function() item:set(text) end)
            if not ok then
                client.error_log('radiant: Home label color failed: ' .. tostring(err))
            end
            return item
        end

        general.wordmark = menu.new(
            ui.new_label, 'AA', 'Fake lag', script.name
        )
        pcall(function()
            general.wordmark:set(radiant_wordmark())
        end)

        menu_logic.set(general.wordmark, true)

        general.select_label = menu.new(
            ui.new_label, 'AA', 'Fake lag', ' '
        )
        general.tabs = {
            global  = '☗  Home',
            ragebot = '☔ Ragebot',
            antiaim = '☁ Anti-aim',
            visuals = '☀ Visuals',
            misc    = '··· Misc',
            config  = '✉ Config'
        }
        general.tab = menu.new(
            ui.new_combobox, 'AA', 'Fake lag', new_key('', ''), {
                general.tabs.global,
                general.tabs.ragebot,
                general.tabs.antiaim,
                general.tabs.visuals,
                general.tabs.misc,
                general.tabs.config
            }
        )
        general.welcome = {
            role = welcome_label('Home / role: user', '\aD8C8F3FFrole: \aF7FBFFFFuser'),
            version = welcome_label('version:', '\aB5C7EBFFversion: \aF7FBFFFF' .. script.version),
            updated = welcome_label('updated:', '\aC8F0E4FFupdated: \aF7FBFFFF' .. script.updated),
            separator = menu.new(ui.new_label, 'AA', 'Fake lag', '\n')
        }
        local function make_page_selector(key, options)
            local label = menu.new(
                ui.new_label, 'AA', 'Fake lag', new_key('Page', key)
            )

            local slider = menu.new(
                ui.new_slider, 'AA', 'Fake lag', new_key('Switch page', key),
                1, math.max(2, #options), 1
            )
            local function refresh()
                pcall(function()
                    label:set('Page: ' .. tostring(options[slider:get()] or options[1]))
                end)
            end
            slider:set_callback(refresh)
            refresh()
            return slider, label
        end
        general.page_antiaim_options = {
                '☇ Builder', '☈ Features', '☄ Exploits', '☯ Defensive'
            }
        general.page_antiaim_slider, general.page_antiaim_label =
            make_page_selector('antiaim', general.page_antiaim_options)
        general.page_visuals_options = {
                '✎ Changers', '➿ Interface', '✦ World'
            }
        general.page_visuals_slider, general.page_visuals_label =
            make_page_selector('visuals', general.page_visuals_options)

        general.page_antiaim_values = general.page_antiaim_options
        general.page_visuals_values = general.page_visuals_options
        resource.hud = {}
        do
            local h = resource.hud
            h.enabled = config_system.push('Changers', 'hud.enabled', menu.new(ui.new_checkbox, 'AA', 'Fake lag', new_key('HUD')))
            h.theme = config_system.push('Changers', 'hud.theme', menu.new(
                ui.new_combobox, 'AA', 'Fake lag', new_key('HUD theme'), {'Soft', 'Glass', 'Classic'}))
            h.watermark_style = h.theme
            h.netgraph_style = h.theme
            h.lists_style = h.theme
            h.keybinds_style = h.theme
            h.spectators_style = h.theme
            h.parts = config_system.push('Changers', 'hud.parts', menu.new(ui.new_multiselect, 'AA', 'Fake lag', new_key('HUD elements'), {'Watermark', 'Netgraph', 'Spectators', 'Keybinds'}))
            h.network = config_system.push('Changers', 'hud.network', menu.new(ui.new_multiselect, 'AA', 'Fake lag', new_key('Netgraph rows'), {'Net Graph', 'Network', 'Timing'}))
        end
        local early_watermark = { } do
            early_watermark.enabled = config_system.push(
                'Changers', 'watermark.enabled', menu.new(
                    ui.new_checkbox, 'AA', 'Fake lag', new_key('Watermark')
                )
            )
            early_watermark.select = config_system.push(
                'Changers', 'watermark.select', menu.new(
                    ui.new_multiselect, 'AA', 'Fake lag', new_key('Watermark style'), {
                        'Gamesense',
                        'New',
                        'Glass'
                    }
                )
            )
            early_watermark.accent_color = config_system.push(
                'Changers', 'watermark.accent_color', menu.new(
                    ui.new_color_picker, 'AA', 'Fake lag', new_key('HUD watermark accent'), 176, 220, 255, 255
                )
            )
            early_watermark.secondary_color = config_system.push(
                'Changers', 'watermark.secondary_color', menu.new(
                    ui.new_color_picker, 'AA', 'Fake lag', new_key('HUD watermark secondary'), 92, 138, 190, 255
                )
            )
            early_watermark.display = config_system.push(
                'Changers', 'watermark.display', menu.new(
                    ui.new_multiselect, 'AA', 'Fake lag', new_key('HUD watermark content'), {
                        'Logo',
                        'Username',
                        'FPS',
                        'Frametime variance',
                        'Ping',
                        'Speed',
                        'K/D ratio',
                        'Clock',
                        'Avatar',
                        'Loss',
                        'Timeout'
                    }
                )
            )
            early_watermark.position = config_system.push(
                'Changers', 'watermark.position', menu.new(
                    ui.new_combobox, 'AA', 'Fake lag', new_key('HUD watermark position'), {
                        'Top-right',
                        'Top-center',
                        'Bottom-center'
                    }
                )
            )
            early_watermark.separator = menu.new(
                ui.new_label, 'AA', 'Fake lag', '\n'
            )
            lock_unselection(early_watermark.select, {
                'Gamesense'
            })
            local watermark_last_selection = { 'Gamesense' }
            early_watermark.select:set_callback(function(item)
                local current = { item:get() }
                if #current == 0 then
                    item:set(watermark_last_selection)
                    return
                end
                if #current == 1 then
                    watermark_last_selection = current
                    return
                end
                local new_one
                for i = 1, #current do
                    local found = false
                    for j = 1, #watermark_last_selection do
                        if current[i] == watermark_last_selection[j] then
                            found = true
                            break
                        end
                    end
                    if not found then
                        new_one = current[i]
                        break
                    end
                end
                if new_one ~= nil then
                    item:set({ new_one })
                    watermark_last_selection = { new_one }
                else
                    watermark_last_selection = current
                end
            end)
            lock_unselection(early_watermark.display, {
                'Logo',
                'FPS',
                'Frametime variance',
                'Ping'
            })
        end
        resource.early_watermark = early_watermark
        local function new_accent(name, key, r, g, b)
            local ok, item = pcall(function ()
                return config_system.push(
                    'Interface', 'general.' .. key, menu.new(
                        ui.new_color_picker, 'AA', 'Fake lag', name, r, g, b, 255
                    )
                )
            end)
            if ok then
                return item
            end
            client.error_log('radiant: colour picker [' .. name .. '] failed -> ' .. tostring(item))
            return { get = function () return r, g, b, 255 end, set_callback = function () end }
        end
        general.accent_from = new_accent('Accent', 'accent_from', 244, 220, 150)
        general.accent_to   = new_accent('Accent 2', 'accent_to', 12, 0, 2)
        local function accent_hex()
            return utils.to_hex(general.accent_from:get())
        end
        local CATEGORY = {
            [general.tabs.global]  = 15,
            [general.tabs.ragebot] = 0,
            [general.tabs.config]  = 14
        }
        local PAGE_ANTIAIM = { ['☇ Builder'] = 6, ['☈ Features'] = 7, ['☄ Exploits'] = 16, ['☯ Defensive'] = 18 }
        local PAGE_VISUALS = { ['✎ Changers'] = 10, ['➿ Interface'] = 11, ['✦ World'] = 17 }
        function general.get_page_item()
            local tab = general.tab:get()
            if tab == general.tabs.antiaim then return general.page_antiaim_slider end
            if tab == general.tabs.visuals then return general.page_visuals_slider end

            return nil
        end
        function general.get_category()
            local tab = general.tab:get()
            if tab == general.tabs.antiaim then
                return PAGE_ANTIAIM[general.page_antiaim_options[general.page_antiaim_slider:get()]] or 6
            end
            if tab == general.tabs.visuals then
                return PAGE_VISUALS[general.page_visuals_options[general.page_visuals_slider:get()]] or 10
            end
            if tab == general.tabs.misc then
                return 1
            end
            return CATEGORY[tab] or 15
        end
        local function page_title(title)
            return title
        end
        general.page_separator = menu.new(
            ui.new_label, 'AA', 'Anti-aimbot angles', '\n'
        )
        local title_cache = { }
        local function apply_title(item, key, value)
            if title_cache[key] ~= value then
                title_cache[key] = value
                item:set(value)
            end
        end
        function general.refresh_titles()
            apply_title(general.stats.header, 'stats', page_title('Stats'))
        end
        function general.update_animation()
            apply_title(general.wordmark, 'wordmark', radiant_wordmark())
            general.refresh_titles()
        end
        general.accent_from:set_callback(function () general.refresh_titles() end)
        general.accent_to:set_callback(function () general.refresh_titles() end)
        general.global = { } do
            general.stats = { } do
                general.stats.header = menu.new(
                    ui.new_label, 'AA', 'Anti-aimbot angles', page_title('Stats')
                )
                general.stats.session    = menu.new(ui.new_label, 'AA', 'Anti-aimbot angles', 'Session: 0 kills / 0 deaths')
                general.stats.session_kd = menu.new(ui.new_label, 'AA', 'Anti-aimbot angles', 'Session K/D: 0.00')
                general.stats.total      = menu.new(ui.new_label, 'AA', 'Anti-aimbot angles', 'Total: 0 kills / 0 deaths')
                general.stats.total_kd   = menu.new(ui.new_label, 'AA', 'Anti-aimbot angles', 'Total K/D: 0.00')
                general.stats.hours      = menu.new(ui.new_label, 'AA', 'Anti-aimbot angles', 'Playtime: 0.0 h')
                general.stats.uptime     = menu.new(ui.new_label, 'AA', 'Anti-aimbot angles', 'Uptime: 00:00:00')
                general.stats.reset = menu.new(
                    ui.new_button, 'AA', 'Anti-aimbot angles',
                    'Reset statistics', function ()
                        if general.stats.on_reset ~= nil then
                            general.stats.on_reset()
                        end
                    end
                )
                general.stats.separator = menu.new(
                    ui.new_label, 'AA', 'Anti-aimbot angles', '\n'
                )
            end
            general.global.download_assets = menu.new(
                ui.new_button, 'AA', 'Other',
                'Download phrases', function()
                    if general.global.on_download_phrases ~= nil then
                        general.global.on_download_phrases()
                    end
                end
            )
            general.global.separator = menu.new(
                ui.new_label, 'AA', 'Anti-aimbot angles', '\n'
            )
        end
        local callbacks do
            local ref_menu_color = ui.reference('Misc', 'Settings', 'Menu color')
            local function on_menu_color(item)
                general.refresh_titles()
            end
            ui_callback.set(
                ref_menu_color,
                on_menu_color
            )
        end
        session_stats.ref = general.stats
        general.stats.on_reset = function ()
            session_stats.reset()
            session_stats.display()
            logging.success('Statistics reset.')
        end
        resource.general = general
    end)
    if not ok_general then
        client.error_log('radiant: menu/general block failed -> ' .. tostring(err_general))
        error('radiant: menu/general block failed -> ' .. tostring(err_general))
    end
    do
        local emoji = { textures = { } }
        local glyph = {
            discord = '✓', build = '', clock = '',
            crosshair = '✣', developer = '', evaded = '', harmed = '✣',
            hotkeys = '', log_kill = '', shared = '', spec = '',
            talk = '', user = '⌂', antiaim = '↻', config = '',
            global = '⌂', misc = '', ragebot = '✣'
        }
        local function find(text, start)
            local pos = start or 1
            while true do
                local first, last, code = text:find(':([%w_%-]+):', pos)
                if first == nil then return nil end
                code = code:lower()
                if glyph[code] ~= nil then return first, last, code end
                pos = last + 1
            end
        end
        function emoji.has_emoji(text)
            return type(text) == 'string' and find(text, 1) ~= nil
        end
        function emoji.sanitize(text)
            local clean = tostring(text or ''):gsub(':([%w_%-]+):', function(code)
                return glyph[code:lower()] or ':' .. code .. ':'
            end)
            return clean
        end
        function emoji.measure(flags, text)
            return renderer.measure_text(flags, emoji.sanitize(text)) or 0
        end
        emoji.width = emoji.measure
        function emoji.draw(x, y, r, g, b, a, flags, text)
            local clean = emoji.sanitize(text)
            renderer.text(x, y, r, g, b, a, flags, nil, clean)
            return x + (renderer.measure_text(flags, clean) or 0)
        end
        emoji.text = emoji.draw
        function emoji.icon_size(code, size)
            local icon = glyph[code]
            if icon == nil then return 0, size or 11 end
            return renderer.measure_text('', icon) or 0, size or 11
        end
        function emoji.draw_icon(code, x, y, alpha)
            local icon = glyph[code]
            if icon == nil then return x end
            renderer.text(x, y, 255, 255, 255, alpha or 255, '', 0, icon)
            return x + (renderer.measure_text('', icon) or 0)
        end
        emoji.find = find
        resource.emoji = emoji
    end
    local main = { } do
        local ragebot = { } do
            local function rage_key(text, key)
                return new_key(text, key)
            end
            local jumpscout_fix = { } do
                jumpscout_fix.enabled = config_system.push(
                    'Ragebot', 'jumpscout_fix.enabled', menu.new(
                        ui.new_checkbox, 'AA', 'Anti-aimbot angles', rage_key('Jumpscout', 'js')
                    )
                )
                jumpscout_fix.enabled:set_callback(function(item)
                    local value = item:get()
                    if not jumpscout_fix_controller.set_enabled(value) and value then
                        item:set(false)
                    end
                end, true)
                ragebot.jumpscout_fix = jumpscout_fix
            end
            local prediction = { } do
                prediction.enabled = config_system.push(
                    'Ragebot', 'prediction.enabled', menu.new(
                        ui.new_checkbox, 'AA', 'Anti-aimbot angles', rage_key('Predict', 'pred')
                    )
                )
                prediction.mode = config_system.push(
                    'Ragebot', 'prediction.mode', menu.new(
                        ui.new_combobox, 'AA', 'Anti-aimbot angles', rage_key('Predict mode', 'predm'), {
                            '<20',
                            '>40'
                        }
                    )
                )

                local anti_defensive_on = false
                local function current_team()
                    local me = entity.get_local_player()
                    if me == nil then
                        return nil
                    end
                    local team = entity.get_prop(me, 'm_iTeamNum')
                    if team == 2 or team == 3 then
                        return team
                    end
                    return nil
                end
                local function set_lagcompensation(value)
                    client.exec('cl_lagcompensation ' .. tostring(value))
                end
                prediction.anti_defensive = menu.new(
                    ui.new_button, 'AA', 'Anti-aimbot angles', 'Anti-defensive mode', function()
                        if true then
                            return
                        end
                        if not prediction.enabled:get() then
                            client.color_log(255, 170, 90,
                                'Enable Predict first, then use Anti-defensive mode.')
                            return
                        end
                        local team = current_team()
                        if team == nil then
                            client.color_log(255, 100, 100,
                                'Join a team before using Anti-defensive mode.')
                            return
                        end
                        anti_defensive_on = not anti_defensive_on
                        local lagcomp = anti_defensive_on and 0 or 1
                        client.exec('kill; jointeam 1; cl_lagcompensation '
                            .. tostring(lagcomp)
                            .. '; jointeam ' .. tostring(team) .. ';')
                        client.color_log(160, 200, 255,
                            'Anti-defensive ' .. (anti_defensive_on and 'on' or 'off')
                            .. ', cl_lagcompensation ' .. tostring(lagcomp) .. '.')
                    end
                )

                client.set_event_callback('shutdown', function()
                    if anti_defensive_on then
                        anti_defensive_on = false
                        set_lagcompensation(1)
                    end
                end)
                ragebot.prediction = prediction
            end
            local auto_teleport = { } do
                auto_teleport.enabled = config_system.push(
                    'Ragebot', 'auto_teleport.enabled', menu.new(
                        ui.new_checkbox, 'AA', 'Anti-aimbot angles', rage_key('Auto teleport', 'at')
                    )
                )
                auto_teleport.hotkey = config_system.push(
                    'Ragebot', 'auto_teleport.hotkey', menu.new(
                        ui.new_hotkey, 'AA', 'Anti-aimbot angles', rage_key('Auto teleport key', 'atk'), true
                    )
                )
                auto_teleport.ensure_landing = config_system.push(
                    'Ragebot', 'auto_teleport.ensure_landing', menu.new(
                        ui.new_checkbox, 'AA', 'Anti-aimbot angles', rage_key('Ensure landing', 'atl')
                    )
                )
                auto_teleport.allow_pistols = config_system.push(
                    'Ragebot', 'auto_teleport.allow_pistols', menu.new(
                        ui.new_checkbox, 'AA', 'Anti-aimbot angles', rage_key('Allow pistols', 'atp')
                    )
                )
                ragebot.auto_teleport = auto_teleport
            end
            local dt_bug_fix = { } do
                dt_bug_fix.enabled = config_system.push(
                    'Ragebot', 'dt_bug_fix.enabled', menu.new(
                        ui.new_checkbox, 'AA', 'Anti-aimbot angles', rage_key('DT bug fix', 'dtf')
                    )
                )
                ragebot.dt_bug_fix = dt_bug_fix
            end
            local hideshots_fix = { } do
                hideshots_fix.enabled = config_system.push(
                    'Ragebot', 'hideshots_fix.enabled', menu.new(
                        ui.new_checkbox, 'AA', 'Anti-aimbot angles', rage_key('Hideshots fix', 'hsf')
                    )
                )
                ragebot.hideshots_fix = hideshots_fix
            end
            local hitscan_fix = { } do
                hitscan_fix.enabled = config_system.push(
                    'Ragebot', 'hitscan_fix.enabled', menu.new(
                        ui.new_checkbox, 'AA', 'Anti-aimbot angles', rage_key('Hitscan fix', 'hcf')
                    )
                )
                hitscan_fix.spread_samples = config_system.push(
                    'Ragebot', 'hitscan_fix.spread_samples', menu.new(
                        ui.new_checkbox, 'AA', 'Anti-aimbot angles', rage_key('HS spread samples', 'hss')
                    )
                )
                hitscan_fix.sample_count = config_system.push(
                    'Ragebot', 'hitscan_fix.sample_count', menu.new(
                        ui.new_slider, 'AA', 'Anti-aimbot angles', rage_key('HS sample count', 'hsc'), 128, 512, 512
                    )
                )
                hitscan_fix.fixed_seed_order = config_system.push(
                    'Ragebot', 'hitscan_fix.fixed_seed_order', menu.new(
                        ui.new_checkbox, 'AA', 'Anti-aimbot angles', rage_key('HS fixed seed order', 'hsso')
                    )
                )
                hitscan_fix.percent_cap = { } do
                    hitscan_fix.percent_cap.enabled = config_system.push(
                        'Ragebot', 'hitscan_fix.percent_cap.enabled', menu.new(
                            ui.new_checkbox, 'AA', 'Anti-aimbot angles', rage_key('HC percent cap', 'hcpc')
                        )
                    )
                    hitscan_fix.percent_cap.value = config_system.push(
                        'Ragebot', 'hitscan_fix.percent_cap.value', menu.new(
                            ui.new_slider, 'AA', 'Anti-aimbot angles', rage_key('HC max percent', 'hcmp'), 1, 100, 76, true, '%'
                        )
                    )
                end
                hitscan_fix.hitbox_cap = { } do
                    hitscan_fix.hitbox_cap.enabled = config_system.push(
                        'Ragebot', 'hitscan_fix.hitbox_cap.enabled', menu.new(
                            ui.new_checkbox, 'AA', 'Anti-aimbot angles', rage_key('HS hitbox cap', 'hshc')
                        )
                    )
                    hitscan_fix.hitbox_cap.value = config_system.push(
                        'Ragebot', 'hitscan_fix.hitbox_cap.value', menu.new(
                            ui.new_slider, 'AA', 'Anti-aimbot angles', rage_key('HS hitboxes', 'hshv'), 1, 19, 18
                        )
                    )
                end
                hitscan_fix.hitbox_mask = { } do
                    hitscan_fix.hitbox_mask.enabled = config_system.push(
                        'Ragebot', 'hitscan_fix.hitbox_mask.enabled', menu.new(
                            ui.new_checkbox, 'AA', 'Anti-aimbot angles', rage_key('HS hitbox mask', 'hshm')
                        )
                    )
                    hitscan_fix.hitbox_mask.value = config_system.push(
                        'Ragebot', 'hitscan_fix.hitbox_mask.value', menu.new(
                            ui.new_slider, 'AA', 'Anti-aimbot angles', rage_key('HS mask value', 'hsmv'), 1, 255, 255
                        )
                    )
                end
                hitscan_fix.distance_bypass = config_system.push(
                    'Ragebot', 'hitscan_fix.distance_bypass', menu.new(
                        ui.new_checkbox, 'AA', 'Anti-aimbot angles', rage_key('HS distance mask bypass', 'hsdb')
                    )
                )
                hitscan_fix.spread_samples:set(true)
                hitscan_fix.fixed_seed_order:set(true)
                hitscan_fix.percent_cap.enabled:set(true)
                hitscan_fix.hitbox_cap.enabled:set(true)
                hitscan_fix.hitbox_mask.enabled:set(true)
                hitscan_fix.distance_bypass:set(true)
                ragebot.hitscan_fix = hitscan_fix
            end
            main.ragebot = ragebot
        end
        local miscellaneous = { } do
            local fps_optimize = { } do
                fps_optimize.enabled = config_system.push(
                    'Miscellaneous', 'fps_optimize.enabled', menu.new(
                        ui.new_checkbox, 'AA', 'Anti-aimbot angles', new_key('Fps optimize')
                    )
                )
                fps_optimize.list = config_system.push(
                    'Miscellaneous', 'fps_optimize.list', menu.new(
                        ui.new_multiselect, 'AA', 'Anti-aimbot angles', new_key('Optimizations'), {
                            'Blood',
                            'Bloom',
                            'Decals',
                            'Shadows',
                            'Sprites',
                            'Particles',
                            'Ropes',
                            'Dynamic lights',
                            'Map details',
                            'Weapon effects'
                        }
                    )
                )
                fps_optimize.separator = menu.new(
                    ui.new_label, 'AA', 'Anti-aimbot angles', '\n'
                )
                lock_unselection(fps_optimize.list, {
                    'Blood',
                    'Decals',
                    'Sprites',
                    'Ropes',
                    'Dynamic lights',
                    'Weapon effects'
                })
                miscellaneous.fps_optimize = fps_optimize
            end
            local trash_talk = { } do
                trash_talk.enabled = config_system.push(
                    'Miscellaneous', 'trash_talk.enabled', menu.new(
                        ui.new_checkbox, 'AA', 'Anti-aimbot angles', new_key('Trash talk')
                    )
                )
                trash_talk.triggers = config_system.push(
                    'Miscellaneous', 'trash_talk.triggers', menu.new(
                        ui.new_multiselect, 'AA', 'Anti-aimbot angles', new_key('Triggers'), {
                            'On Kill',
                            'On Death',
                            'Revenge'
                        }
                    )
                )
                trash_talk.cooldown = config_system.push(
                    'Miscellaneous', 'trash_talk.cooldown', menu.new(
                        ui.new_slider, 'AA', 'Anti-aimbot angles', new_key('Cooldown'),
                        200, 3000, 1200, true, 'ms'
                    )
                )
                trash_talk.separator = menu.new(
                    ui.new_label, 'AA', 'Anti-aimbot angles', '\n'
                )
                lock_unselection(trash_talk.triggers, { 'On Kill', 'On Death' })
                miscellaneous.trash_talk = trash_talk
            end
            local clantag = { } do
                clantag.enabled = config_system.push(
                    'Miscellaneous', 'clantag.enabled', menu.new(
                        ui.new_checkbox, 'AA', 'Anti-aimbot angles', new_key('Clantag')
                    )
                )
                miscellaneous.clantag = clantag
            end
            local fast_ladder = { } do
                fast_ladder.enabled = config_system.push(
                    'Miscellaneous', 'fast_ladder.enabled', menu.new(
                        ui.new_checkbox, 'AA', 'Anti-aimbot angles', new_key('Fast ladder')
                    )
                )
                miscellaneous.fast_ladder = fast_ladder
            end
            local console_filter = { } do
                console_filter.enabled = config_system.push(
                    'Miscellaneous', 'console_filter.enabled', menu.new(
                        ui.new_checkbox, 'AA', 'Anti-aimbot angles', new_key('Console filter')
                    )
                )
                miscellaneous.console_filter = console_filter
            end
            local reveal = {} do
                reveal.select = config_system.push('Miscellaneous', 'reveal.select', menu.new(
                    ui.new_multiselect, 'AA', 'Anti-aimbot angles', new_key('Reveal'),
                    {'Enemy chat', 'Cheat', 'Resolver mode'}))
                miscellaneous.reveal = reveal
                miscellaneous.reveal_enemy_team_chat = {enabled = {
                    get = function() return reveal.select:get('Enemy chat') end,
                    set_callback = function(_, callback, immediate)
                        reveal.select:set_callback(function() callback(miscellaneous.reveal_enemy_team_chat.enabled) end, immediate)
                    end
                }}
            end
            main.miscellaneous = miscellaneous
        end
        local animations = { } do
            animations.air_legs = config_system.push(
                'Animations', 'anim_breaker.air_legs', menu.new(
                    ui.new_combobox, 'AA', 'Other', new_key('Air legs'), {
                        'Off',
                        'Static',
                        'Moonwalk',
                        'Kangaroo'
                    }
                )
            )
            animations.air_legs_weight = config_system.push(
                'Animations', 'anim_breaker.air_legs_weight', menu.new(
                    ui.new_slider, 'AA', 'Other', new_key('Weight'), 0, 100, 100, true, '%'
                )
            )
            animations.ground_legs = config_system.push(
                'Animations', 'anim_breaker.ground_legs', menu.new(
                    ui.new_combobox, 'AA', 'Other', new_key('Ground legs'), {
                        'Off',
                        'Static',
                        'Jitter',
                        'Moonwalk',
                        'Kangaroo',
                        'Pacan4ik'
                    }
                )
            )
            animations.legs_offset_1 = config_system.push(
                'Animations', 'anim_breaker.legs_offset_1', menu.new(
                    ui.new_slider, 'AA', 'Other', new_key('Offset 1'), 0, 100, 100
                )
            )
            animations.legs_offset_2 = config_system.push(
                'Animations', 'anim_breaker.legs_offset_2', menu.new(
                    ui.new_slider, 'AA', 'Other', new_key('Offset 2'), 0, 100, 100
                )
            )
            animations.legs_jitter_time = config_system.push(
                'Animations', 'anim_breaker.legs_jitter_time', menu.new(
                    ui.new_slider, 'AA', 'Other', new_key('Jitter time'), 1, 8, 2, true, 't'
                )
            )
            animations.options = config_system.push(
                'Animations', 'anim_breaker.options', menu.new(
                    ui.new_multiselect, 'AA', 'Other', new_key('Options'), {
                        'Move lean',
                        'Smooth animfix',
                        'Pitch zero on land'
                    }
                )
            )
            animations.move_lean = config_system.push(
                'Animations', 'anim_breaker.move_lean', menu.new(
                    ui.new_slider, 'AA', 'Other', new_key('Move lean'), -1, 100, -1, true, '', 1, {
                        [-1] = 'Off'
                    }
                )
            )
            main.animations = animations
        end
        local warmup_cfg do
            local warmup_button = menu.new(
                ui.new_button, 'AA', 'Other', 'Warmup cfg', function()
                    local map = globals.mapname()
                    local me = entity.get_local_player()
                    if not map or not me then
                        client.color_log(255, 130, 130, 'Join a local practice server first.')
                        return
                    end
                    client.exec(table.concat({
                        'sv_cheats 1', 'bot_quota 0', 'bot_kick',
                        'mp_limitteams 0', 'mp_autoteambalance 0',
                        'mp_warmup_end', 'mp_freezetime 0',
                        'mp_roundtime 60', 'mp_roundtime_defuse 60', 'mp_roundtime_hostage 60',
                        'mp_ignore_round_win_conditions 1',
                        'mp_respawn_on_death_ct 1', 'mp_respawn_on_death_t 1',
                        'mp_maxmoney 60000', 'mp_startmoney 60000', 'mp_afterroundmoney 60000',
                        'mp_buy_anywhere 1', 'mp_buytime 9999',
                        'sv_infinite_ammo 1', 'ammo_grenade_limit_total 5',
                        'mp_ct_default_grenades "weapon_flashbang weapon_hegrenade weapon_smokegrenade weapon_decoy weapon_incgrenade"',
                        'mp_t_default_grenades "weapon_flashbang weapon_hegrenade weapon_smokegrenade weapon_decoy weapon_molotov"',
                        'sv_grenade_trajectory 1', 'sv_grenade_trajectory_time 10',
                        'sv_showimpacts 1', 'sv_showimpacts_time 10',
                        'mp_restartgame 1'
                    }, '; '))
                    client.delay_call(2.5, function()
                        local current = entity.get_local_player()
                        if globals.mapname() ~= map or current ~= me or not entity.is_alive(current) then return end
                        client.exec('buy flashbang; buy hegrenade; buy smokegrenade; buy decoy; buy molotov; buy incgrenade')
                    end)
                end
            )
            main.miscellaneous.warmup_cfg = warmup_button
        end
        local autobuy = { } do
            autobuy.enabled = config_system.push(
                'Autobuy', 'buy_bot.enabled', menu.new(
                    ui.new_checkbox, 'AA', 'Other', new_key('Enabled')
                )
            )
            autobuy.primary = config_system.push(
                'Autobuy', 'buy_bot.primary', menu.new(
                    ui.new_combobox, 'AA', 'Other', new_key('Primary'), {
                        'Off',
                        'AWP',
                        'Scout',
                        'G3SG1 / SCAR-20'
                    }
                )
            )
            autobuy.alternative = config_system.push(
                'Autobuy', 'buy_bot.alternative', menu.new(
                    ui.new_combobox, 'AA', 'Other', new_key('Alternative'), {
                        'Off',
                        'Scout',
                        'G3SG1 / SCAR-20'
                    }
                )
            )
            autobuy.secondary = config_system.push(
                'Autobuy', 'buy_bot.secondary', menu.new(
                    ui.new_combobox, 'AA', 'Other', new_key('Secondary'), {
                        'Off',
                        'P250',
                        'Elites',
                        'Five-seven / Tec-9 / CZ75',
                        'Deagle / Revolver'
                    }
                )
            )
            autobuy.equipment = config_system.push(
                'Autobuy', 'buy_bot.equipment', menu.new(
                    ui.new_multiselect, 'AA', 'Other', new_key('Equipment'), {
                        'Kevlar',
                        'Kevlar + Helmet',
                        'Defuse kit',
                        'HE',
                        'Smoke',
                        'Molotov',
                        'Taser'
                    }
                )
            )
            autobuy.ignore_pistol_round = config_system.push(
                'Autobuy', 'buy_bot.ignore_pistol_round', menu.new(
                    ui.new_checkbox, 'AA', 'Other', new_key('Ignore pistol round')
                )
            )
            autobuy.only_16k = config_system.push(
                'Autobuy', 'buy_bot.only_16k', menu.new(
                    ui.new_checkbox, 'AA', 'Other', new_key('Only $16k')
                )
            )
            main.autobuy = autobuy
        end
        local logging_system = { } do
            local main_color_list = {
                { 'Hit', color(224, 244, 255, 255) },
                { 'Miss', color(160, 190, 220, 255) },
                { 'Event', color(120, 200, 255, 255) }
            }
            logging_system.enabled = config_system.push(
                'Hitlogs', 'logging_system.enabled', menu.new(
                    ui.new_checkbox, 'AA', 'Anti-aimbot angles', new_key('Hitlogs')
                )
            )
            logging_system.events = config_system.push(
                'Hitlogs', 'logging_system.events', menu.new(
                    ui.new_multiselect, 'AA', 'Anti-aimbot angles', new_key('Events'), {
                        'Aimbot',
                        'Purchase',
                        'Kill',
                        'Evaded shot'
                    }
                )
            )
            logging_system.output = config_system.push(
                'Hitlogs', 'logging_system.output', menu.new(
                    ui.new_multiselect, 'AA', 'Anti-aimbot angles', new_key('Output'), {
                        'Console',
                        'Events',
                        'Under crosshair'
                    }
                )
            )
            logging_system.events_font = config_system.push(
                'Hitlogs', 'logging_system.events_font', menu.new(
                    ui.new_combobox, 'AA', 'Anti-aimbot angles', new_key('Events font'), {
                        'Default',
                        'Modern'
                    }
                )
            )
            logging_system.offset_y = config_system.push(
                'Hitlogs', 'logging_system.offset_y', menu.new(
                    ui.new_slider, 'AA', 'Anti-aimbot angles', new_key('Offset Y'), 0, 100, 100, true, '%'
                )
            )
            logging_system.duration = config_system.push(
                'Hitlogs', 'logging_system.duration', menu.new(
                    ui.new_slider, 'AA', 'Anti-aimbot angles', new_key('Duration'), 5, 40, 20, true, 's.', 0.1
                )
            )
            logging_system.card_limit = config_system.push(
                'Hitlogs', 'logging_system.card_limit', menu.new(
                    ui.new_slider, 'AA', 'Anti-aimbot angles', new_key('Lines limit'), 1, 6, 4, true, ''
                )
            )
            logging_system.card_rounding = config_system.push(
                'Hitlogs', 'logging_system.card_rounding', menu.new(
                    ui.new_slider, 'AA', 'Anti-aimbot angles', new_key('Cards rounding'), 0, 20, 14, true, ''
                )
            )
            logging_system.console_text_style = config_system.push(
                'Hitlogs', 'logging_system.console_text_style', menu.new(
                    ui.new_combobox, 'AA', 'Anti-aimbot angles', new_key('Console text style'), {
                        'Default',
                        'New'
                    }
                )
            )
            logging_system.crosshair_text_style = config_system.push(
                'Hitlogs', 'logging_system.crosshair_text_style', menu.new(
                    ui.new_combobox, 'AA', 'Anti-aimbot angles', new_key('Crosshair text style'), {
                        'Default',
                        'New',
                        'Glass'
                    }
                )
            )
            for i = 1, #main_color_list do
                local values = main_color_list[i]
                local name = values[1]
                local col = values[2]
                local items = { }
                local color_key = string.format('%s_color', name:lower())
                local label_name = string.format('%s color', name)
                local picker_name = string.format('%s color picker', name)
                items.label = menu.new(
                    ui.new_label, 'AA', 'Anti-aimbot angles', new_key(label_name, 'logging_system')
                )
                items.color = config_system.push(
                    'Hitlogs', string.format('logging_system.%s', color_key), menu.new(
                        ui.new_color_picker, 'AA', 'Anti-aimbot angles', new_key(picker_name, 'logging_system'), col:unpack()
                    )
                )
                logging_system[name] = items
            end
            logging_system.color_separator = menu.new(
                ui.new_label, 'AA', 'Anti-aimbot angles', '\n'
            )
            lock_unselection(logging_system.output)
            lock_unselection(logging_system.events)
            logging_system.main_color_list = main_color_list
            main.logging_system = logging_system
        end
        resource.main = main
    end
    local antiaim = { } do
        local builder = { } do
            local function builder_key(label, id)
                return label .. '\a00000000' .. tostring(id) .. '\aFFFFFFFF'
            end
            local function has_yaw_directions(state)
                return state == 'Moving'
                    or state == 'Air'
                    or state == 'Air-Crouch'
                    or state == 'Move-Crouch'
            end
            local function create_builder_items(state, team, std_key)
                local items = { }
                local is_default = state == 'Default'
                local is_legit_aa = state == 'Legit AA'
                local is_freestanding = state == 'Freestanding'
                local function hash(key)
                    return team .. ':' .. state .. ':' .. key
                end
                if std_key ~= nil then
                    function hash(key)
                        return state .. ':' .. team .. ':' .. key .. ':' .. std_key
                    end
                end
                if not is_default then
                    local enabled_name = string.format(
                        'Override %s', state
                    )
                    items.enabled = config_system.push(
                        'Builder', hash 'enabled', menu.new(
                            ui.new_checkbox, 'AA', 'Anti-aimbot angles', builder_key(
                                enabled_name, hash 'enabled'
                            )
                        )
                    )
                end
                if is_legit_aa then
                    items.bomb_e_fix = config_system.push(
                        'Builder', hash 'bomb_e_fix', menu.new(
                            ui.new_checkbox, 'AA', 'Anti-aimbot angles', builder_key(
                                'Bomb E fix', hash 'bomb_e_fix'
                            )
                        )
                    )
                end
                items.yaw_base = config_system.push(
                    'Builder', hash 'yaw_base', menu.new(
                        ui.new_combobox, 'AA', 'Anti-aimbot angles', builder_key('Yaw base', hash 'yaw_base'), {
                            'Local view',
                            'At targets'
                        }
                    )
                )
                if not is_freestanding then
                    items.yaw_type = config_system.push(
                        'Builder', hash 'yaw_type', menu.new(
                            ui.new_combobox, 'AA', 'Anti-aimbot angles', builder_key('Yaw', hash 'yaw_type'), {
                                '180',
                                'Off',
                                'Spin',
                                'Static',
                                'Crosshair',
                                '1-way',
                                '2-way',
                                '3-way',
                                'Left & Right'
                            }
                        )
                    )
                    if has_yaw_directions(state) then
                        items.yaw_direction = config_system.push(
                            'Builder', hash 'yaw_direction', menu.new(
                                ui.new_combobox, 'AA', 'Anti-aimbot angles', builder_key('Yaw direction', hash 'yaw_direction'), {
                                    'General', unpack(const.crouch_dirs)
                                }
                            )
                        )
                    end
                    items.yaw_amount = config_system.push(
                        'Builder', hash 'yaw_amount', menu.new(
                            ui.new_slider, 'AA', 'Anti-aimbot angles', builder_key('\nYaw custom', hash 'yaw_amount'), -180, 180, 0, true, '°'
                        )
                    )
                    items.yaw_left = config_system.push(
                        'Builder', hash 'yaw_left', menu.new(
                            ui.new_slider, 'AA', 'Anti-aimbot angles', builder_key('Yaw left', hash 'yaw_left'), -180, 180, 0, true, '°'
                        )
                    )
                    items.yaw_right = config_system.push(
                        'Builder', hash 'yaw_right', menu.new(
                            ui.new_slider, 'AA', 'Anti-aimbot angles', builder_key('Yaw right', hash 'yaw_right'), -180, 180, 0, true, '°'
                        )
                    )
                    items.yaw_delayed_switch = config_system.push(
                        'Builder', hash 'yaw_delayed_switch', menu.new(
                            ui.new_checkbox, 'AA', 'Anti-aimbot angles', builder_key('Yaw delayed switch', hash 'yaw_delayed_switch')
                        )
                    )
                    items.yaw_switch_delay = config_system.push(
                        'Builder', hash 'yaw_switch_delay', menu.new(
                            ui.new_slider, 'AA', 'Anti-aimbot angles', builder_key('Yaw delayed switch: Delay', hash 'yaw_switch_delay'), 1, 12, 6, true, 't'
                        )
                    )
                    items.yaw_switch_delay_second = config_system.push(
                        'Builder', hash 'yaw_switch_delay_second', menu.new(
                            ui.new_slider, 'AA', 'Anti-aimbot angles', builder_key('Yaw delayed switch: Delay second', hash 'yaw_switch_delay_second'), 1, 12, 6, true, 't'
                        )
                    )
                    items.yaw_delay = config_system.push(
                        'Builder', hash 'yaw_delay', menu.new(
                            ui.new_slider, 'AA', 'Anti-aimbot angles', builder_key('Yaw delay', hash 'yaw_delay'), 1, 64, 5, true, 't'
                        )
                    )
                    items.yaw_delay_second = config_system.push(
                        'Builder', hash 'yaw_delay_second', menu.new(
                            ui.new_slider, 'AA', 'Anti-aimbot angles', builder_key('Yaw delay second', hash 'yaw_delay_second'), 1, 64, 5, true, 't'
                        )
                    )
                    if has_yaw_directions(state) then
                        for i = 1, #const.crouch_dirs do
                            local dir = const.crouch_dirs[i]
                            items['enabled_dir_' .. dir] = config_system.push(
                                'Builder', hash('enabled_dir_' .. dir), menu.new(
                                    ui.new_checkbox, 'AA', 'Anti-aimbot angles', builder_key('Enable ' .. dir, hash('enabled_dir_' .. dir))
                                )
                            )
                            items['yaw_left_dir_' .. dir] = config_system.push(
                                'Builder', hash('yaw_left_dir_' .. dir), menu.new(
                                    ui.new_slider, 'AA', 'Anti-aimbot angles', builder_key('Yaw left', hash('yaw_left_dir_' .. dir)), -180, 180, 0, true, '°'
                                )
                            )
                                items['yaw_right_dir_' .. dir] = config_system.push(
                                    'Builder', hash('yaw_right_dir_' .. dir), menu.new(
                                        ui.new_slider, 'AA', 'Anti-aimbot angles', builder_key('Yaw right', hash('yaw_right_dir_' .. dir)), -180, 180, 0, true, '°'
                                    )
                                )
                        end
                    end
                    items.yaw_jitter = config_system.push(
                        'Builder', hash 'yaw_jitter', menu.new(
                            ui.new_combobox, 'AA', 'Anti-aimbot angles', builder_key('Yaw jitter', hash 'yaw_jitter'), {
                                'Off',
                                'Offset',
                                'Center',
                                'Random',
                                'Skitter'
                            }
                        )
                    )
                    items.jitter_offset = config_system.push(
                        'Builder', hash 'jitter_offset', menu.new(
                            ui.new_slider, 'AA', 'Anti-aimbot angles', builder_key('\n', hash 'jitter_offset'), -180, 180, 0, true, '°'
                        )
                    )
                    items.jitter_random = config_system.push(
                        'Builder', hash 'jitter_random', menu.new(
                            ui.new_slider, 'AA', 'Anti-aimbot angles', builder_key('Yaw jitter: Randomize', hash 'jitter_random'), -180, 180, 0, true, '°', 1, {
                                [0] = 'Off'
                            }
                        )
                    )
                end
                items.body_yaw = config_system.push(
                    'Builder', hash 'body_yaw', menu.new(
                        ui.new_combobox, 'AA', 'Anti-aimbot angles', builder_key('Body yaw', hash 'body_yaw'), {
                            'Off',
                            'Opposite',
                            'Static',
                            'Jitter'
                        }
                    )
                )
                items.body_yaw_offset = config_system.push(
                    'Builder', hash 'body_yaw_offset', menu.new(
                        ui.new_slider, 'AA', 'Anti-aimbot angles', builder_key('\n', hash 'body_yaw_offset'), -180, 180, 0, true, '°'
                    )
                )
                items.freestanding_body_yaw = config_system.push(
                    'Builder', hash 'freestanding_body_yaw', menu.new(
                        ui.new_checkbox, 'AA', 'Anti-aimbot angles', builder_key(
                            'Freestanding body yaw', hash 'freestanding_body_yaw'
                        )
                    )
                )
                if state ~= 'Fakelag' then
                    items.delay_from = config_system.push(
                        'Builder', hash 'delay_from', menu.new(
                            ui.new_slider, 'AA', 'Anti-aimbot angles', builder_key('Delay from', hash 'delay_from'), 1, 8, 1, true, 't', 1, {
                                [1] = 'Off'
                            }
                        )
                    )
                    items.delay_to = config_system.push(
                        'Builder', hash 'delay_to', menu.new(
                            ui.new_slider, 'AA', 'Anti-aimbot angles', builder_key('Delay to', hash 'delay_to'), 1, 8, 1, true, 't', 1, {
                                [1] = 'Off'
                            }
                        )
                    )
                    items.invert_chance = config_system.push(
                        'Builder', hash 'invert_chance', menu.new(
                            ui.new_slider, 'AA', 'Anti-aimbot angles', builder_key('Invert chance', hash 'invert_chance'), 0, 100, 100, true, '%'
                        )
                    )
                end
                return items
            end
            local function get_items(state, team)
                local items = builder[state]
                if items == nil then
                    return nil
                end
                return items[team]
            end
            local function get_values(items)
                local data = { }
                if items.angles ~= nil then
                    data.angles = { enabled = { true } }
                    for k, v in pairs(items.angles) do
                        data.angles[k] = { v:get() }
                    end
                end
                return data
            end
            local function set_values(items, data)
                menu_logic.lock_updates()
                if items.angles ~= nil and data.angles ~= nil then
                    for k, v in pairs(data.angles) do
                        local item = items.angles[k]
                        if item == nil then
                            goto continue
                        end
                        if item.type == 'label' then
                            goto continue
                        end
                        item:set(unpack(v))
                        ::continue::
                    end
                end
                menu_logic.unlock_updates()
            end
            builder.state = menu.new(
                ui.new_combobox, 'AA', 'Anti-aimbot angles',
                '⇄ Anti-aim state', const.states
            )
            for i = 1, #const.states do
                local state = const.states[i]
                local items = { }
                items.team = menu.new(
                    ui.new_combobox, 'AA', 'Anti-aimbot angles',
                    'Team / ' .. state, const.teams
                )
                for j = 1, #const.teams do
                    local team = const.teams[j]
                    local team_items = { }
                    team_items.angles = create_builder_items(
                        state, team, nil
                    )
                    team_items.separator = menu.new(
                        ui.new_label, 'AA', 'Anti-aimbot angles', '\n'
                    )
                    local destination = team == 'Counter-Terrorist'
                        and 'Terrorist' or 'Counter-Terrorist'
                    local short_team = team == 'Terrorist' and 'T' or 'CT'
                    team_items.send_to_another_team = menu.new(
                        ui.new_button, 'AA', 'Anti-aimbot angles',
                        'Copy ' .. state .. ' / ' .. short_team .. ' → ' .. destination,
                        function()
                            local target = get_items(state, destination)
                            if target == nil then return end
                            local ok, err = pcall(set_values, target, get_values(team_items))
                            if not ok then
                                logging.error('Copy failed: ' .. tostring(err))
                                return
                            end
                            logging.success('Copied ' .. state .. ' to ' .. destination)
                        end
                    )
                    team_items.shuffle_current_state = menu.new(
                        ui.new_button, 'AA', 'Anti-aimbot angles',
                        'Shuffle current state: ' .. state .. ' / ' .. short_team,
                        function()
                            local angles = team_items.angles
                            if angles == nil then return end
                            local function choose(options)
                                return options[utils.random_int(1, #options)]
                            end
                            local function change(key, value)
                                local control = angles[key]
                                if control ~= nil then control:set(value) end
                            end
                            local function roll_bool()
                                return utils.random_int(0, 1) == 1
                            end
                            menu_logic.lock_updates()
                            local ok, err = pcall(function()
                                change('enabled', true)
                                change('bomb_e_fix', roll_bool())
                                change('yaw_base', choose({ 'Local view', 'At targets' }))
                                change('yaw_type', choose({
                                    '180', 'Spin', 'Static', 'Crosshair', '1-way',
                                    '2-way', '3-way', 'Left & Right'
                                }))
                                change('yaw_amount', utils.random_int(-180, 180))
                                change('yaw_left', utils.random_int(-120, -10))
                                change('yaw_right', utils.random_int(10, 120))
                                change('yaw_delayed_switch', roll_bool())
                                change('yaw_switch_delay', utils.random_int(1, 12))
                                change('yaw_switch_delay_second', utils.random_int(1, 12))
                                change('yaw_delay', utils.random_int(1, 64))
                                change('yaw_delay_second', utils.random_int(1, 64))
                                for index = 1, #const.crouch_dirs do
                                    local direction = const.crouch_dirs[index]
                                    change('enabled_dir_' .. direction, roll_bool())
                                    change('yaw_left_dir_' .. direction,
                                        utils.random_int(-120, -10))
                                    change('yaw_right_dir_' .. direction,
                                        utils.random_int(10, 120))
                                end
                                change('yaw_jitter', choose({
                                    'Off', 'Offset', 'Center', 'Random', 'Skitter'
                                }))
                                change('jitter_offset', utils.random_int(-90, 90))
                                change('jitter_random', utils.random_int(0, 75))
                                change('body_yaw', choose({
                                    'Opposite', 'Static', 'Jitter'
                                }))
                                change('body_yaw_offset', utils.random_int(-180, 180))
                                change('freestanding_body_yaw', roll_bool())
                                local delay_a = utils.random_int(1, 8)
                                change('delay_from', delay_a)
                                change('delay_to', utils.random_int(delay_a, 8))
                                change('invert_chance', utils.random_int(25, 100))
                            end)
                            menu_logic.unlock_updates()
                            menu_logic.update()
                            if not ok then
                                logging.error('Shuffle failed: ' .. tostring(err))
                            else
                                logging.success('Shuffled ' .. state .. ' / ' .. team)
                            end
                        end
                    )
                    items[team] = team_items
                end
                builder[state] = items
            end
            antiaim.builder = builder
        end
        local features = { } do
            local legit = { }
            legit.enabled = config_system.push('Features', 'legit_aa.enabled', menu.new(
                ui.new_checkbox, 'AA', 'Anti-aimbot angles', new_key('Legit AA')
            ))
            legit.fixes = config_system.push('Features', 'legit_aa.fixes', menu.new(
                ui.new_multiselect, 'AA', 'Anti-aimbot angles', new_key('Legit AA fixes'),
                {'General', 'Bomb'}
            ))
            legit.separator = menu.new(ui.new_label, 'AA', 'Anti-aimbot angles', '\n')
            features.legit_aa = legit
            local avoid_backstab = { } do
                avoid_backstab.enabled = config_system.push(
                    'Features', 'avoid_backstab.enabled', menu.new(
                        ui.new_checkbox, 'AA', 'Anti-aimbot angles', 'Avoid backstab'
                    )
                )
                avoid_backstab.distance = config_system.push(
                    'Features', 'avoid_backstab.distance', menu.new(
                        ui.new_slider, 'AA', 'Anti-aimbot angles', new_key('Distance'), 150, 320, 240, true, 'u'
                    )
                )
                avoid_backstab.separator = menu.new(
                    ui.new_label, 'AA', 'Anti-aimbot angles', '\n'
                )
                features.avoid_backstab = avoid_backstab
            end
            local safe_head = { } do
                safe_head.enabled = config_system.push(
                    'Features', 'safe_head.enabled', menu.new(
                        ui.new_checkbox, 'AA', 'Anti-aimbot angles', new_key('Safe head')
                    )
                )
                safe_head.conditions = config_system.push(
                    'Features', 'safe_head.conditions', menu.new(
                        ui.new_multiselect, 'AA', 'Anti-aimbot angles', new_key('Conditions'), {
                            'Standing',
                            'Crouch',
                            'Air crouch knife',
                            'Distance'
                        }
                    )
                )
                safe_head.separator = menu.new(
                    ui.new_label, 'AA', 'Anti-aimbot angles', '\n'
                )
                lock_unselection(safe_head.conditions)
                features.safe_head = safe_head
            end
            local warmup_round_end = { } do
                warmup_round_end.enabled = config_system.push(
                    'Features', 'warmup_round_end.enabled', menu.new(
                        ui.new_multiselect, 'AA', 'Anti-aimbot angles', new_key('Override spinner'), {
                            'Warmup',
                            'No enemies'
                        }
                    )
                )
                features.warmup_round_end = warmup_round_end
            end
            local dynamic_desync = { } do
                dynamic_desync.enabled = config_system.push(
                    'Features', 'dynamic_desync.enabled', menu.new(
                        ui.new_checkbox, 'AA', 'Anti-aimbot angles', new_key('Dynamic desync')
                    )
                )
                dynamic_desync.hotkey = config_system.push(
                    'Features', 'dynamic_desync.hotkey', menu.new(
                        ui.new_hotkey, 'AA', 'Anti-aimbot angles', new_key('Hotkey'), true
                    )
                )
                dynamic_desync.separator = menu.new(
                    ui.new_label, 'AA', 'Anti-aimbot angles', '\n'
                )
                features.dynamic_desync = dynamic_desync
            end
            antiaim.features = features
        end
        do
            local d = { }
            d.enabled = config_system.push('Defensive', 'defensive.enabled', menu.new(
                ui.new_checkbox, 'AA', 'Anti-aimbot angles', new_key('Defensive AA')))
            d.mode = config_system.push('Defensive', 'defensive.mode', menu.new(
                ui.new_multiselect, 'AA', 'Anti-aimbot angles', new_key('Defensive mode'),
                {'On Shot Anti Aim', 'Double Tap'}))
            d.state = config_system.push('Defensive', 'defensive.state', menu.new(
                ui.new_multiselect, 'AA', 'Anti-aimbot angles', new_key('Defensive state'),
                {'Air', 'Air Crouch', 'Standing', 'Moving', 'Slow Walk', 'Crouched', 'On Peek'}))
            d.pitch = config_system.push('Defensive', 'defensive.pitch', menu.new(
                ui.new_combobox, 'AA', 'Anti-aimbot angles', new_key('Defensive pitch'),
                {'Default', 'Zero', 'Up', 'Up Switch', 'Down Switch', 'Random'}))
            d.yaw = config_system.push('Defensive', 'defensive.yaw', menu.new(
                ui.new_combobox, 'AA', 'Anti-aimbot angles', new_key('Defensive yaw'),
                {'Default', 'Sideways', 'Forward', 'Spinbot', '3-Way', '5-Way', 'Random'}))
            antiaim.defensive = d
        end
        local hotkeys = { } do
            local edge_yaw = { } do
                edge_yaw.enabled = config_system.push(
                    'Hotkeys', 'edge_yaw.enabled', menu.new(
                        ui.new_checkbox, 'AA', 'Anti-aimbot angles', new_key('Edge yaw')
                    )
                )
                edge_yaw.hotkey = config_system.push(
                    'Hotkeys', 'edge_yaw.hotkey', menu.new(
                        ui.new_hotkey, 'AA', 'Anti-aimbot angles', new_key('Hotkey'), true
                    )
                )
                edge_yaw.disablers = config_system.push(
                    'Hotkeys', 'edge_yaw.disablers', menu.new(
                        ui.new_multiselect, 'AA', 'Anti-aimbot angles', new_key('Disablers'), {
                            'Standing',
                            'Moving',
                            'Slow Walk',
                            'Air',
                            'Crouched'
                        }
                    )
                )
                hotkeys.edge_yaw = edge_yaw
            end
            local freestanding = { } do
                freestanding.enabled = config_system.push(
                    'Hotkeys', 'freestanding.enabled', menu.new(
                        ui.new_checkbox, 'AA', 'Anti-aimbot angles', new_key('Freestanding')
                    )
                )
                freestanding.hotkey = config_system.push(
                    'Hotkeys', 'freestanding.hotkey', menu.new(
                        ui.new_hotkey, 'AA', 'Anti-aimbot angles', new_key('Hotkey'), true
                    )
                )
                freestanding.disablers = config_system.push(
                    'Hotkeys', 'freestanding.disablers', menu.new(
                        ui.new_multiselect, 'AA', 'Anti-aimbot angles', new_key('Disablers'), {
                            'Standing',
                            'Moving',
                            'Slow Walk',
                            'Air',
                            'Crouched'
                        }
                    )
                )
                freestanding.separator = menu.new(
                    ui.new_label, 'AA', 'Anti-aimbot angles', '\n'
                )
                hotkeys.freestanding = freestanding
            end
            local manual_yaw = { } do
                manual_yaw.enabled = config_system.push(
                    'Hotkeys', 'manual_yaw.enabled', menu.new(
                        ui.new_checkbox, 'AA', 'Anti-aimbot angles', new_key('Manual Yaw')
                    )
                )
                manual_yaw.options = config_system.push(
                    'Hotkeys', 'manual_yaw.options', menu.new(
                        ui.new_multiselect, 'AA', 'Anti-aimbot angles', new_key('Options'), {
                            'Disable yaw modifiers',
                            'Freestanding body',
                            'On shot',
                        }
                    )
                )
                manual_yaw.reset_hotkey = config_system.push(
                    'Hotkeys', 'manual_yaw.reset_hotkey', menu.new(
                        ui.new_hotkey, 'AA', 'Anti-aimbot angles', new_key(
                            'Reset  ', 'manual_yaw'
                        )
                    )
                )
                manual_yaw.left_hotkey = config_system.push(
                    'Hotkeys', 'manual_yaw.left_hotkey', menu.new(
                        ui.new_hotkey, 'AA', 'Anti-aimbot angles', new_key(
                            'Left  ', 'manual_yaw'
                        )
                    )
                )
                manual_yaw.right_hotkey = config_system.push(
                    'Hotkeys', 'manual_yaw.right_hotkey', menu.new(
                        ui.new_hotkey, 'AA', 'Anti-aimbot angles', new_key(
                            'Right  ', 'manual_yaw'
                        )
                    )
                )
                manual_yaw.forward_hotkey = config_system.push(
                    'Hotkeys', 'manual_yaw.forward_hotkey', menu.new(
                        ui.new_hotkey, 'AA', 'Anti-aimbot angles', new_key(
                            'Forward  ', 'manual_yaw'
                        )
                    )
                )
                manual_yaw.backward_hotkey = config_system.push(
                    'Hotkeys', 'manual_yaw.backward_hotkey', menu.new(
                        ui.new_hotkey, 'AA', 'Anti-aimbot angles', new_key(
                            'Backward  ', 'manual_yaw'
                        )
                    )
                )
                manual_yaw.manual_arrows = config_system.push(
                    'Hotkeys', 'manual_yaw.manual_arrows', menu.new(
                        ui.new_combobox, 'AA', 'Anti-aimbot angles', new_key('Manual arrows'), {
                            'Off',
                            'Classic',
                            'Modern',
                            'Teamskeet'
                        }
                    )
                )
                manual_yaw.arrows_offset = config_system.push(
                    'Hotkeys', 'manual_yaw.arrows_offset', menu.new(
                        ui.new_slider, 'AA', 'Anti-aimbot angles', new_key('Arrows offset'), 8, 128, 40, true, 'px'
                    )
                )
                manual_yaw.arrows_color = config_system.push(
                    'Hotkeys', 'manual_yaw.arrows_color', menu.new(
                        ui.new_color_picker, 'AA', 'Anti-aimbot angles', new_key('Arrows color'), 214, 240, 255, 255
                    )
                )
                manual_yaw.desync_color = config_system.push(
                    'Hotkeys', 'manual_yaw.desync_color', menu.new(
                        ui.new_color_picker, 'AA', 'Anti-aimbot angles', new_key('Desync color'), 35, 128, 255, 255
                    )
                )
                manual_yaw.separator = menu.new(
                    ui.new_label, 'AA', 'Anti-aimbot angles', '\n'
                )
                manual_yaw.reset_hotkey:set 'On hotkey'
                manual_yaw.left_hotkey:set 'Toggle'
                manual_yaw.right_hotkey:set 'Toggle'
                manual_yaw.forward_hotkey:set 'Toggle'
                manual_yaw.backward_hotkey:set 'Toggle'
                hotkeys.manual_yaw = manual_yaw
            end
            local roll_aa = { } do
                roll_aa.enabled = config_system.push(
                    'Hotkeys', 'roll_aa.enabled', menu.new(
                        ui.new_checkbox, 'AA', 'Anti-aimbot angles', new_key('Roll AA')
                    )
                )
                roll_aa.hotkey = config_system.push(
                    'Hotkeys', 'roll_aa.hotkey', menu.new(
                        ui.new_hotkey, 'AA', 'Anti-aimbot angles', new_key('Hotkey'), true
                    )
                )
                roll_aa.value = config_system.push(
                    'Hotkeys', 'roll_aa.value', menu.new(
                        ui.new_slider, 'AA', 'Anti-aimbot angles', new_key('Value'), -90, 90, 0, true, '°'
                    )
                )
                roll_aa.on_manual_yaw = config_system.push(
                    'Hotkeys', 'roll_aa.on_manual_yaw', menu.new(
                        ui.new_checkbox, 'AA', 'Anti-aimbot angles', new_key('On manual yaw')
                    )
                )
                roll_aa.separator = menu.new(
                    ui.new_label, 'AA', 'Anti-aimbot angles', '\n'
                )
                hotkeys.roll_aa = roll_aa
            end
            antiaim.hotkeys = hotkeys
        end
        do
            local exploits = {
                roll_aa = antiaim.hotkeys.roll_aa,
                dynamic_desync = antiaim.features.dynamic_desync
            }
            exploits.extended_yaw = {
                enabled = config_system.push('Exploits', 'extended_yaw.enabled', menu.new(
                    ui.new_checkbox, 'AA', 'Anti-aimbot angles', new_key('Extended yaw \aFF4444FF[experimental]\aFFFFFFFF')
                )),
                separator = menu.new(ui.new_label, 'AA', 'Anti-aimbot angles', '\n')
            }
            do
                local e=exploits.extended_yaw
                e.side=config_system.push('Exploits','extended_yaw.side',menu.new(ui.new_combobox,'AA','Anti-aimbot angles',new_key('Extended side','extended_side'),{'Left','Right','Alternate'}))
                e.amount=config_system.push('Exploits','extended_yaw.amount',menu.new(ui.new_slider,'AA','Anti-aimbot angles',new_key('Extended yaw offset','extended_amount'),0,120,35,true,'°'))
                e.body=config_system.push('Exploits','extended_yaw.body',menu.new(ui.new_slider,'AA','Anti-aimbot angles',new_key('Extended body yaw','extended_body'),0,60,60,true,'°'))
                e.interval=config_system.push('Exploits','extended_yaw.interval',menu.new(ui.new_slider,'AA','Anti-aimbot angles',new_key('Side switch interval','extended_interval'),200,3000,1200,true,'ms'))
                e.manual=config_system.push('Exploits','extended_yaw.manual',menu.new(ui.new_checkbox,'AA','Anti-aimbot angles',new_key('Allow on manual yaw','extended_manual')))
                e.indicator=config_system.push('Exploits','extended_yaw.indicator',menu.new(ui.new_checkbox,'AA','Anti-aimbot angles',new_key('Extended status','extended_indicator')))
            end
            antiaim.exploits = exploits
        end
        local fakelag = { } do
            local HOTKEY_MODE = {
                [0] = 'Always on',
                [1] = 'On hotkey',
                [2] = 'Toggle',
                [3] = 'Off hotkey'
            }
            local function get_hotkey_value(_, mode, key)
                return HOTKEY_MODE[mode], key or 0
            end
            fakelag.enabled = menu.new(
                ui.new_checkbox, 'AA', 'Other', new_key('Enabled')
            )
            fakelag.hotkey = menu.new(
                ui.new_hotkey, 'AA', 'Other', new_key('Hotkey'), true
            )
            fakelag.amount = menu.new(
                ui.new_combobox, 'AA', 'Other', new_key('Amount'), {
                    'Dynamic',
                    'Maximum',
                    'Fluctuate'
                }
            )
            fakelag.variance = menu.new(
                ui.new_slider, 'AA', 'Other', new_key('Variance'), 0, 100, 0, true, '%'
            )
            fakelag.limit = menu.new(
                ui.new_slider, 'AA', 'Other', new_key('Limit'), 1, 24, 1, true, 't'
            )
            fakelag.force_choke = config_system.push(
                'Features', 'fakelag.force_choke', menu.new(
                    ui.new_checkbox, 'AA', 'Other', new_key('Force choke')
                )
            )
            fakelag.unsafe_choke = config_system.push(
                'Features', 'fakelag.unsafe_choke', menu.new(
                    ui.new_checkbox, 'AA', 'Other', new_key('Unsafe choke')
                )
            )
            fakelag.enabled:set(ui.get(software.antiaimbot.fake_lag.enabled[1]))
            fakelag.hotkey:set(get_hotkey_value(ui.get(software.antiaimbot.fake_lag.enabled[2])))
            fakelag.amount:set(ui.get(software.antiaimbot.fake_lag.amount))
            fakelag.variance:set(ui.get(software.antiaimbot.fake_lag.variance))
            fakelag.limit:set(ui.get(software.antiaimbot.fake_lag.limit))
            antiaim.fakelag = fakelag
        end
        resource.antiaim = antiaim
    end
    local render = { } do
        local changers = { } do
            local aspect_ratio = { } do
                aspect_ratio.enabled = config_system.push(
                    'Changers', 'aspect_ratio.enabled', menu.new(
                        ui.new_checkbox, 'AA', 'Anti-aimbot angles', new_key('Aspect ratio')
                    )
                )
                aspect_ratio.value = config_system.push(
                    'Changers', 'aspect_ratio.value', menu.new(
                        ui.new_slider, 'AA', 'Anti-aimbot angles', new_key('\n'), 0, 200, 133, true, '', 0.01
                    )
                )
                aspect_ratio.separator = menu.new(
                    ui.new_label, 'AA', 'Anti-aimbot angles', '\n'
                )
                changers.aspect_ratio = aspect_ratio
local shot_skeleton do
    local enabled = config_system.push('Changers', 'shot_skeleton.enabled', menu.new(
        ui.new_checkbox, 'AA', 'Anti-aimbot angles', new_key('Shot skeleton')
    ))
    local color = config_system.push('Changers', 'shot_skeleton.color', menu.new(
        ui.new_color_picker, 'AA', 'Anti-aimbot angles', new_key('Skeleton color'),
        232, 244, 255, 220
    ))
    skeleton_items = { enabled = enabled, color = color }
    local until_time = 0
    client.set_event_callback('weapon_fire', function(e)
        if not enabled:get() or e == nil or e.userid == nil then
            return
        end
        local me = entity.get_local_player()
        if me ~= nil and client.userid_to_entindex(e.userid) == me then
            until_time = globals.realtime() + 0.25
        end
    end)
    local function bone(x1, y1, x2, y2, r, g, b, a)
        renderer.line(x1, y1, x2, y2, r, g, b, a)
    end
    local function draw()
        if not enabled:get() or globals.realtime() > until_time then
            return
        end
        if renderer.world_to_screen == nil then
            return
        end
        local me = entity.get_local_player()
        if me == nil then
            return
        end
        local r, g, b, a = color:get()
        local enemies = entity.get_players(true) or { }
        for i = 1, #enemies do
            local enemy = enemies[i]
            if entity.is_alive(enemy) then
                local x, y, z = entity.get_prop(enemy, 'm_vecOrigin')
                if x ~= nil then
                    local hx, hy = renderer.world_to_screen(x, y, z + 64)
                    local nx, ny = renderer.world_to_screen(x, y, z + 52)
                    local px, py = renderer.world_to_screen(x, y, z + 32)
                    local lx, ly = renderer.world_to_screen(x + 10, y + 10, z)
                    local rx, ry = renderer.world_to_screen(x - 10, y - 10, z)
                    if hx ~= nil and nx ~= nil and px ~= nil and lx ~= nil and rx ~= nil then
                        bone(hx, hy, nx, ny, r, g, b, a)
                        bone(nx, ny, px, py, r, g, b, a)
                        bone(px, py, lx, ly, r, g, b, a)
                        bone(px, py, rx, ry, r, g, b, a)
                    end
                end
            end
        end
    end
    client.set_event_callback('paint', function()
        pcall(draw)
    end)
end
local bullet_tracer do
    local enabled = config_system.push('Changers', 'bullet_tracer.enabled', menu.new(
        ui.new_checkbox, 'AA', 'Anti-aimbot angles', new_key('Bullet tracer')
    ))
    local color = config_system.push('Changers', 'bullet_tracer.color', menu.new(
        ui.new_color_picker, 'AA', 'Anti-aimbot angles', new_key('Tracer color'),
        244, 220, 150, 230
    ))
    local life = config_system.push('Changers', 'bullet_tracer.life', menu.new(
        ui.new_slider, 'AA', 'Anti-aimbot angles', new_key('Tracer life'),
        100, 1500, 600, true, 'ms'
    ))
    tracer_items = { enabled = enabled, color = color, life = life }
    local tracers = { }
    client.set_event_callback('bullet_impact', function(e)
        if not enabled:get() or e == nil or e.userid == nil then
            return
        end
        local me = entity.get_local_player()
        if me == nil or client.userid_to_entindex(e.userid) ~= me then
            return
        end
        local ix, iy, iz = tonumber(e.x), tonumber(e.y), tonumber(e.z)
        if ix == nil or iy == nil or iz == nil then
            return
        end
        local sx, sy, sz
        local ok_eye, ex, ey, ez = pcall(client.eye_position)
        if ok_eye and ex ~= nil then
            sx, sy, sz = ex, ey, ez
        else
            local ox, oy, oz = entity.get_prop(me, 'm_vecOrigin')
            if ox == nil then
                return
            end
            sx, sy, sz = ox, oy, oz + (entity.get_prop(me, 'm_vecViewOffset[2]') or 64)
        end
        tracers[globals.tickcount()] = {
            x1 = sx, y1 = sy, z1 = sz,
            x2 = ix, y2 = iy, z2 = iz,
            t = globals.realtime()
        }
        local count = 0
        for _ in pairs(tracers) do
            count = count + 1
        end
        if count > 24 then
            local oldest_key, oldest_t
            for k, v in pairs(tracers) do
                if oldest_t == nil or v.t < oldest_t then
                    oldest_key, oldest_t = k, v.t
                end
            end
            tracers[oldest_key] = nil
        end
    end)
    local function draw()
        if not enabled:get() then
            return
        end
        if renderer.world_to_screen == nil then
            return
        end
        local now = globals.realtime()
        local duration = math.max(0.1, life:get() / 1000)
        local r, g, b, a = color:get()
        for key, tracer in pairs(tracers) do
            local age = now - tracer.t
            if age > duration then
                tracers[key] = nil
            else
                local x1, y1 = renderer.world_to_screen(tracer.x1, tracer.y1, tracer.z1)
                local x2, y2 = renderer.world_to_screen(tracer.x2, tracer.y2, tracer.z2)
                if x1 ~= nil and x2 ~= nil then
                    local fade = math.floor(a * (1 - age / duration))
                    renderer.line(x1, y1, x2, y2, r, g, b, math.max(0, math.min(255, fade)))
                end
            end
        end
    end
    client.set_event_callback('paint', function()
        pcall(draw)
    end)
end
            end
            local third_person = { } do
                third_person.enabled = config_system.push(
                    'Changers', 'third_person.enabled', menu.new(
                        ui.new_checkbox, 'AA', 'Anti-aimbot angles', new_key('Third person')
                    )
                )
                third_person.distance = config_system.push(
                    'Changers', 'third_person.distance', menu.new(
                        ui.new_slider, 'AA', 'Anti-aimbot angles', new_key('Distance'), 0, 180, 100
                    )
                )
                third_person.zoom_speed = config_system.push(
                    'Changers', 'third_person.zoom_speed', menu.new(
                        ui.new_slider, 'AA', 'Anti-aimbot angles', new_key('Zoom speed'), 1, 100, 25, true, '%', 1, {
                            [1] = 'None'
                        }
                    )
                )
                third_person.separator = menu.new(
                    ui.new_label, 'AA', 'Anti-aimbot angles', '\n'
                )
                changers.third_person = third_person
            end
            local viewmodel = { } do
                viewmodel.enabled = config_system.push(
                    'Changers', 'viewmodel.enabled', menu.new(
                        ui.new_checkbox, 'AA', 'Anti-aimbot angles', new_key('Viewmodel')
                    )
                )
                viewmodel.fov = config_system.push(
                    'Changers', 'viewmodel.fov', menu.new(
                        ui.new_slider, 'AA', 'Anti-aimbot angles', new_key('Field of fov'), 0, 1000, 680, true, '°', 0.1
                    )
                )
                viewmodel.offset_x = config_system.push(
                    'Changers', 'viewmodel.offset_x', menu.new(
                        ui.new_slider, 'AA', 'Anti-aimbot angles', new_key('Offset X'), -100, 100, 25, true, '', 0.1
                    )
                )
                viewmodel.offset_y = config_system.push(
                    'Changers', 'viewmodel.offset_y', menu.new(
                        ui.new_slider, 'AA', 'Anti-aimbot angles', new_key('Offset Y'), -100, 100, 25, true, '', 0.1
                    )
                )
                viewmodel.offset_z = config_system.push(
                    'Changers', 'viewmodel.offset_z', menu.new(
                        ui.new_slider, 'AA', 'Anti-aimbot angles', new_key('Offset Z'), -100, 100, 25, true, '', 0.1
                    )
                )
                viewmodel.options = config_system.push(
                    'Changers', 'viewmodel.options', menu.new(
                        ui.new_multiselect, 'AA', 'Anti-aimbot angles', new_key('Options'), {
                            'Legacy animation',
                            'Scope down sight',
                            'Viewmodel in scope',
                            'Opposite knife hand'
                        }
                    )
                )
                viewmodel.separator = menu.new(
                    ui.new_label, 'AA', 'Anti-aimbot angles', '\n'
                )
                changers.viewmodel = viewmodel
            end
            local custom_scope = { } do
                custom_scope.enabled = config_system.push(
                    'Interface', 'custom_scope.enabled', menu.new(
                        ui.new_checkbox, 'AA', 'Anti-aimbot angles', new_key('Custom scope')
                    )
                )
                custom_scope.color = config_system.push(
                    'Interface', 'custom_scope.color', menu.new(
                        ui.new_color_picker, 'AA', 'Anti-aimbot angles', new_key('Custom scope color'), 255, 255, 255, 200
                    )
                )
                custom_scope.style = config_system.push(
                    'Interface', 'custom_scope.style', menu.new(
                        ui.new_combobox, 'AA', 'Anti-aimbot angles', new_key('Style'), {
                            'Default',
                            'New',
                            'Rotated'
                        }
                    )
                )
                custom_scope.exclude = config_system.push(
                    'Interface', 'custom_scope.exclude', menu.new(
                        ui.new_multiselect, 'AA', 'Anti-aimbot angles', new_key('Exclude'), {
                            'Left',
                            'Right',
                            'Top',
                            'Bottom'
                        }
                    )
                )
                custom_scope.position = config_system.push(
                    'Interface', 'custom_scope.position', menu.new(
                        ui.new_slider, 'AA', 'Anti-aimbot angles', new_key('Position'), 0, 500, 105
                    )
                )
                custom_scope.offset = config_system.push(
                    'Interface', 'custom_scope.offset', menu.new(
                        ui.new_slider, 'AA', 'Anti-aimbot angles', new_key('Offset'), 0, 500, 10
                    )
                )
                custom_scope.start_fade = config_system.push(
                    'Interface', 'custom_scope.start_fade', menu.new(
                        ui.new_slider, 'AA', 'Anti-aimbot angles', new_key('Start fade'), 5, 50, 50, true, '%'
                    )
                )
                custom_scope.animation_speed = config_system.push(
                    'Interface', 'custom_scope.animation_speed', menu.new(
                        ui.new_slider, 'AA', 'Anti-aimbot angles', new_key('Animation speed'), 1, 50, 20
                    )
                )
                custom_scope.zoom = config_system.push('Interface', 'custom_scope.zoom', menu.new(
                    ui.new_checkbox, 'AA', 'Anti-aimbot angles', new_key('Animation zoom')
                ))
                custom_scope.zoom_fov = config_system.push('Interface', 'custom_scope.zoom_fov', menu.new(
                    ui.new_slider, 'AA', 'Anti-aimbot angles', new_key('Amount FOV'), -40, 70, 0, true, '°'
                ))
                custom_scope.zoom_speed = config_system.push('Interface', 'custom_scope.zoom_speed', menu.new(
                    ui.new_slider, 'AA', 'Anti-aimbot angles', new_key('Zoom animation speed'), 1, 30, 12
                ))
                custom_scope.separator = menu.new(
                    ui.new_label, 'AA', 'Anti-aimbot angles', '\n'
                )
                changers.custom_scope = custom_scope
            end
            render.changers = changers
        end
        local user_interface = { } do
            local watermark = resource.early_watermark or { }
            user_interface.watermark = watermark
            local hud_lists = { } do
                hud_lists.keybinds = config_system.push(
                    'Changers', 'hud.keybinds', menu.new(
                        ui.new_checkbox, 'AA', 'Anti-aimbot angles', new_key('Radiant Keybinds')
                    )
                )
                hud_lists.spectators = config_system.push(
                    'Changers', 'hud.spectators', menu.new(
                        ui.new_checkbox, 'AA', 'Anti-aimbot angles', new_key('Radiant Spectators')
                    )
                )
                hud_lists.separator = menu.new(
                    ui.new_label, 'AA', 'Anti-aimbot angles', '\n'
                )
                user_interface.hud_lists = hud_lists
            end

            local indicators = { } do
                indicators.enabled = config_system.push(
                    'Interface', 'indicators.enabled', menu.new(
                        ui.new_checkbox, 'AA', 'Anti-aimbot angles', new_key('Indicators')
                    )
                )
                indicators.style = config_system.push(
                    'Interface', 'indicators.style', menu.new(
                        ui.new_combobox, 'AA', 'Anti-aimbot angles', new_key('Style'), {
                            'Default',
                            'Cosmic'
                        }
                    )
                )
                indicators.select = config_system.push(
                    'Interface', 'indicators.select', menu.new(
                        ui.new_multiselect, 'AA', 'Anti-aimbot angles', new_key('Select'), {
                            'State',
                            'Double tap',
                            'Hide shots',
                            'Body aim'
                        }
                    )
                )
                indicators.offset = config_system.push(
                    'Interface', 'indicators.offset', menu.new(
                        ui.new_slider, 'AA', 'Anti-aimbot angles', new_key('Offset'), 5, 60, 25, true, 'px'
                    )
                )
                indicators.accent_label = menu.new(
                    ui.new_label, 'AA', 'Anti-aimbot angles', new_key('Accent color')
                )
                indicators.accent_color = config_system.push(
                    'Interface', 'indicators.accent_color', menu.new(
                        ui.new_color_picker, 'AA', 'Anti-aimbot angles', new_key('Accent color picker'), 214, 240, 255, 255
                    )
                )
                indicators.secondary_label = menu.new(
                    ui.new_label, 'AA', 'Anti-aimbot angles', new_key('Secondary color')
                )
                indicators.secondary_color = config_system.push(
                    'Interface', 'indicators.secondary_color', menu.new(
                        ui.new_color_picker, 'AA', 'Anti-aimbot angles', new_key('Secondary color picker'), 145, 196, 235, 255
                    )
                )
                indicators.separator = menu.new(
                    ui.new_label, 'AA', 'Anti-aimbot angles', '\n'
                )
                user_interface.indicators = indicators
            end
            local console_color = { } do
                console_color.enabled = config_system.push(
                    'visuals', 'console_color.enabled', menu.new(
                        ui.new_checkbox, 'AA', 'Anti-aimbot angles', new_key('Console color')
                    )
                )
                console_color.color = config_system.push(
                    'visuals', 'console_color.color', menu.new(
                        ui.new_color_picker, 'AA', 'Anti-aimbot angles', new_key('Console color picker'), 170, 170, 170, 200
                    )
                )
                user_interface.console_color = console_color
            end
            local damage_indicator = { } do
                damage_indicator.enabled = config_system.push(
                    'Interface', 'damage_indicator.enabled', menu.new(
                        ui.new_checkbox, 'AA', 'Anti-aimbot angles', new_key('Damage indicator')
                    )
                )
                damage_indicator.only_if_active = config_system.push(
                    'Interface', 'damage_indicator.only_if_active', menu.new(
                        ui.new_checkbox, 'AA', 'Anti-aimbot angles', new_key('Only if active')
                    )
                )
                damage_indicator.font = config_system.push(
                    'Interface', 'damage_indicator.font', menu.new(
                        ui.new_combobox, 'AA', 'Anti-aimbot angles', new_key('Font'), {
                            'Default',
                            'Small',
                            'Bold'
                        }
                    )
                )
                damage_indicator.offset = config_system.push(
                    'Interface', 'damage_indicator.offset', menu.new(
                        ui.new_slider, 'AA', 'Anti-aimbot angles', new_key('Offset'), 1, 24, 8, true, 'px'
                    )
                )
                damage_indicator.active_label = menu.new(
                    ui.new_label, 'AA', 'Anti-aimbot angles', new_key('Active color')
                )
                damage_indicator.active_color = config_system.push(
                    'Interface', 'damage_indicator.active_color', menu.new(
                        ui.new_color_picker, 'AA', 'Anti-aimbot angles', new_key('Active color picker'), 255, 255, 255, 255
                    )
                )
                damage_indicator.inactive_label = menu.new(
                    ui.new_label, 'AA', 'Anti-aimbot angles', new_key('Inactive color')
                )
                damage_indicator.inactive_color = config_system.push(
                    'Interface', 'damage_indicator.inactive_color', menu.new(
                        ui.new_color_picker, 'AA', 'Anti-aimbot angles', new_key('Inactive color picker'), 255, 255, 255, 150
                    )
                )
                damage_indicator.separator = menu.new(
                    ui.new_label, 'AA', 'Anti-aimbot angles', '\n'
                )
                user_interface.damage_indicator = damage_indicator
            end
            local menu_animations = { } do
                menu_animations.enabled = config_system.push(
                    'Interface', 'menu_animations.enabled', menu.new(
                        ui.new_checkbox, 'AA', 'Anti-aimbot angles', new_key('Menu Animations')
                    )
                )
                menu_animations.enabled:set_callback(function(item)
                    if not menu_animation_controller.set_enabled(item:get()) then
                        item:set(false)
                    end
                end, true)
                user_interface.menu_animations = menu_animations
            end
            render.user_interface = user_interface
        end
        local hit_markers = { } do
            hit_markers.select = config_system.push('Interface','markers.select',menu.new(
                ui.new_multiselect,'AA','Anti-aimbot angles',new_key('Markers','markers'),
                {'Damage','Screen','Kill particles'}))
            local damage_marker = { } do
                damage_marker.enabled = config_system.push(
                    'Interface', 'damage_marker.enabled', menu.new(
                        ui.new_checkbox, 'AA', 'Anti-aimbot angles', new_key('Damage marker')
                    )
                )
                damage_marker.font = config_system.push(
                    'Interface', 'damage_marker.font', menu.new(
                        ui.new_combobox, 'AA', 'Anti-aimbot angles', new_key('Font'), {
                            'Default',
                            'Bold'
                        }
                    )
                )
                damage_marker.body_label = menu.new(
                    ui.new_label, 'AA', 'Anti-aimbot angles', new_key('Body color')
                )
                damage_marker.body_color = config_system.push(
                    'Interface', 'damage_marker.body_color', menu.new(
                        ui.new_color_picker, 'AA', 'Anti-aimbot angles', new_key('Body color picker'), 255, 255, 255, 255
                    )
                )
                damage_marker.head_label = menu.new(
                    ui.new_label, 'AA', 'Anti-aimbot angles', new_key('Head color')
                )
                damage_marker.head_color = config_system.push(
                    'Interface', 'damage_marker.head_color', menu.new(
                        ui.new_color_picker, 'AA', 'Anti-aimbot angles', new_key('Head color picker'), 244, 220, 150, 255
                    )
                )
                damage_marker.mismatch_label = menu.new(
                    ui.new_label, 'AA', 'Anti-aimbot angles', new_key('Mismatch color')
                )
                damage_marker.mismatch_color = config_system.push(
                    'Interface', 'damage_marker.mismatch_color', menu.new(
                        ui.new_color_picker, 'AA', 'Anti-aimbot angles', new_key('Mismatch color picker'), 246, 178, 140, 255
                    )
                )
                damage_marker.speed = config_system.push(
                    'Interface', 'damage_marker.speed', menu.new(
                        ui.new_slider, 'AA', 'Anti-aimbot angles', new_key('Speed'), 0, 128, 58, true, ''
                    )
                )
                damage_marker.duration = config_system.push(
                    'Interface', 'damage_marker.duration', menu.new(
                        ui.new_slider, 'AA', 'Anti-aimbot angles', new_key('Duration'), 1, 8, 4, true, 's'
                    )
                )
                hit_markers.damage_marker = damage_marker
            end
            local screen_marker = { } do
                screen_marker.enabled = config_system.push(
                    'Interface', 'screen_marker.enabled', menu.new(
                        ui.new_checkbox, 'AA', 'Anti-aimbot angles', new_key('Screen marker')
                    )
                )
                screen_marker.color = config_system.push(
                    'Interface', 'screen_marker.color', menu.new(
                        ui.new_color_picker, 'AA', 'Anti-aimbot angles', new_key('Screen marker color'), 255, 255, 255, 200
                    )
                )
                hit_markers.screen_marker = screen_marker
            end
            local world_marker = { } do
                world_marker.enabled = config_system.push(
                    'Interface', 'world_marker.enabled', menu.new(
                        ui.new_checkbox, 'AA', 'Anti-aimbot angles', new_key('World marker')
                    )
                )
                world_marker.horizontal_label = menu.new(
                    ui.new_label, 'AA', 'Anti-aimbot angles', new_key('Horizontal color')
                )
                world_marker.horizontal_color = config_system.push(
                    'Interface', 'world_marker.horizontal_color', menu.new(
                        ui.new_color_picker, 'AA', 'Anti-aimbot angles', new_key('Horizontal color picker'), 176, 220, 255, 255
                    )
                )
                world_marker.vertical_label = menu.new(
                    ui.new_label, 'AA', 'Anti-aimbot angles', new_key('Vertical color')
                )
                world_marker.vertical_color = config_system.push(
                    'Interface', 'world_marker.vertical_color', menu.new(
                        ui.new_color_picker, 'AA', 'Anti-aimbot angles', new_key('Vertical color picker'), 244, 220, 150, 255
                    )
                )
                world_marker.size = config_system.push(
                    'Interface', 'world_marker.size', menu.new(
                        ui.new_slider, 'AA', 'Anti-aimbot angles', new_key('Size'), 2, 5, 4, true, 'px'
                    )
                )
                world_marker.thickness = config_system.push(
                    'Interface', 'world_marker.thickness', menu.new(
                        ui.new_slider, 'AA', 'Anti-aimbot angles', new_key('Thickness'), 1, 5, 2, true, 'px'
                    )
                )
                world_marker.duration = config_system.push(
                    'Interface', 'world_marker.duration', menu.new(
                        ui.new_slider, 'AA', 'Anti-aimbot angles', new_key('Duration'), 1, 8, 4, true, 's'
                    )
                )
                hit_markers.world_marker = world_marker
            end
            local kill_particles = { } do
                kill_particles.enabled = config_system.push(
                    'Interface', 'kill_particles.enabled', menu.new(
                        ui.new_checkbox, 'AA', 'Anti-aimbot angles', new_key('Kill particles')
                    )
                )
                kill_particles.color = config_system.push(
                    'Interface', 'kill_particles.color', menu.new(
                        ui.new_color_picker, 'AA', 'Anti-aimbot angles', new_key('Kill particles color'), 235, 245, 255, 255
                    )
                )
                kill_particles.amount = config_system.push(
                    'Interface', 'kill_particles.amount', menu.new(
                        ui.new_slider, 'AA', 'Anti-aimbot angles', new_key('Particle amount'), 6, 30, 18, true, ''
                    )
                )
                kill_particles.duration = config_system.push(
                    'Interface', 'kill_particles.duration', menu.new(
                        ui.new_slider, 'AA', 'Anti-aimbot angles', new_key('Particle duration'), 1, 4, 2, true, 's'
                    )
                )
                hit_markers.kill_particles = kill_particles
            end
            local function apply_markers()
                for _,item in ipairs({{'Damage','damage_marker'},{'Screen','screen_marker'},{'Kill particles','kill_particles'}}) do
                    local enabled=hit_markers.select:get(item[1])
                    if hit_markers[item[2]].enabled:get()~=enabled then hit_markers[item[2]].enabled:set(enabled) end
                end
            end
            hit_markers.select:set_callback(apply_markers,true)
            client.set_event_callback('paint_ui',apply_markers)
            render.hit_markers = hit_markers
        end
        local world = { }
        do
            local function check(name, key)
                return config_system.push('World', key, menu.new(ui.new_checkbox, 'AA', 'Anti-aimbot angles', new_key(name, key)))
            end
            local function slider(name, key, min, max, default, unit, scale)
                return config_system.push('World', key, menu.new(ui.new_slider, 'AA', 'Anti-aimbot angles', new_key(name, key), min, max, default, true, unit or '', scale or 1))
            end
            local function picker(name, key, r, g, b, a)
                return config_system.push('World', key, menu.new(ui.new_color_picker, 'AA', 'Anti-aimbot angles', new_key(name, key), r, g, b, a))
            end
            local function combo(name, key, opts)
                return config_system.push('World', key, menu.new(ui.new_combobox, 'AA', 'Anti-aimbot angles', new_key(name, key), opts))
            end
            world.trail = {
                enabled = check('Trail', 'trail.enabled'),
                color = picker('Trail color', 'trail.color', 176, 220, 255, 220),
                style = combo('Trail color style', 'trail.style', {'Static', 'Chroma', 'Gradient chroma'}),
                duration = slider('Trail duration', 'trail.duration', 1, 100, 20, 's', 0.1),
                width = slider('Trail width', 'trail.width', 1, 8, 2, 'px'),
                speed = slider('Trail chroma speed', 'trail.speed', 1, 30, 10, '', 0.1)
            }
            world.hat = {
                enabled = check('China hat', 'hat.enabled'),
                color = picker('China hat color', 'hat.color', 176, 220, 255, 200),
                gradient = check('China hat rainbow', 'hat.gradient'),
                speed = slider('Hat rainbow speed', 'hat.speed', 1, 30, 10, '', 0.1),
                size = slider('Hat radius', 'hat.size', 5, 30, 12, 'u')
            }
            world.wireframe = {
                enabled = check('Wireframe', 'wireframe.enabled'),
                types = config_system.push('World', 'wireframe.types', menu.new(ui.new_multiselect,
                    'AA', 'Anti-aimbot angles', new_key('Wireframe effects', 'wireframe.types'), {'Smoke', 'Molotov'}))
            }
            world.fog = {
                enabled = check('Fog', 'fog.enabled'),
                color = picker('Fog color', 'fog.color', 160, 180, 210, 255),
                start = slider('Fog start', 'fog.start', 0, 10000, 400, 'u'),
                finish = slider('Fog end', 'fog.finish', 1, 20000, 2500, 'u'),
                density = slider('Fog density', 'fog.density', 0, 100, 80, '%')
            }
            world.target_esp = {
                enabled = check('Target ESP', 'target_esp.enabled'),
                effects = config_system.push('World', 'target_esp.effects', menu.new(
                    ui.new_multiselect, 'AA', 'Anti-aimbot angles', new_key('Effects'), {
                        'Ghosts'
                    }
                )),
                color = picker('Effect color', 'target_esp.color', 244, 220, 150, 255),
                ghost_count = slider('Ghost amount', 'target_esp.ghost_count', 2, 8, 5),
                separator = menu.new(
                    ui.new_label, 'AA', 'Anti-aimbot angles', '\n'
                )
            }
            lock_unselection(world.target_esp.effects, { 'Ghosts' })
        end
        render.world = world
        resource.render = render
    end
    local config = { } do
        config.list = menu.new(
            ui.new_listbox, 'AA', 'Anti-aimbot angles', '\n config.list', { }
        )
        config.input = menu.new(
            ui.new_textbox, 'AA', 'Anti-aimbot angles', '\n config.input', ''
        )
        config.load_button = menu.new(
            ui.new_button, 'AA', 'Anti-aimbot angles',
            'Load', nil
        )
        config.save_button = menu.new(
            ui.new_button, 'AA', 'Anti-aimbot angles',
            'Save', nil
        )
        config.delete_button = menu.new(
            ui.new_button, 'AA', 'Anti-aimbot angles',
            'Delete', nil
        )
        config.export_button = menu.new(
            ui.new_button, 'AA', 'Anti-aimbot angles',
            'Export to clipboard', nil
        )
        config.import_button = menu.new(
            ui.new_button, 'AA', 'Anti-aimbot angles',
            'Import from clipboard', nil
        )
        resource.config = config
    end
    do
        local function set_antiaimbot_display(value)
            local items = software.antiaimbot.angles
            local pitch_value = ui.get(items.pitch[1])
            local yaw_value = ui.get(items.yaw[1])
            local body_yaw_value = ui.get(items.body_yaw[1])
            local force = not value
            ui.set_visible(items.enabled, value)
            ui.set_visible(items.pitch[1], value)
            if pitch_value == 'Custom' or force then
                ui.set_visible(items.pitch[2], value)
            end
            ui.set_visible(items.yaw_base, value)
            ui.set_visible(items.yaw[1], value)
            if yaw_value ~= 'Off' or force then
                local yaw_jitter_value = ui.get(items.yaw_jitter[1])
                ui.set_visible(items.yaw[2], value)
                ui.set_visible(items.yaw_jitter[1], value)
                if yaw_jitter_value ~= 'Off' or force then
                    ui.set_visible(items.yaw_jitter[2], value)
                end
            end
            ui.set_visible(items.body_yaw[1], value)
            if body_yaw_value ~= 'Off' or force then
                if body_yaw_value ~= 'Opposite' or force then
                    ui.set_visible(items.body_yaw[2], value)
                end
                ui.set_visible(items.freestanding_body_yaw, value)
            end
            ui.set_visible(items.edge_yaw, value)
            ui.set_visible(items.freestanding[1], value)
            ui.set_visible(items.freestanding[2], value)
            ui.set_visible(items.roll, value)
        end
        local function set_fakelag_display(value)
            local items = software.antiaimbot.fake_lag
            ui.set_visible(items.enabled[1], value)
            ui.set_visible(items.enabled[2], value)
            ui.set_visible(items.amount, value)
            ui.set_visible(items.limit, value)
            ui.set_visible(items.variance, value)
        end
        local function set_other_display(value)
            local items = software.antiaimbot.other
            ui.set_visible(items.slow_motion[1], value)
            ui.set_visible(items.slow_motion[2], value)
            ui.set_visible(items.leg_movement, value)
            ui.set_visible(items.on_shot_antiaim[1], value)
            ui.set_visible(items.on_shot_antiaim[2], value)
            ui.set_visible(items.fake_peek[1], value)
            ui.set_visible(items.fake_peek[2], value)
        end
        local function update_builder_items(items)
            local angles = items.angles
            if items.separator ~= nil then menu_logic.set(items.separator, true) end
            if items.send_to_another_team ~= nil then
                menu_logic.set(items.send_to_another_team, true)
            end
            if items.shuffle_current_state ~= nil then
                menu_logic.set(items.shuffle_current_state, true)
            end
            if angles == nil then return end
            if angles.enabled ~= nil then
                menu_logic.set(angles.enabled, true)
                if not angles.enabled:get() then return end
            end
            if angles.bomb_e_fix ~= nil then menu_logic.set(angles.bomb_e_fix, true) end
            if angles.yaw_base ~= nil then menu_logic.set(angles.yaw_base, true) end
            if angles.yaw_type ~= nil then
                menu_logic.set(angles.yaw_type, true)
                local yaw_type = angles.yaw_type:get()
                local uses_sides = yaw_type == 'Left & Right'
                    or yaw_type == '2-way' or yaw_type == '3-way'
                local general_yaw = true
                if angles.yaw_direction ~= nil then
                    menu_logic.set(angles.yaw_direction, true)
                    local direction = angles.yaw_direction:get()
                    if direction ~= 'General' then
                        general_yaw = false
                        local enabled = angles['enabled_dir_' .. direction]
                        if enabled ~= nil then
                            menu_logic.set(enabled, true)
                            if enabled:get() and uses_sides then
                                local left = angles['yaw_left_dir_' .. direction]
                                local right = angles['yaw_right_dir_' .. direction]
                                if left ~= nil then menu_logic.set(left, true) end
                                if right ~= nil then menu_logic.set(right, true) end
                            end
                        end
                    end
                end
                if uses_sides and general_yaw then
                    menu_logic.set(angles.yaw_left, true)
                    menu_logic.set(angles.yaw_right, true)
                end
                if yaw_type == '3-way' or (not uses_sides and yaw_type ~= 'Off') then
                    menu_logic.set(angles.yaw_amount, true)
                end
                if yaw_type == 'Left & Right' then
                    menu_logic.set(angles.yaw_delayed_switch, true)
                    if angles.yaw_delayed_switch:get() then
                        menu_logic.set(angles.yaw_switch_delay, true)
                        menu_logic.set(angles.yaw_switch_delay_second, true)
                    end
                elseif yaw_type == '2-way' or yaw_type == '3-way' then
                    menu_logic.set(angles.yaw_delay, true)
                    menu_logic.set(angles.yaw_delay_second, true)
                end
                menu_logic.set(angles.yaw_jitter, true)
                if angles.yaw_jitter:get() ~= 'Off' then
                    menu_logic.set(angles.jitter_offset, true)
                    menu_logic.set(angles.jitter_random, true)
                end
            end
            menu_logic.set(angles.body_yaw, true)
            if angles.body_yaw:get() ~= 'Off' then
                if angles.body_yaw:get() ~= 'Opposite' then
                    menu_logic.set(angles.body_yaw_offset, true)
                end
                if angles.body_yaw:get() == 'Jitter' then
                    if angles.delay_from ~= nil then menu_logic.set(angles.delay_from, true) end
                    if angles.delay_to ~= nil then menu_logic.set(angles.delay_to, true) end
                    if angles.invert_chance ~= nil then
                        menu_logic.set(angles.invert_chance, true)
                    end
                else
                    menu_logic.set(angles.freestanding_body_yaw, true)
                end
            end
        end
        local function force_update_scene()
            menu_logic.set(general.select_label, true)
            local category = general.get_category()
            menu_logic.set(general.tab, true)
            local page_item = general.get_page_item()
            if page_item ~= nil then
                menu_logic.set(page_item, true)
            end
            do
                local label, options
                if page_item ~= nil and page_item == general.page_antiaim_slider then
                    label = general.page_antiaim_label
                    options = general.page_antiaim_options
                elseif page_item ~= nil and page_item == general.page_visuals_slider then
                    label = general.page_visuals_label
                    options = general.page_visuals_options
                end
                if label ~= nil and options ~= nil then
                    menu_logic.set(label, true)
                    pcall(function()
                        label:set('Page: ' .. tostring(options[page_item:get()] or options[1]))
                    end)
                end
            end
            if category == 15 then
                for _, item in pairs(general.welcome) do
                    menu_logic.set(item, true)
                end
                menu_logic.set(general.stats.header, true)
                menu_logic.set(general.stats.session, true)
                menu_logic.set(general.stats.session_kd, true)
                menu_logic.set(general.stats.total, true)
                menu_logic.set(general.stats.total_kd, true)
                menu_logic.set(general.stats.hours, true)
                menu_logic.set(general.stats.uptime, true)
                menu_logic.set(general.stats.reset, true)
                menu_logic.set(general.stats.separator, true)
                menu_logic.set(general.global.download_assets, true)
                menu_logic.set(general.global.separator, true)
            end
            if category == 0 then
                local ref = resource.main.ragebot
                menu_logic.set(ref.jumpscout_fix.enabled, true)
                menu_logic.set(ref.prediction.enabled, true)
                if ref.prediction.enabled:get() then
                    menu_logic.set(ref.prediction.mode, true)
                    menu_logic.set(ref.prediction.anti_defensive, true)
                end
                menu_logic.set(ref.auto_teleport.enabled, true)
                if ref.auto_teleport.enabled:get() then
                    menu_logic.set(ref.auto_teleport.hotkey, true)
                    menu_logic.set(ref.auto_teleport.ensure_landing, true)
                    menu_logic.set(ref.auto_teleport.allow_pistols, true)
                end
                menu_logic.set(ref.dt_bug_fix.enabled, true)
                menu_logic.set(ref.hideshots_fix.enabled, true)
                menu_logic.set(ref.hitscan_fix.enabled, true)
            end
            if category == 1 then
                local ref = resource.main.miscellaneous
                local is_fps_optimize = ref.fps_optimize.enabled:get() do
                    menu_logic.set(ref.fps_optimize.enabled, true)
                    if not is_fps_optimize then
                        goto continue
                    end
                    menu_logic.set(ref.fps_optimize.list, true)
                    menu_logic.set(ref.fps_optimize.separator, true)
                    ::continue::
                end
                local is_trashtalk = ref.trash_talk.enabled:get() do
                    menu_logic.set(ref.trash_talk.enabled, true)
                    if not is_trashtalk then
                        goto continue
                    end
                     menu_logic.set(ref.trash_talk.triggers, true)
                     menu_logic.set(ref.trash_talk.cooldown, true)
                     menu_logic.set(ref.trash_talk.separator, true)
                    ::continue::
                end
                menu_logic.set(ref.clantag.enabled, true)
                menu_logic.set(ref.fast_ladder.enabled, true)
                menu_logic.set(ref.console_filter.enabled, true)
                menu_logic.set(ref.reveal.select, true)
                menu_logic.set(ref.warmup_cfg, true)
                if ref.custom_menu ~= nil then
                    menu_logic.set(ref.custom_menu, true)
                end
                local buy = resource.main.autobuy
                menu_logic.set(buy.enabled, true)
                if buy.enabled:get() then
                    menu_logic.set(buy.primary, true)
                    if buy.primary:get() == 'AWP' then
                        menu_logic.set(buy.alternative, true)
                    end
                    menu_logic.set(buy.secondary, true)
                    menu_logic.set(buy.equipment, true)
                    menu_logic.set(buy.ignore_pistol_round, true)
                    menu_logic.set(buy.only_16k, true)
                end
            end
            if category == 1 then
                local ref = resource.main.animations
                menu_logic.set(ref.air_legs, true)
                if ref.air_legs:get() == 'Static' then
                    menu_logic.set(ref.air_legs_weight, true)
                end
                menu_logic.set(ref.ground_legs, true)
                local has_offset = (
                    ref.ground_legs:get() == 'Jitter'
                    or ref.ground_legs:get() == 'Pacan4ik'
                )
                if has_offset then
                    menu_logic.set(ref.legs_offset_1, true)
                    menu_logic.set(ref.legs_offset_2, true)
                    if ref.ground_legs:get() == 'Jitter' then
                        menu_logic.set(ref.legs_jitter_time, true)
                    end
                end
                menu_logic.set(ref.options, true)
                if ref.options:get 'Move lean' then
                    menu_logic.set(ref.move_lean, true)
                end
            end
            if category == 1 then
                local ref = resource.main.logging_system
                menu_logic.set(ref.enabled, true)
                if not ref.enabled:get() then
                    goto continue
                end
                menu_logic.set(ref.events, true)
                menu_logic.set(ref.output, true)
                if ref.output:get 'Events' then
                    menu_logic.set(ref.events_font, true)
                end
                if ref.output:get 'Under crosshair' then
                    menu_logic.set(ref.offset_y, true)
                    menu_logic.set(ref.duration, true)
                    if ref.crosshair_text_style:get() ~= 'Default' then
                        menu_logic.set(ref.card_limit, true)
                    end
                    if ref.crosshair_text_style:get() == 'Glass' then
                        menu_logic.set(ref.card_rounding, true)
                    end
                end
                menu_logic.set(ref.console_text_style, true)
                menu_logic.set(ref.crosshair_text_style, true)
                local is_colors_visible = (
                    ref.console_text_style:get() == 'New' or
                    ref.crosshair_text_style:get() == 'New' or
                    ref.crosshair_text_style:get() == 'Glass'
                )
                if is_colors_visible then
                    for i = 1, #ref.main_color_list do
                        local name = ref.main_color_list[i][1]
                        menu_logic.set(ref[name].label, true)
                        menu_logic.set(ref[name].color, true)
                    end
                    menu_logic.set(ref.color_separator, true)
                end
                ::continue::
            end
            if category == 6 then
                local builder do
                    local ref = resource.antiaim.builder
                    local state = ref.state:get()
                    menu_logic.set(ref.state, true)
                    local items = ref[state]
                    if items == nil then
                        goto continue
                    end
                    local team = items.team:get()
                    menu_logic.set(items.team, true)
                    local team_items = items[team]
                    if team_items == nil then
                        goto continue
                    end
                    update_builder_items(team_items)
                    ::continue::
                end
            end
            if category == 7 then
                local ref = resource.antiaim.features
                menu_logic.set(ref.legit_aa.enabled, true)
                if ref.legit_aa.enabled:get() then
                    menu_logic.set(ref.legit_aa.fixes, true)
                    menu_logic.set(ref.legit_aa.separator, true)
                end
                local is_avoid_backstab = ref.avoid_backstab.enabled:get() do
                    menu_logic.set(ref.avoid_backstab.enabled, true)
                    if not is_avoid_backstab then
                        goto continue
                    end
                    menu_logic.set(ref.avoid_backstab.distance, true)
                    menu_logic.set(ref.avoid_backstab.separator, true)
                    ::continue::
                end
                local is_safe_head = ref.safe_head.enabled:get() do
                    menu_logic.set(ref.safe_head.enabled, true)
                    if not is_safe_head then
                        goto continue
                    end
                    menu_logic.set(ref.safe_head.conditions, true)
                    if ref.safe_head.yaw_mirror ~= nil then
                        menu_logic.set(ref.safe_head.yaw_mirror, true)
                    end
                    if ref.safe_head.yaw_bias ~= nil then
                        menu_logic.set(ref.safe_head.yaw_bias, true)
                    end
                    if ref.safe_head.body_yaw_180 ~= nil then
                        menu_logic.set(ref.safe_head.body_yaw_180, true)
                    end
                    menu_logic.set(ref.safe_head.separator, true)
                    ::continue::
                end
                menu_logic.set(ref.warmup_round_end.enabled, true)
                local fakelag do
                    local ref = resource.antiaim.fakelag
                    menu_logic.set(ref.enabled, true)
                    menu_logic.set(ref.hotkey, true)
                    menu_logic.set(ref.amount, true)
                    menu_logic.set(ref.variance, true)
                    menu_logic.set(ref.limit, true)
                    menu_logic.set(ref.force_choke, true)
                    menu_logic.set(ref.unsafe_choke, true)
                end
            end
            if category == 7 then
                local ref = resource.antiaim.hotkeys
                local is_edge_yaw = ref.edge_yaw.enabled:get() do
                    menu_logic.set(ref.edge_yaw.enabled, true)
                    menu_logic.set(ref.edge_yaw.hotkey, true)
                    if not is_edge_yaw then
                        goto continue
                    end
                    menu_logic.set(ref.edge_yaw.disablers, true)
                    ::continue::
                end
                local is_freestanding = ref.freestanding.enabled:get() do
                    menu_logic.set(ref.freestanding.enabled, true)
                    menu_logic.set(ref.freestanding.hotkey, true)
                    if not is_freestanding then
                        goto continue
                    end
                    menu_logic.set(ref.freestanding.options, true)
                    menu_logic.set(ref.freestanding.disablers, true)
                    menu_logic.set(ref.freestanding.separator, true)
                    ::continue::
                end
                local is_manual_yaw = ref.manual_yaw.enabled:get() do
                    menu_logic.set(ref.manual_yaw.enabled, true)
                    if not is_manual_yaw then
                        goto continue
                    end
                    menu_logic.set(ref.manual_yaw.options, true)
                    menu_logic.set(ref.manual_yaw.left_hotkey, true)
                    menu_logic.set(ref.manual_yaw.right_hotkey, true)
                    menu_logic.set(ref.manual_yaw.forward_hotkey, true)
                    menu_logic.set(ref.manual_yaw.backward_hotkey, true)
                    menu_logic.set(ref.manual_yaw.reset_hotkey, true)
                    menu_logic.set(ref.manual_yaw.manual_arrows, true)
                    if ref.manual_yaw.manual_arrows:get() ~= 'Off' then
                        menu_logic.set(ref.manual_yaw.arrows_color, true)
                        menu_logic.set(ref.manual_yaw.arrows_offset, true)
                    end
                    if ref.manual_yaw.manual_arrows:get() == 'Teamskeet' then
                        menu_logic.set(ref.manual_yaw.desync_color, true)
                    end
                    menu_logic.set(ref.manual_yaw.separator, true)
                    ::continue::
                end
            end
            if category == 16 then
                local ref = resource.antiaim.exploits
                local is_roll_aa = ref.roll_aa.enabled:get() do
                    menu_logic.set(ref.roll_aa.enabled, true)
                    menu_logic.set(ref.roll_aa.hotkey, true)
                    if not is_roll_aa then
                        goto continue
                    end
                    menu_logic.set(ref.roll_aa.value, true)
                    menu_logic.set(ref.roll_aa.on_manual_yaw, true)
                    menu_logic.set(ref.roll_aa.separator, true)
                    ::continue::
                end
                local is_dynamic_desync = ref.dynamic_desync.enabled:get() do
                    menu_logic.set(ref.dynamic_desync.enabled, true)
                    menu_logic.set(ref.dynamic_desync.hotkey, true)
                    if not is_dynamic_desync then
                        goto continue
                    end
                    menu_logic.set(ref.dynamic_desync.separator, true)
                    ::continue::
                end
            end
            if category == 18 then
                local d = resource.antiaim.defensive
                menu_logic.set(d.enabled, true)
                if d.enabled:get() then
                    menu_logic.set(d.mode, true)
                    menu_logic.set(d.state, true)
                    menu_logic.set(d.pitch, true)
                    menu_logic.set(d.yaw, true)
                end
            end
            if category == 16 then
                local ref = resource.antiaim.exploits
                local extended = ref.extended_yaw
                menu_logic.set(extended.enabled, true)
                if extended.enabled:get() then
                    menu_logic.set(extended.side,true)
                    menu_logic.set(extended.amount,true)
                    menu_logic.set(extended.body,true)
                    if extended.side:get()=='Alternate' then menu_logic.set(extended.interval,true) end
                    menu_logic.set(extended.manual,true)
                    menu_logic.set(extended.indicator,true)
                    menu_logic.set(extended.separator, true)
                end
            end
            if category == 10 or category == 11 then
                local h = resource.hud
                menu_logic.set(h.enabled, true)
                if h.enabled:get() then
                    menu_logic.set(h.theme, true)
                    menu_logic.set(h.parts, true)
                    if h.parts:get('Netgraph') then menu_logic.set(h.network, true) end
                end
            end
            if category == 10 then
                local skeleton = skeleton_items
                if skeleton ~= nil then
                    menu_logic.set(skeleton.enabled, true)
                    if skeleton.enabled:get() then
                        menu_logic.set(skeleton.color, true)
                    end
                end
                local ref = resource.render.changers
                local is_aspect_ratio = ref.aspect_ratio.enabled:get() do
                    menu_logic.set(ref.aspect_ratio.enabled, true)
                    if not is_aspect_ratio then
                        goto continue
                    end
                    menu_logic.set(ref.aspect_ratio.value, true)
                    menu_logic.set(ref.aspect_ratio.separator, true)
                    ::continue::
                end
                local is_third_person = ref.third_person.enabled:get() do
                    menu_logic.set(ref.third_person.enabled, true)
                    if not is_third_person then
                        goto continue
                    end
                    menu_logic.set(ref.third_person.distance, true)
                    menu_logic.set(ref.third_person.zoom_speed, true)
                    menu_logic.set(ref.third_person.separator, true)
                    ::continue::
                end
                local is_viewmodel = ref.viewmodel.enabled:get() do
                    menu_logic.set(ref.viewmodel.enabled, true)
                    if not is_viewmodel then
                        goto continue
                    end
                    menu_logic.set(ref.viewmodel.fov, true)
                    menu_logic.set(ref.viewmodel.offset_x, true)
                    menu_logic.set(ref.viewmodel.offset_y, true)
                    menu_logic.set(ref.viewmodel.offset_z, true)
                    menu_logic.set(ref.viewmodel.options, true)
                    menu_logic.set(ref.viewmodel.separator, true)
                    ::continue::
                end
                local is_custom_scope = ref.custom_scope.enabled:get() do
                    menu_logic.set(ref.custom_scope.enabled, true)
                    menu_logic.set(ref.custom_scope.color, true)
                    if not is_custom_scope then
                        goto continue
                    end
                    menu_logic.set(ref.custom_scope.style, true)
                    menu_logic.set(ref.custom_scope.exclude, true)
                    menu_logic.set(ref.custom_scope.position, true)
                    menu_logic.set(ref.custom_scope.offset, true)
                    if ref.custom_scope.style:get() ~= 'Default' then
                        menu_logic.set(ref.custom_scope.start_fade, true)
                    end
                    menu_logic.set(ref.custom_scope.animation_speed, true)
                    menu_logic.set(ref.custom_scope.zoom, true)
                    if ref.custom_scope.zoom:get() then
                        menu_logic.set(ref.custom_scope.zoom_fov, true)
                        menu_logic.set(ref.custom_scope.zoom_speed, true)
                    end
                    menu_logic.set(ref.custom_scope.separator, true)
                    ::continue::
                end
            end
            if category == 11 then
                local ref = resource.render.user_interface
                menu_logic.set(ref.menu_animations.enabled, true)
                local is_indicators = ref.indicators.enabled:get() do
                    menu_logic.set(ref.indicators.enabled, true)
                    if not is_indicators then
                        goto continue
                    end
                    menu_logic.set(ref.indicators.style, true)
                    menu_logic.set(ref.indicators.select, true)
                    menu_logic.set(ref.indicators.offset, true)
                    if ref.indicators.style:get() == 'Default' then
                        menu_logic.set(ref.indicators.accent_label, true)
                        menu_logic.set(ref.indicators.accent_color, true)
                        menu_logic.set(ref.indicators.secondary_label, true)
                        menu_logic.set(ref.indicators.secondary_color, true)
                    end
                    menu_logic.set(ref.indicators.separator, true)
                    ::continue::
                end
                menu_logic.set(ref.console_color.enabled, true)
                menu_logic.set(ref.console_color.color, true)
                local is_damage_indicator = ref.damage_indicator.enabled:get() do
                    menu_logic.set(ref.damage_indicator.enabled, true)
                    if not is_damage_indicator then
                        goto continue
                    end
                    menu_logic.set(ref.damage_indicator.only_if_active, true)
                    menu_logic.set(ref.damage_indicator.font, true)
                    menu_logic.set(ref.damage_indicator.offset, true)
                    menu_logic.set(ref.damage_indicator.active_label, true)
                    menu_logic.set(ref.damage_indicator.active_color, true)
                    if not ref.damage_indicator.only_if_active:get() then
                        menu_logic.set(ref.damage_indicator.inactive_label, true)
                        menu_logic.set(ref.damage_indicator.inactive_color, true)
                    end
                    menu_logic.set(ref.damage_indicator.separator, true)
                    ::continue::
                end
            end
            if category == 11 then
                local ref = resource.render.hit_markers
                menu_logic.set(ref.select,true)
                local is_damage_marker = ref.damage_marker.enabled:get() do
                    if not is_damage_marker then
                        goto continue
                    end
                    menu_logic.set(ref.damage_marker.font, true)
                    menu_logic.set(ref.damage_marker.body_label, true)
                    menu_logic.set(ref.damage_marker.body_color, true)
                    menu_logic.set(ref.damage_marker.head_label, true)
                    menu_logic.set(ref.damage_marker.head_color, true)
                    menu_logic.set(ref.damage_marker.mismatch_label, true)
                    menu_logic.set(ref.damage_marker.mismatch_color, true)
                    menu_logic.set(ref.damage_marker.speed, true)
                    menu_logic.set(ref.damage_marker.duration, true)
                    ::continue::
                end
                if ref.screen_marker.enabled:get() then menu_logic.set(ref.screen_marker.color, true) end
                local is_kill_particles = ref.kill_particles.enabled:get() do
                    if not is_kill_particles then
                        goto continue
                    end
                    menu_logic.set(ref.kill_particles.color, true)
                    menu_logic.set(ref.kill_particles.amount, true)
                    menu_logic.set(ref.kill_particles.duration, true)
                    ::continue::
                end
            end
            if category == 17 then
                local ref = resource.render.hit_markers
                menu_logic.set(ref.world_marker.enabled, true)
                local is_world_marker = ref.world_marker.enabled:get() do
                    if not is_world_marker then
                        goto continue
                    end
                    menu_logic.set(ref.world_marker.vertical_label, true)
                    menu_logic.set(ref.world_marker.vertical_color, true)
                    menu_logic.set(ref.world_marker.horizontal_label, true)
                    menu_logic.set(ref.world_marker.horizontal_color, true)
                    menu_logic.set(ref.world_marker.size, true)
                    menu_logic.set(ref.world_marker.thickness, true)
                    menu_logic.set(ref.world_marker.duration, true)
                    ::continue::
                end
                local tracer = tracer_items
                if tracer ~= nil then
                    menu_logic.set(tracer.enabled, true)
                    if tracer.enabled:get() then
                        menu_logic.set(tracer.color, true)
                        menu_logic.set(tracer.life, true)
                    end
                end
                local w = resource.render.world
                menu_logic.set(w.trail.enabled, true)
                if w.trail.enabled:get() then
                    menu_logic.set(w.trail.color, true)
                    menu_logic.set(w.trail.style, true)
                    menu_logic.set(w.trail.duration, true)
                    menu_logic.set(w.trail.width, true)
                    if w.trail.style:get() ~= 'Static' then menu_logic.set(w.trail.speed, true) end
                end
                menu_logic.set(w.hat.enabled, true)
                if w.hat.enabled:get() then
                    menu_logic.set(w.hat.color, true)
                    menu_logic.set(w.hat.gradient, true)
                    menu_logic.set(w.hat.size, true)
                    if w.hat.gradient:get() then menu_logic.set(w.hat.speed, true) end
                end
                menu_logic.set(w.wireframe.enabled, true)
                if w.wireframe.enabled:get() then menu_logic.set(w.wireframe.types, true) end
                menu_logic.set(w.fog.enabled, true)
                if w.fog.enabled:get() then
                    menu_logic.set(w.fog.color, true)
                    menu_logic.set(w.fog.start, true)
                    menu_logic.set(w.fog.finish, true)
                    menu_logic.set(w.fog.density, true)
                end
                menu_logic.set(w.target_esp.enabled, true)
                if w.target_esp.enabled:get() then
                    menu_logic.set(w.target_esp.effects, true)
                    menu_logic.set(w.target_esp.color, true)
                    menu_logic.set(w.target_esp.separator, true)
                    if w.target_esp.effects:get 'Ghosts' then
                        menu_logic.set(w.target_esp.ghost_count, true)
                    end
                end
            end
            if category == 14 then
                menu_logic.set(config.list, true)
                menu_logic.set(config.input, true)
                menu_logic.set(config.load_button, true)
                menu_logic.set(config.save_button, true)
                menu_logic.set(config.delete_button, true)
                menu_logic.set(config.import_button, true)
                menu_logic.set(config.export_button, true)
            end
        end
        local function on_shutdown()
            menu_animation_controller.shutdown()
            jumpscout_fix_controller.shutdown()
            set_antiaimbot_display(true)
            set_fakelag_display(true)
            set_other_display(true)
        end

        menu_dock = { } do
            local ROW, GAP = 36, 0
            local HEADER = 46
            local ICON_W = 46
            local PANEL_W = 190
            local LABEL_W = 168
            local ICON_SIZE = 24

            local WHITE = { 255, 255, 255 }
            local BG = { 12, 12, 12 }
            local BORDER = { 66, 66, 66 }
            local SEL = { 33, 33, 33 }

            menu_dock.enabled = config_system.push(
                'Miscellaneous', 'custom_menu.enabled', menu.new(
                    ui.new_checkbox, 'AA', 'Anti-aimbot angles',
                    new_key('Custom menu')
                )
            )

            local ITEMS = {
                {
                    icon = 'global', title = 'Home', tab = general.tabs.global,
                    set = function() general.tab:set(general.tabs.global) end
                },
                {
                    icon = 'ragebot', title = 'Ragebot', tab = general.tabs.ragebot,
                    set = function() general.tab:set(general.tabs.ragebot) end
                },
                {
                    icon = 'antiaim', title = 'Anti-aim', group = true,
                    tab = general.tabs.antiaim,
                    pages = general.page_antiaim_values,
                    slider = general.page_antiaim_slider
                },
                {
                    icon = 'visuals', title = 'Visuals', group = true,
                    tab = general.tabs.visuals,
                    pages = general.page_visuals_values,
                    slider = general.page_visuals_slider
                },
                {
                    icon = 'misc', title = 'Misc', tab = general.tabs.misc,
                    set = function() general.tab:set(general.tabs.misc) end
                },
                {
                    icon = 'config', title = 'Config', tab = general.tabs.config,
                    set = function() general.tab:set(general.tabs.config) end
                }
            }

            local open_index = nil
            local anim = { }
            local was_down = false

            local function index_of(text, list)
                for i = 1, #list do
                    if list[i] == text then
                        return i
                    end
                end
                return 1
            end

            local function paint()
                if not menu_dock.enabled:get() or not ui.is_menu_open() then
                    return
                end
                local ok, mx, my = pcall(ui.menu_position)
                if not ok or type(mx) ~= 'number' then
                    return
                end
                local ok_mouse, mxs, mys = pcall(ui.mouse_position)
                if not ok_mouse or type(mxs) ~= 'number' then
                    return
                end
                local dpi = software.get_dpi() or 1
                local row_h = ROW * dpi
                local icon_w = ICON_W * dpi

                local bar_x = math.floor(mx - icon_w)
                local bar_y = math.floor(my + HEADER * dpi)
                local clicking = client.key_state(0x01) and true or false

                local panel_h_all = row_h * #ITEMS + 8 * dpi
                renderer.rectangle(bar_x - 1, bar_y - 1, icon_w + 2, panel_h_all + 2,
                    BORDER[1], BORDER[2], BORDER[3], 255)
                renderer.rectangle(bar_x, bar_y, icon_w, panel_h_all,
                    BG[1], BG[2], BG[3], 255)

                local function row_y(i)
                    return bar_y + 4 * dpi + row_h * (i - 1)
                end
                local function inside(a, b, c, d)
                    return mxs >= a and mxs <= c and mys >= b and mys <= d
                end

                local pressed = clicking and not was_down

                local function pages_rect(index)
                    local pages = ITEMS[index].pages
                    if pages == nil then
                        return bar_x, bar_y, 0, 0
                    end
                    local h = (#pages * 26 + 8) * dpi
                    local w = PANEL_W * dpi

                    local x = bar_x - w
                    local y = row_y(index) + row_h * 0.5 - h * 0.5
                    return x, y, w, h
                end
                local function plain(text)
                    return (text:gsub('^[^%w]+', ''))
                end

                local hovered = nil
                for i = 1, #ITEMS do
                    local y = row_y(i)
                    if inside(bar_x, y, bar_x + icon_w, y + row_h) then
                        hovered = i
                    end
                end
                if hovered == nil then

                    for i = 1, #ITEMS do
                        if ITEMS[i].pages == nil and (anim[i] or 0) > 0.01 then
                            local y = row_y(i)
                            if inside(bar_x - LABEL_W * dpi, y,
                                bar_x + icon_w, y + row_h) then
                                hovered = i
                            end
                        end
                    end
                end
                if hovered == nil and open_index ~= nil then
                    local px, py, pw, ph = pages_rect(open_index)
                    if inside(px, py, px + pw, py + ph) then
                        hovered = open_index
                    end
                end
                for i = 1, #ITEMS do
                    local target = (hovered == i) and 1 or 0
                    local a = (anim[i] or 0) + (target - (anim[i] or 0)) * 0.25
                    if math.abs(target - a) < 0.002 then
                        a = target
                    end
                    anim[i] = a
                end

                if hovered ~= nil then
                    if ITEMS[hovered].pages ~= nil then
                        open_index = hovered
                        if pressed then
                            general.tab:set(ITEMS[hovered].tab)
                        end
                    else
                        open_index = nil
                        if pressed and ITEMS[hovered].set ~= nil then
                            ITEMS[hovered].set()
                        end
                    end
                elseif not clicking then
                    open_index = nil
                end

                for i = 1, #ITEMS do
                    local a = anim[i] or 0
                    if a < 0.01 or ITEMS[i].pages ~= nil then
                        goto continue
                    end
                    local y = row_y(i)
                    local lw = LABEL_W * dpi * a
                    local px = bar_x - lw
                    renderer.rectangle(px, y, lw + 1, row_h,
                        BG[1], BG[2], BG[3], math.floor(255 * a))
                    renderer.rectangle(px, y, lw, 1,
                        BORDER[1], BORDER[2], BORDER[3], math.floor(255 * a))
                    renderer.rectangle(px, y + row_h - 1, lw, 1,
                        BORDER[1], BORDER[2], BORDER[3], math.floor(255 * a))
                    renderer.text(px + 10 * dpi, y + (row_h - 16) * 0.5,
                        200, 200, 200, math.floor(255 * a), '', 0,
                        ITEMS[i].title)
                    ::continue::
                end

                if open_index ~= nil then
                    local item = ITEMS[open_index]
                    local a = anim[open_index] or 0
                    if item.pages ~= nil and item.slider ~= nil and a > 0.01 then
                        local pages = item.pages
                        local px, py, pw, ph = pages_rect(open_index)
                        local rx = px + pw * (1 - a)
                        renderer.rectangle(rx - 1, py - 1, pw * a + 1, ph + 2,
                            BORDER[1], BORDER[2], BORDER[3], math.floor(255 * a))
                        renderer.rectangle(rx, py, pw * a, ph,
                            BG[1], BG[2], BG[3], math.floor(255 * a))
                        local current = index_of(item.slider:get(), pages)
                        for p = 1, #pages do
                            local ry = py + (4 + 26 * (p - 1)) * dpi
                            local hot = a > 0.5
                                and inside(px, ry, px + pw, ry + 24 * dpi)
                            if hot then
                                renderer.rectangle(px + 2, ry, pw - 4, 24 * dpi,
                                    WHITE[1], WHITE[2], WHITE[3], 14)
                                if pressed then
                                    general.tab:set(item.tab)
                                    item.slider:set(p)
                                end
                            end
                            if p == current then
                                renderer.rectangle(px + 2, ry, pw - 4, 24 * dpi,
                                    SEL[1], SEL[2], SEL[3], 255)
                                renderer.rectangle(px + 2, ry, 2, 24 * dpi,
                                    WHITE[1], WHITE[2], WHITE[3], 255)
                            end
                            local cr, cg, cb = 150, 150, 150
                            if p == current then
                                cr, cg, cb = WHITE[1], WHITE[2], WHITE[3]
                            end
                            renderer.text(px + 12 * dpi, ry + 6 * dpi, cr, cg, cb,
                                math.floor(248 * a), '', 0, plain(pages[p]))
                        end
                    end
                end

                local current_tab = general.tab:get()
                local function is_active(item)
                    if item.group then
                        return current_tab == item.tab
                    end
                    return item.tab ~= nil and current_tab == item.tab
                end
                for i = 1, #ITEMS do
                    local item = ITEMS[i]
                    local y = row_y(i)
                    local hit = (hovered == i)
                    local active = is_active(item)

                    if active then
                        renderer.rectangle(bar_x, y, icon_w, row_h,
                            SEL[1], SEL[2], SEL[3], 255)
                    end
                    if hit and not active then
                        renderer.rectangle(bar_x + 2, y + 2, icon_w - 4, row_h - 4,
                            WHITE[1], WHITE[2], WHITE[3], 12)
                    end
                    local tex = icon_textures.load(item.icon)
                    if tex ~= nil then
                        local size = math.floor(ICON_SIZE * dpi + 0.5)
                        local ir, ig, ib, alpha = 255, 255, 255, 110
                        if active then
                            alpha = 240
                        elseif hit then
                            alpha = 180
                        end
                        pcall(renderer.texture, tex,
                            math.floor(bar_x + (icon_w - size) * 0.5 + 0.5),
                            math.floor(y + (row_h - size) * 0.5 + 0.5),
                            size, size, ir, ig, ib, alpha, 'f')
                    end
                end
                was_down = clicking
            end

            client.set_event_callback('paint_ui', paint)

            local misc = resource.main.miscellaneous
            if misc ~= nil then
                misc.custom_menu = menu_dock.enabled
            end
        end

        local menu_wordmark = { } do
            local ASPECT = 103 / 957
            local function paint()
                if not ui.is_menu_open() then
                    return
                end
                local tex = icon_textures.wordmark()
                if tex == nil then
                    return
                end
                local ok, mx, my = pcall(ui.menu_position)
                if not ok or type(mx) ~= 'number' or type(my) ~= 'number' then
                    return
                end
                local dpi = software.get_dpi() or 1
                local w = math.floor(250 * dpi)
                local h = math.max(8, math.floor(w * ASPECT))
                local x = math.floor(mx + (880 * dpi - w) * 0.5)
                local y = math.floor(my + 3 * dpi)
                pcall(renderer.texture, tex.wings, x, y, w, h, 190, 240, 205, 255, 'f')
                pcall(renderer.texture, tex.word, x, y, w, h, 236, 246, 238, 255, 'f')
            end
            client.set_event_callback('paint_ui', paint)
        end

        local function on_paint_ui()
            local category = resource.general.get_category()
            if ui.is_menu_open() then
                resource.general.update_animation()
            end
            local is_features = category == 7
            if category == 15 then
                session_stats.display()
            end
            session_stats.tick()
            set_antiaimbot_display(false)
            set_fakelag_display(false)
            set_other_display(is_features)
        end
        local logic_events = menu_logic.get_event_bus() do
            logic_events.update:set(
                force_update_scene
            )
            force_update_scene()
            menu_logic.force_update()
        end
        client.set_event_callback('shutdown', on_shutdown)
        client.set_event_callback('paint_ui', on_paint_ui)
    end
end
local windows do
    windows = { }
    local data = { }
    local queue = { }
    local mouse_pos = vector()
    local mouse_pos_prev = vector()
    local mouse_down = false
    local mouse_clicked = false
    local mouse_down_duration = 0
    local mouse_delta = vector()
    local mouse_clicked_pos = vector()
    local hovered_window
    local foreground_window
    local c_window = { } do
        function c_window:new(name)
            local window = { }
            window.name = name
            window.pos = vector()
            window.size = vector()
            window.anchor = vector(0.0, 0.0)
            window.updated = false
            window.dragging = false
            window.item_x = menu.new(ui.new_string, string.format('%s_x', name))
            window.item_y = menu.new(ui.new_string, string.format('%s_y', name))
            data[name] = window
            queue[#queue + 1] = window
            return setmetatable(
                window, self
            )
        end
        function c_window:set_pos(pos)
            local screen = vector(
                client.screen_size()
            )
            local is_screen_invalid = (
                screen.x == 0 and
                screen.y == 0
            )
            if is_screen_invalid then
                return
            end
            local new_pos = pos:clone()
            new_pos.x = utils.clamp(new_pos.x, 0, screen.x - self.size.x)
            new_pos.y = utils.clamp(new_pos.y, 0, screen.y - self.size.y)
            self.pos = new_pos
        end
        function c_window:set_size(size)
            local screen = vector(
                client.screen_size()
            )
            local is_screen_invalid = (
                screen.x == 0 and
                screen.y == 0
            )
            if is_screen_invalid then
                return
            end
            local size_delta = size - self.size
            self.size = size
            self:set_pos(self.pos - size_delta * self.anchor)
        end
        function c_window:set_anchor(anchor)
            self.anchor = anchor
        end
        function c_window:is_hovering()
            return self.hovering
        end
        function c_window:is_dragging()
            return self.dragging
        end
        function c_window:update()
            self.updated = true
        end
        c_window.__index = c_window
    end
    local function is_collided(point, a, b)
        return point.x >= a.x and point.y >= a.y
            and point.x <= b.x and point.y <= b.y
    end
    local function update_mouse_inputs()
        local cursor = vector(ui.mouse_position())
        local is_down = client.key_state(0x01)
        local delta_time = globals.frametime()
        mouse_pos = cursor
        mouse_delta = mouse_pos - mouse_pos_prev
        mouse_pos_prev = mouse_pos
        mouse_down = is_down
        mouse_clicked = is_down and mouse_down_duration < 0
        mouse_down_duration = is_down and (mouse_down_duration < 0 and 0 or mouse_down_duration + delta_time) or -1
        if mouse_clicked then
            mouse_clicked_pos = mouse_pos
        end
    end
    local function appear_all_windows()
        for i = 1, #queue do
            local window = queue[i]
            local pos = window.pos
            local size = window.size
            local r, g, b, a = 0, 0, 0, 255
            renderer.rectangle(pos.x, pos.y, size.x, size.y, r, g, b, a)
        end
    end
    local function find_hovered_window()
        local found_window = nil
        if ui.is_menu_open() then
            for i = 1, #queue do
                local window = queue[i]
                local pos = window.pos
                local size = window.size
                if not window.updated then
                    goto continue
                end
                if not is_collided(mouse_pos, pos, pos + size) then
                    goto continue
                end
                found_window = window
                ::continue::
            end
        end
        hovered_window = found_window
    end
    local function find_foreground_window()
        if mouse_down then
            if mouse_clicked and hovered_window ~= nil then
                for i = 1, #queue do
                    local window = queue[i]
                    if window == hovered_window then
                        table.remove(queue, i)
                        table.insert(queue, window)
                        break
                    end
                end
                foreground_window = hovered_window
                return
            end
            return
        end
        foreground_window = nil
    end
    local function update_all_windows()
        for i = 1, #queue do
            local window = queue[i]
            window.updated = false
            window.hovering = false
            window.dragging = false
        end
    end
    local function update_hovered_window()
        if hovered_window == nil then
            return
        end
        hovered_window.hovering = true
    end
    local function update_foreground_window()
        if foreground_window == nil then
            return
        end
        local new_position = foreground_window.pos + mouse_delta
        foreground_window:set_pos(new_position)
        foreground_window.dragging = true
    end
    local function save_windows_settings()
        local screen = vector(
            client.screen_size()
        )
        for i = 1, #queue do
            local window = queue[i]
            local x = window.pos.x / screen.x
            local y = window.pos.y / screen.y
            window.item_x:set(tostring(x))
            window.item_y:set(tostring(y))
        end
    end
    local function load_windows_settings()
        local screen = vector(
            client.screen_size()
        )
        for i = 1, #queue do
            local window = queue[i]
            local x = tonumber(window.item_x:get())
            local y = tonumber(window.item_y:get())
            if x ~= nil and y ~= nil then
                window:set_pos(screen * vector(x, y))
            end
        end
    end
    local function on_paint_ui()
        update_mouse_inputs()
        find_hovered_window()
        find_foreground_window()
        update_all_windows()
        update_hovered_window()
        update_foreground_window()
    end
    local function on_setup_command(cmd)
        local should_update = (
            hovered_window ~= nil or
            foreground_window ~= nil
        )
        if should_update then
            cmd.in_attack = 0
            cmd.in_attack2 = 0
        end
    end
    function windows.new(name, x, y)
        local window = data[name]
            or c_window:new(name)
        local screen = vector(client.screen_size())
        window:set_pos(screen * vector(x, y))
        return window
    end
    function windows.save_settings()
        save_windows_settings()
    end
    function windows.load_settings()
        load_windows_settings()
    end
    client.delay_call(0, function()
        client.set_event_callback(
            'paint_ui', on_paint_ui
        )
        client.set_event_callback(
            'setup_command',
            on_setup_command
        )
        client.set_event_callback(
            'pre_config_save',
            save_windows_settings
        )
        client.set_event_callback(
            'post_config_load',
            load_windows_settings
        )
    end)
end
local config do
    local ref = resource.config
    local DB_NAME = '##RADIANT_DB'
    local DB_DEFAULT = { }
    local db_data = (
        localdb['config']
        or database.read(DB_NAME)
        or DB_DEFAULT
    )
    local config_data = { }
    local config_list = { }
    local config_defaults = { }
    for i = 1, #db_data do
        config_data[i] = db_data[i]
    end
    for i = #config_defaults, 1, -1 do
        local list = config_defaults[i]
        if list.data == nil then
            goto continue
        end
        if type(list.data) == 'table' then
            goto continue
        end
        local ok, result = config_system.decode(list.data)
        if not ok then
            list.data = nil
            logging.error(string.format(
                'config %s: bad config string: %s',
                list.name,
                tostring(result)
            ))
            goto continue
        end
        list.data = result
        ::continue::
    end
    local function create_config(name, data, is_default)
        local list = { }
        list.name = name
        list.data = data
        list.default = is_default
        return list
    end
    local function find_config(name)
        for i = 1, #config_list do
            local data = config_list[i]
            if data.name == name then
                return data, i
            end
        end
        return nil, -1
    end
    local function save_config_data()
        localdb['config'] = config_data
    end
    local function update_config_list()
        for i = 1, #config_list do
            config_list[i] = nil
        end
        for i = 1, #config_defaults do
            local list = config_defaults[i]
            local cell = create_config(
                list.name, list.data, true
            )
            table.insert(config_list, cell)
        end
        for i = 1, #config_data do
            local list = config_data[i]
            local cell = create_config(
                list.name, list.data, false
            )
            cell.data_index = i
            table.insert(config_list, cell)
        end
    end
    local function get_render_list()
        local result = { }
        for i = 1, #config_list do
            local list = config_list[i]
            local name = list.name
            table.insert(result, name)
        end
        return result
    end
    local function load_config(name, categories)
        local list, idx = find_config(name)
        if list == nil or idx == -1 then
            return
        end
        if list.data == nil then
            logging.error(string.format(
                'config %s is empty',
                name
            ))
            return
        end
        local ok, result = config_system.import(
            list.data, categories
        )
        if not ok then
            logging.error(string.format(
                'failed to import %s config: %s', name, result
            ))
            return
        end
        logging.success(string.format(
            'loaded %s config', name
        ))
        windows.load_settings()
    end
    local function save_config(name)
        windows.save_settings()
        local cfg_data = config_system.export()
        local list, idx = find_config(name)
        if list == nil or idx == -1 then
            table.insert(config_data, create_config(
                name, cfg_data, false
            ))
            save_config_data()
            update_config_list()
            ref.list:update(
                get_render_list()
            )
            logging.success(string.format(
                'created %s config', name
            ))
            return
        end
        if list.default then
            logging.error(string.format(
                'you can\'t edit %s config', name
            ))
            return
        end
        list.data = cfg_data
        if list.data_index ~= nil then
            local data_cell = config_data[
                list.data_index
            ]
            if data_cell ~= nil then
                data_cell.data = cfg_data
            end
        end
        save_config_data()
        update_config_list()
        logging.success(string.format(
            'saved %s config', name
        ))
    end
    local function delete_config(name)
        local list, idx = find_config(name)
        if list == nil or idx == -1 then
            return
        end
        if list.default then
            logging.error(string.format(
                'you can\'t delete %s config', name
            ))
            return
        end
        local data_index = list.data_index
        if data_index == nil then
            return
        end
        table.remove(config_data, data_index)
        save_config_data()
        update_config_list()
        ref.list:update(
            get_render_list()
        )
        local next_input = ''
        local index = math.min(
            ref.list:get() + 1,
            #config_list
        )
        local data = config_list[index]
        if data ~= nil then
            next_input = data.name
        end
        ref.input:set(next_input)
        logging.success(string.format(
            'deleted %s config', name
        ))
    end
    local callbacks do
        local function on_list(item)
            local index = item:get()
            if index == nil then
                return
            end
            local list = config_list[index + 1]
            if list == nil then
                return
            end
            ref.input:set(list.name)
        end
        local function on_load()
            local name = utils.trim(
                ref.input:get()
            )
            if name == '' then
                return
            end
            load_config(name, nil)
        end
        local function on_save()
            local name = utils.trim(
                ref.input:get()
            )
            if name == '' then
                return
            end
            save_config(name)
        end
        local function on_delete()
            local name = utils.trim(
                ref.input:get()
            )
            if name == '' then
                return
            end
            delete_config(name)
        end
        local function on_export()
            windows.save_settings()
            local ok, result = config_system.encode(
                config_system.export()
            )
            if not ok then
                return
            end
            clipboard.set(result)
            logging.success(
                'exported config'
            )
        end
        local function on_import()
            local str = clipboard.get()
            if str == nil then
                return
            end
            local ok, result = config_system.decode(str)
            if not ok then
                return
            end
            local imported, message = config_system.import(result, nil)
            if not imported then
                logging.error('import failed: ' .. tostring(message))
                return
            end
            windows.load_settings()
            logging.success('imported config')
        end
        ref.list:set_callback(on_list)
        ref.load_button:set_callback(on_load)
        ref.save_button:set_callback(on_save)
        ref.delete_button:set_callback(on_delete)
        ref.export_button:set_callback(on_export)
        ref.import_button:set_callback(on_import)
    end
    update_config_list()
    ref.list:update(get_render_list())
end
local ex_render do
    ex_render = { }
    local function sign(x)
        if x > 0 then
            return 1
        end
        if x < 0 then
            return -1
        end
        return 0
    end
    function ex_render.blur(x, y, w, h)
        if globals.mapname() == nil then
            return
        end
        renderer.blur(x, y, w, h)
    end
    function ex_render.rectangle_outline(x, y, w, h, r, g, b, a, thickness, radius)
        if thickness == nil or thickness == 0 then
            thickness = 1
        end
        if radius == nil then
            radius = 0
        end
        local wt = sign(w) * thickness
        local ht = sign(h) * thickness
        local pad = radius == 1 and 1 or 0
        local pad_2 = pad * 2
        local radius_2 = radius * 2
        renderer.circle_outline(x + radius, y + radius, r, g, b, a, radius, 180, 0.25, thickness)
        renderer.circle_outline(x + radius, y + h - radius, r, g, b, a, radius, 90, 0.25, thickness)
        renderer.circle_outline(x + w - radius, y + radius, r, g, b, a, radius, 270, 0.25, thickness)
        renderer.circle_outline(x + w - radius, y + h - radius, r, g, b, a, radius, 0, 0.25, thickness)
        renderer.rectangle(x, y + radius, wt, h - radius_2, r, g, b, a)
        renderer.rectangle(x + w, y + radius, -wt, h - radius_2, r, g, b, a)
        renderer.rectangle(x + pad + radius, y, w - pad_2 - radius_2, ht, r, g, b, a)
        renderer.rectangle(x + pad + radius, y + h, w - pad_2 - radius_2, -ht, r, g, b, a)
    end
end
local main do
    do
        local prediction do
            local ref = resource.main.ragebot.prediction
            local function optional_reference(tab, container, name)
                local ok, item = pcall(ui.reference, tab, container, name)
                if ok then
                    return item
                end
                return nil
            end
            local ref_accuracy_boost = optional_reference('Rage', 'Aimbot', 'Accuracy boost')
            if ref_accuracy_boost == nil then
                ref_accuracy_boost = optional_reference('Rage', 'Other', 'Accuracy boost')
            end
            local ref_prefer_safe_point = optional_reference('Rage', 'Aimbot', 'Prefer safe point')
            local ref_force_safe_point = optional_reference('Rage', 'Aimbot', 'Force safe point')
            local ref_delay_shot = optional_reference('Rage', 'Aimbot', 'Delay shot')
            if ref_delay_shot == nil then
                ref_delay_shot = optional_reference('Rage', 'Other', 'Delay shot')
            end
            local MODE = {
                ['<20'] = {
                    horizons = { 2, 3 },
                    hitboxes = { 0, 2 },
                    max_targets = 2,
                    trace_budget = 24,
                    hold_ticks = 3,
                    local_speed = 18,
                    target_speed = 55,
                    risk_threshold = 0.55,
                    error_threshold = 1.50,
                    acceleration_scale = 0.30
                },
                ['>40'] = {
                    horizons = { 2, 4, 8, 12, 16 },
                    hitboxes = { 0, 2, 3, 4, 5, 6 },
                    max_targets = 5,
                    trace_budget = 160,
                    hold_ticks = 8,
                    local_speed = 5,
                    target_speed = 18,
                    risk_threshold = 0.15,
                    error_threshold = 0.25,
                    acceleration_scale = 0.15
                }
            }
            local target_data = { }
            local shot_data = { }
            local overridden_items = { }
            local state = {
                active = false,
                active_until = 0,
                target = nil,
                kind = nil,
                risk = 0,
                error_score = 0,
                ticks = 0
            }
            session.rage_prediction_active = false
            local trace_count = 0
            local trace_limit = 0
            local function clamp(value, minimum, maximum)
                return math.max(minimum, math.min(value, maximum))
            end
            local function velocity_2d(velocity)
                return math.sqrt(velocity.x * velocity.x + velocity.y * velocity.y)
            end
            local function get_velocity(player)
                local x, y, z = entity.get_prop(player, 'm_vecVelocity')
                if x == nil then
                    return vector()
                end
                return vector(x, y, z)
            end
            local function is_dormant(player)
                if entity.is_dormant == nil then
                    return false
                end
                local ok, value = pcall(entity.is_dormant, player)
                return ok and value or false
            end
            local function get_target_data(player)
                local data = target_data[player]
                if data == nil then
                    data = {
                        velocity = vector(),
                        acceleration = vector(),
                        speed = 0,
                        turn = 0,
                        choke = 1,
                        error_score = 0,
                        last_error_tick = 0,
                        last_update = globals.realtime(),
                        last_seen = globals.realtime(),
                        simtime = nil
                    }
                    target_data[player] = data
                end
                return data
            end
            local function decay_error_score(data, now)
                local elapsed = math.max(0, now - (data.last_update or now))
                data.error_score = math.max(0, (data.error_score or 0) - elapsed * 0.08)
                data.last_update = now
            end
            local function update_target(player, now)
                local data = get_target_data(player)
                decay_error_score(data, now)
                local velocity = get_velocity(player)
                local speed = velocity_2d(velocity)
                local simtime = entity.get_prop(player, 'm_flSimulationTime')
                local stale = now - (data.last_seen or now) > 0.5
                if simtime == nil or data.simtime == nil or stale or simtime < data.simtime then
                    data.acceleration = vector()
                    data.choke = 1
                    data.turn = 0
                    data.velocity = velocity
                    data.speed = speed
                    data.simtime = simtime
                elseif simtime > data.simtime then
                    local delta_time = math.max(simtime - data.simtime, globals.tickinterval())
                    local previous_velocity = data.velocity or vector()
                    local previous_speed = data.speed or 0
                    local sample = (velocity - previous_velocity) * (1 / delta_time)
                    local magnitude = velocity_2d(sample)
                    if magnitude > 1800 then sample = sample * (1800 / magnitude) end
                    data.acceleration = (data.acceleration or vector()) * 0.5 + sample * 0.5
                    data.choke = clamp(toticks(delta_time), 1, 16)
                    data.turn = 0
                    if speed > 5 and previous_speed > 5 then
                        local dot = (velocity.x * previous_velocity.x + velocity.y * previous_velocity.y)
                            / (speed * previous_speed)
                        data.turn = clamp((1 - clamp(dot, -1, 1)) * 0.5, 0, 1)
                    end
                    data.velocity = velocity
                    data.speed = speed
                    data.simtime = simtime
                end
                data.last_seen = now
                return data
            end
            local function update_targets()
                if not ref.enabled:get() then
                    return
                end
                local now = globals.realtime()
                local enemies = entity.get_players(true) or { }
                local seen = { }
                for i = 1, #enemies do
                    local enemy = enemies[i]
                    if entity.is_alive(enemy) and not is_dormant(enemy) then
                        seen[enemy] = true
                        update_target(enemy, now)
                    end
                end
                for player, data in pairs(target_data) do
                    if not seen[player] then
                        decay_error_score(data, now)
                        if now - (data.last_seen or now) > 10 then
                            target_data[player] = nil
                        end
                    end
                end
            end
            local function get_risk(data)
                if data == nil then
                    return 0
                end
                local acceleration = velocity_2d(data.acceleration or vector())
                local acceleration_risk = clamp(acceleration / 1800, 0, 1)
                local choke_risk = clamp(((data.choke or 1) - 1) / 10, 0, 1)
                local error_risk = clamp((data.error_score or 0) / 3, 0, 1)
                local speed_risk = clamp(((data.speed or 0) - 100) / 200, 0, 1)
                return clamp(
                    (data.turn or 0) * 0.40 +
                    acceleration_risk * 0.18 +
                    choke_risk * 0.17 +
                    error_risk * 0.45 +
                    speed_risk * 0.10,
                    0, 1
                )
            end
            local function is_valid_target(player)
                return player ~= nil
                    and player > 0
                    and entity.is_enemy(player)
                    and entity.is_alive(player)
                    and not is_dormant(player)
            end
            local function get_distance_sqr(a, b)
                local ax, ay, az = entity.get_origin(a)
                local bx, by, bz = entity.get_origin(b)
                if ax == nil or bx == nil then
                    return math.huge
                end
                local dx, dy, dz = bx - ax, by - ay, bz - az
                return dx * dx + dy * dy + dz * dz
            end
            local function get_targets(me, maximum)
                local result = { }
                local added = { }
                local threat = client.current_threat()
                if is_valid_target(threat) then
                    result[#result + 1] = threat
                    added[threat] = true
                end
                local remaining = { }
                local enemies = entity.get_players(true) or { }
                for i = 1, #enemies do
                    local enemy = enemies[i]
                    if not added[enemy] and is_valid_target(enemy) then
                        remaining[#remaining + 1] = enemy
                    end
                end
                table.sort(remaining, function(a, b)
                    return get_distance_sqr(me, a) < get_distance_sqr(me, b)
                end)
                for i = 1, #remaining do
                    if #result >= maximum then
                        break
                    end
                    result[#result + 1] = remaining[i]
                end
                return result, threat
            end
            local function get_points(player, hitboxes)
                local points = { }
                for i = 1, #hitboxes do
                    local x, y, z = entity.hitbox_position(player, hitboxes[i])
                    if x ~= nil then
                        points[#points + 1] = vector(x, y, z)
                    end
                end
                return points
            end
            local function use_trace()
                if trace_count >= trace_limit then
                    return false
                end
                trace_count = trace_count + 1
                return true
            end
            local function trace_bullet(me, target, from, point)
                if not use_trace() then
                    return false, 0
                end
                local hit, damage = client.trace_bullet(
                    me,
                    from.x, from.y, from.z,
                    point.x, point.y, point.z,
                    false
                )
                damage = damage or 0
                return hit == target and damage > 0, damage
            end
            local function trace_visible(me, target, from, point)
                if not use_trace() then
                    return false
                end
                local fraction, hit = client.trace_line(
                    me,
                    from.x, from.y, from.z,
                    point.x, point.y, point.z
                )
                return hit == target or (fraction ~= nil and fraction > 0.97)
            end
            local function predict_eye(me, eye, velocity, ticks)
                local time = ticks * globals.tickinterval()
                local predicted = eye + velocity * time
                local flags = entity.get_prop(me, 'm_fFlags') or 0
                if bit.band(flags, 1) == 0 then
                    predicted.z = predicted.z - 400 * time * time
                end
                if use_trace() then
                    local fraction = client.trace_line(
                        me,
                        eye.x, eye.y, eye.z,
                        predicted.x, predicted.y, predicted.z
                    )
                    if fraction ~= nil and fraction < 1 then
                        local delta = predicted - eye
                        predicted = eye + delta * clamp(fraction - 0.02, 0, 1)
                    end
                end
                return predicted
            end
            local function predict_point(player, point, data, ticks, acceleration_scale)
                local time = ticks * globals.tickinterval()
                local velocity = data.velocity or get_velocity(player)
                local raw_acceleration = data.acceleration or vector()
                local acceleration = vector(
                    raw_acceleration.x,
                    raw_acceleration.y,
                    0
                )
                local acceleration_length = velocity_2d(acceleration)
                if acceleration_length > 1800 then
                    local scale = 1800 / acceleration_length
                    acceleration = vector(
                        acceleration.x * scale,
                        acceleration.y * scale,
                        0
                    )
                end
                local predicted = point
                    + velocity * time
                    + acceleration * (0.5 * time * time * acceleration_scale)
                local flags = entity.get_prop(player, 'm_fFlags') or 0
                if bit.band(flags, 1) == 0 then
                    predicted.z = predicted.z - 400 * time * time
                end
                local delta = predicted - point
                local max_distance = math.max(24, (data.speed or 0) * time + 32)
                local distance_2d = math.sqrt(delta.x * delta.x + delta.y * delta.y)
                if distance_2d > max_distance and distance_2d > 0 then
                    local scale = max_distance / distance_2d
                    predicted.x = point.x + delta.x * scale
                    predicted.y = point.y + delta.y * scale
                end
                if use_trace() then
                    local fraction = client.trace_line(player, point.x, point.y, point.z,
                        predicted.x, predicted.y, predicted.z)
                    if fraction ~= nil and fraction < 1 then
                        predicted = point + (predicted - point) * clamp(fraction - 0.02, 0, 1)
                    end
                end
                return predicted
            end
            local function get_horizons(mode, cfg, data)
                local latency_ticks = clamp(toticks(client.latency()), 0, 8)
                local result = { }
                if mode == '<20' then
                    local adaptive = clamp(
                        3 + math.floor(latency_ticks * 0.35)
                            + math.floor(get_risk(data) * 3)
                            + math.floor((data.error_score or 0) * 0.75),
                        2, 8
                    )
                    result[1] = math.max(1, math.floor(adaptive * 0.5))
                    result[2] = adaptive
                    return result
                end
                local latency_lead = math.min(latency_ticks, 4)
                for i = 1, #cfg.horizons do
                    result[i] = cfg.horizons[i] + latency_lead
                end
                return result
            end
            local function current_can_hit(me, target, eye, points)
                local best_damage = 0
                for i = 1, #points do
                    local hit, damage = trace_bullet(me, target, eye, points[i])
                    best_damage = math.max(best_damage, damage)
                    if hit then
                        return true, best_damage
                    end
                end
                return false, best_damage
            end
            local function scan_target(me, target, threat, eye, local_velocity, mode, cfg)
                local data = update_target(target, globals.realtime())
                local points = get_points(target, cfg.hitboxes)
                if #points == 0 then
                    return nil
                end
                local risk = get_risk(data)
                local errors = data.error_score or 0
                local target_speed = data.speed or 0
                local local_speed = velocity_2d(local_velocity)
                local hittable = current_can_hit(me, target, eye, points)
                if hittable then
                    local needs_correction = errors >= cfg.error_threshold
                        or (
                            target_speed >= cfg.target_speed
                            and risk >= cfg.risk_threshold
                        )
                    if not needs_correction then
                        return nil
                    end
                    return {
                        target = target,
                        kind = 'correction',
                        risk = risk,
                        error_score = errors,
                        ticks = 0,
                        score = (target == threat and 4 or 0) + risk * 2 + errors
                    }
                end
                local horizons = get_horizons(mode, cfg, data)
                for i = 1, #horizons do
                    local ticks = horizons[i]
                    local future_eye = eye
                    if local_speed >= cfg.local_speed then
                        future_eye = predict_eye(me, eye, local_velocity, ticks)
                        for j = 1, #points do
                            local hit = trace_bullet(me, target, future_eye, points[j])
                            if hit then
                                return {
                                    target = target,
                                    kind = 'peek',
                                    risk = risk,
                                    error_score = errors,
                                    ticks = ticks,
                                    score = (target == threat and 5 or 0)
                                        + 2.5 - ticks * 0.03 + risk + errors * 0.5
                                }
                            end
                        end
                    end
                    if target_speed >= cfg.target_speed then
                        for j = 1, #points do
                            local predicted_point = predict_point(
                                target,
                                points[j],
                                data,
                                ticks,
                                cfg.acceleration_scale
                            )
                            if trace_visible(me, target, future_eye, predicted_point) then
                                return {
                                    target = target,
                                    kind = 'movement',
                                    risk = risk,
                                    error_score = errors,
                                    ticks = ticks,
                                    score = (target == threat and 4.5 or 0)
                                        + 2 - ticks * 0.03 + risk * 1.5 + errors * 0.5
                                }
                            end
                        end
                    end
                    if trace_count >= trace_limit then
                        break
                    end
                end
                return nil
            end
            local function ragebot_is_active()
                local enabled = software.ragebot.aimbot.enabled
                if enabled == nil or enabled[1] == nil or not ui.get(enabled[1]) then
                    return false
                end
                return enabled[2] == nil or ui.get(enabled[2])
            end
            local function can_predict(me)
                if me == nil or not entity.is_alive(me) then
                    return false
                end
                if not ragebot_is_active() then
                    return false
                end
                local weapon = entity.get_player_weapon(me)
                if weapon == nil then
                    return false
                end
                local weapon_info = csgo_weapons(weapon)
                if weapon_info == nil then
                    return false
                end
                if weapon_info.type == 'grenade' then
                    return false
                end
                if weapon_info.type == 'knife' and weapon_info.idx ~= 31 then
                    return false
                end
                return true
            end
            local function scan(mode, cfg)
                local me = entity.get_local_player()
                if not can_predict(me) then
                    return nil
                end
                local eye_x, eye_y, eye_z = client.eye_position()
                if eye_x == nil then
                    return nil
                end
                local eye = vector(eye_x, eye_y, eye_z)
                local local_velocity = get_velocity(me)
                local targets, threat = get_targets(me, cfg.max_targets)
                local best = nil
                trace_count = 0
                trace_limit = cfg.trace_budget
                for i = 1, #targets do
                    local target = targets[i]
                    local candidate = scan_target(
                        me,
                        target,
                        threat,
                        eye,
                        local_velocity,
                        mode,
                        cfg
                    )
                    if candidate ~= nil then
                        if target == threat then
                            return candidate
                        end
                        if best == nil or candidate.score > best.score then
                            best = candidate
                        end
                    end
                    if trace_count >= trace_limit then
                        break
                    end
                end
                return best
            end
            local function safe_ragebot_set(item, value)
                if item == nil then
                    return false
                end
                overridden_items[item] = true
                local ok = pcall(ragebot.set, item, value)
                if not ok and item == ref_accuracy_boost and value == 'Maximum' then
                    ok = pcall(ragebot.set, item, 'High')
                end
                return ok
            end
            local function unset_override(item)
                if item == nil then
                    return
                end
                pcall(ragebot.unset, item)
                overridden_items[item] = nil
            end
            local function restore_overrides()
                local items = { }
                for item in pairs(overridden_items) do
                    items[#items + 1] = item
                end
                for i = 1, #items do
                    unset_override(items[i])
                end
            end
            local function synchronize_overrides(desired)
                local remove = { }
                for item in pairs(overridden_items) do
                    if desired[item] == nil then
                        remove[#remove + 1] = item
                    end
                end
                for i = 1, #remove do
                    unset_override(remove[i])
                end
                for item, value in pairs(desired) do
                    safe_ragebot_set(item, value)
                end
            end
            local function get_desired_overrides(mode)
                local desired = { }
                local risk = state.risk or 0
                local errors = state.error_score or 0
                if mode == '<20' then
                    if ref_accuracy_boost ~= nil then
                        desired[ref_accuracy_boost] = 'High'
                    end
                    if (risk >= 0.5 or errors >= 0.75)
                        and ref_prefer_safe_point ~= nil then
                        desired[ref_prefer_safe_point] = true
                    end
                    if state.kind == 'correction'
                        and (risk >= 0.7 or errors >= 1.25)
                        and ref_delay_shot ~= nil then
                        desired[ref_delay_shot] = true
                    end
                else
                    if ref_accuracy_boost ~= nil then
                        desired[ref_accuracy_boost] = 'Maximum'
                    end
                    if ref_prefer_safe_point ~= nil then
                        desired[ref_prefer_safe_point] = true
                    end
                    if (state.kind == 'correction' or risk >= 0.45 or errors >= 0.75)
                        and ref_force_safe_point ~= nil then
                        desired[ref_force_safe_point] = 'Always on'
                    end
                    if state.kind == 'correction'
                        and (risk >= 0.55 or errors >= 1)
                        and ref_delay_shot ~= nil then
                        desired[ref_delay_shot] = true
                    end
                end
                return desired
            end
            local function clear_state()
                state.active = false
                state.active_until = 0
                state.target = nil
                state.kind = nil
                state.risk = 0
                state.error_score = 0
                state.ticks = 0
                session.rage_prediction_active = false
            end
            local function clear_runtime(clear_learning)
                clear_state()
                restore_overrides()
                if clear_learning then
                    target_data = { }
                    shot_data = { }
                end
            end
            local function arm(candidate, cfg)
                local extra_hold = math.min(3, math.floor(candidate.error_score or 0))
                state.active = true
                session.rage_prediction_active = true
                state.active_until = globals.tickcount() + cfg.hold_ticks + extra_hold
                state.target = candidate.target
                state.kind = candidate.kind
                state.risk = candidate.risk or 0
                state.error_score = candidate.error_score or 0
                state.ticks = candidate.ticks or 0
            end
            local function update_held_state()
                if not state.active then
                    return false
                end
                if globals.tickcount() > state.active_until
                    or not is_valid_target(state.target) then
                    clear_state()
                    return false
                end
                local data = target_data[state.target]
                if data ~= nil then
                    state.risk = get_risk(data)
                    state.error_score = data.error_score or 0
                end
                return true
            end
            local function on_setup_command(cmd)
                if not ref.enabled:get() then
                    clear_runtime(false)
                    return
                end
                local mode = ref.mode:get()
                local cfg = MODE[mode] or MODE['>40']
                local me = entity.get_local_player()
                if not can_predict(me) then
                    clear_runtime(false)
                    return
                end
                local candidate = scan(mode, cfg)
                if candidate ~= nil then
                    arm(candidate, cfg)
                else
                    update_held_state()
                end
                if not state.active then
                    restore_overrides()
                    return
                end
                synchronize_overrides(get_desired_overrides(mode))
            end
            local function on_aim_fire(e)
                if not ref.enabled:get() or e == nil or e.id == nil then
                    return
                end
                shot_data[e.id] = {
                    target = e.target,
                    predicted = state.active and state.target == e.target,
                    mode = ref.mode:get()
                }
            end
            local function on_aim_miss(e)
                if not ref.enabled:get() or e == nil then
                    return
                end
                local shot = e.id ~= nil and shot_data[e.id] or nil
                local target = e.target or (shot ~= nil and shot.target or nil)
                local reason = string.lower(tostring(e.reason or ''))
                if target ~= nil and reason == 'prediction error' then
                    local data = get_target_data(target)
                    local increment = shot ~= nil and shot.predicted and 1.35 or 1.0
                    data.error_score = clamp((data.error_score or 0) + increment, 0, 5)
                    data.last_error_tick = globals.tickcount()
                    data.last_update = globals.realtime()
                end
                if e.id ~= nil then
                    shot_data[e.id] = nil
                end
            end
            local function on_aim_hit(e)
                if e == nil then
                    return
                end
                local shot = e.id ~= nil and shot_data[e.id] or nil
                local target = e.target or (shot ~= nil and shot.target or nil)
                if target ~= nil then
                    local data = target_data[target]
                    if data ~= nil then
                        data.error_score = math.max(0, (data.error_score or 0) - 0.85)
                    end
                end
                if e.id ~= nil then
                    shot_data[e.id] = nil
                end
            end
            local function on_round_start()
                clear_runtime(true)
            end
            local function on_shutdown()
                clear_runtime(true)
            end
            ref.enabled:set_callback(function(item)
                if not item:get() then
                    clear_runtime(false)
                end
            end)
            utils.event_callback('net_update_end', update_targets)
            utils.event_callback('setup_command', on_setup_command)
            utils.event_callback('aim_fire', on_aim_fire)
            utils.event_callback('aim_miss', on_aim_miss)
            utils.event_callback('aim_hit', on_aim_hit)
            utils.event_callback('round_start', on_round_start)
            utils.event_callback('level_init', on_round_start)
            utils.event_callback('pre_config_save', on_shutdown)
            utils.event_callback('shutdown', on_shutdown)
        end
        local auto_teleport do
            local ref = resource.main.ragebot.auto_teleport
            local function optional_reference(tab, container, name)
                local ok, item = pcall(ui.reference, tab, container, name)
                return ok and item or nil
            end
            local ref_max_shift = optional_reference('Misc', 'Settings', 'sv_maxusrcmdprocessticks2')
            local ref_dt_fakelag = optional_reference('Rage', 'Aimbot', 'Double tap fake lag limit')
            local latest_command = -1
            local active = false
            local PISTOL_IDS = {
                [1] = true, [2] = true, [3] = true, [4] = true,
                [30] = true, [32] = true, [36] = true, [61] = true,
                [63] = true, [64] = true
            }
            local function get_charge_ticks()
                local maximum = ref_max_shift ~= nil and tonumber(ui.get(ref_max_shift)) or 16
                local fakelag = ref_dt_fakelag ~= nil and tonumber(ui.get(ref_dt_fakelag)) or 1
                maximum = maximum or 16
                fakelag = fakelag or 1
                return math.max(0, maximum - fakelag + 1)
            end
            local function is_pistol(info)
                if info == nil then
                    return false
                end
                return info.type == 'pistol' or PISTOL_IDS[info.idx] == true
            end
            local function valid_weapon(info)
                if info == nil then
                    return false
                end
                if info.type == 'grenade' or info.type == 'knife'
                    or info.type == 'c4' or info.type == 'bomb' then
                    return info.idx == 31
                end
                if info.weapon_type_int == 9 or info.weapon_type_int == 0 then
                    return false
                end
                if info.is_full_auto then
                    return false
                end
                if is_pistol(info) and not ref.allow_pistols:get() then
                    return false
                end
                return true
            end
            local function get_minimum_damage()
                if software.is_override_minimum_damage() then
                    return software.get_override_damage()
                end
                return software.get_minimum_damage()
            end
            local function predict_position(position, velocity, ticks, gravity)
                local time = ticks * globals.tickinterval()
                local result = position + velocity * time
                if gravity then
                    result.z = result.z - 400 * time * time
                end
                return result
            end
            local function clamp_eye(me, eye, predicted)
                local fraction = client.trace_line(
                    me,
                    eye.x, eye.y, eye.z,
                    predicted.x, predicted.y, predicted.z
                )
                if fraction ~= nil and fraction < 1 then
                    predicted = eye + (predicted - eye) * math.max(0, fraction - 0.01)
                end
                return predicted
            end
            local function will_land(me, origin, velocity, ticks)
                local predicted = predict_position(origin, velocity, ticks, true)
                predicted.z = predicted.z - 2
                if predicted.z >= origin.z and velocity.z > 0 then
                    return false
                end
                local fraction = client.trace_line(
                    me,
                    origin.x, origin.y, origin.z,
                    predicted.x, predicted.y, predicted.z
                )
                return fraction ~= nil and fraction < 1
            end
            local function should_discharge(me, eye, predicted_eye, origin, minimum_damage)
                local threat = client.current_threat()
                local enemies = entity.get_players(true) or { }
                for i = 1, #enemies do
                    local enemy = enemies[i]
                    if enemy == nil or not entity.is_alive(enemy) then
                        goto continue
                    end
                    if entity.is_dormant ~= nil then
                        local ok, dormant = pcall(entity.is_dormant, enemy)
                        if ok and dormant then
                            goto continue
                        end
                    end
                    local enemy_x, enemy_y, enemy_z = entity.get_origin(enemy)
                    if enemy_x == nil then
                        goto continue
                    end
                    local dx = enemy_x - origin.x
                    local dy = enemy_y - origin.y
                    local dz = enemy_z - origin.z
                    local distance_sqr = dx * dx + dy * dy + dz * dz
                    if distance_sqr >= 400 * 400 and enemy ~= threat then
                        goto continue
                    end
                    local head_x, head_y, head_z = entity.hitbox_position(enemy, 0)
                    if head_x == nil then
                        goto continue
                    end
                    if client.visible(head_x, head_y, head_z) then
                        return true
                    end
                    local hit, damage = client.trace_bullet(
                        me,
                        predicted_eye.x, predicted_eye.y, predicted_eye.z,
                        head_x, head_y, head_z,
                        false
                    )
                    local health = entity.get_prop(enemy, 'm_iHealth') or 100
                    local required = math.min(minimum_damage, health)
                    if hit == enemy and (damage or 0) >= required then
                        return true
                    end
                    ::continue::
                end
                return false
            end
            local function on_setup_command(cmd)
                active = false
                session.auto_teleport_active = false
                if not ref.enabled:get() or not ref.hotkey:get() then
                    return
                end
                local me = entity.get_local_player()
                if me == nil or not entity.is_alive(me) then
                    return
                end
                if not software.is_double_tap_active()
                    or software.is_duck_peek_assist() then
                    return
                end
                local charge = get_charge_ticks()
                local velocity = localplayer.velocity or vector(
                    entity.get_prop(me, 'm_vecVelocity')
                )
                local speed = math.sqrt(velocity.x * velocity.x + velocity.y * velocity.y)
                local jumping = not localplayer.is_onground or cmd.in_jump == 1
                if charge < 8 or latest_command == cmd.command_number
                    or speed < 100 or not jumping then
                    return
                end
                local weapon = entity.get_player_weapon(me)
                local info = weapon ~= nil and csgo_weapons(weapon) or nil
                if not valid_weapon(info) then
                    return
                end
                local eye_x, eye_y, eye_z = client.eye_position()
                local origin_x, origin_y, origin_z = entity.get_origin(me)
                if eye_x == nil or origin_x == nil then
                    return
                end
                local eye = vector(eye_x, eye_y, eye_z)
                local origin = vector(origin_x, origin_y, origin_z)
                local predicted_eye = predict_position(eye, velocity, charge, true)
                predicted_eye = clamp_eye(me, eye, predicted_eye)
                if not should_discharge(
                    me,
                    eye,
                    predicted_eye,
                    origin,
                    get_minimum_damage()
                ) then
                    return
                end
                if ref.ensure_landing:get()
                    and not will_land(me, origin, velocity, charge) then
                    return
                end
                latest_command = cmd.command_number
                active = true
                session.auto_teleport_active = true
                cmd.discharge_pending = true
            end
            local function on_shutdown()
                active = false
                session.auto_teleport_active = false
                latest_command = -1
            end
            ref.enabled:set_callback(function(item)
                if not item:get() then
                    on_shutdown()
                end
            end)
            utils.event_callback('setup_command', on_setup_command)
            utils.event_callback('level_init', on_shutdown)
            utils.event_callback('shutdown', on_shutdown)
        end
        local dt_bug_fix do
            local ref = resource.main.ragebot.dt_bug_fix
            local patches = {
                {
                    address = 0x433ABF59,
                    original = { 0x74, 0x13 },
                    patched = { 0xEB, 0x13 }
                },
                {
                    address = 0x433ABFFE,
                    original = { 0x0F, 0x85, 0x9A, 0x02, 0x00, 0x00 },
                    patched = { 0x0F, 0x84, 0x9A, 0x02, 0x00, 0x00 }
                },
                {
                    address = 0x433AC0F7,
                    original = { 0x0F, 0x85, 0xA1, 0x02, 0x00, 0x00 },
                    patched = { 0x0F, 0x84, 0xA1, 0x02, 0x00, 0x00 }
                },
                {
                    address = 0x433AC167,
                    original = { 0x0F, 0x86, 0x31, 0x01, 0x00, 0x00 },
                    patched = { 0xE9, 0x32, 0x01, 0x00, 0x00, 0x90 }
                },
                {
                    address = 0x433ABEA5,
                    original = { 0x0F, 0x8E, 0xF3, 0x03, 0x00, 0x00 },
                    patched = { 0xE9, 0xF4, 0x03, 0x00, 0x00, 0x90 }
                }
            }
            local active = false
            local function bytes_match(patch, bytes)
                local pointer = ffi.cast('uint8_t*', patch.address)
                for i = 1, #bytes do
                    if pointer[i - 1] ~= bytes[i] then
                        return false
                    end
                end
                return true
            end
            local function write_bytes(patch, bytes)
                local pointer = ffi.cast('uint8_t*', patch.address)
                for i = 1, #bytes do
                    pointer[i - 1] = bytes[i]
                end
            end
            local function apply_patches()
                if active then
                    return
                end
                for i = 1, #patches do
                    local patch = patches[i]
                    if not bytes_match(patch, patch.original) then
                        return
                    end
                end
                for i = 1, #patches do
                    local patch = patches[i]
                    write_bytes(patch, patch.patched)
                end
                active = true
            end
            local function restore_patches()
                if not active then
                    return
                end
                for i = 1, #patches do
                    local patch = patches[i]
                    if bytes_match(patch, patch.patched) then
                        write_bytes(patch, patch.original)
                    end
                end
                active = false
            end
            local function on_shutdown()
                restore_patches()
            end
            ref.enabled:set_callback(function(item)
                if item:get() then
                    apply_patches()
                else
                    restore_patches()
                end
            end, true)
            utils.event_callback('shutdown', on_shutdown)
        end
        local hideshots_fix do
            local ref = resource.main.ragebot.hideshots_fix
            local ref_fake_lag_enabled = ui.reference('AA', 'Fake lag', 'Enabled')
            local function restore_values()
                override.unset(ref_fake_lag_enabled)
            end
            local function update_values()
                override.set(ref_fake_lag_enabled, false)
            end
            local function on_shutdown()
                restore_values()
            end
            local function on_paint_ui()
                restore_values()
            end
            local function on_setup_command()
                local is_fake_duck = software.is_duck_peek_assist()
                local is_double_tap = software.is_double_tap_active()
                local is_on_shot_antiaim = software.is_on_shot_antiaim_active()
                local should_update = (
                    is_on_shot_antiaim
                    and not is_double_tap
                    and not is_fake_duck
                )
                if should_update then
                    update_values()
                else
                    restore_values()
                end
            end
            local function update_event_callbacks(value)
                if not value then
                    restore_values()
                end
                utils.event_callback(
                    'shutdown',
                    on_shutdown,
                    value
                )
                utils.event_callback(
                    'paint_ui',
                    on_paint_ui,
                    value
                )
                utils.event_callback(
                    'setup_command',
                    on_setup_command,
                    value
                )
            end
            local callbacks do
                local function on_enabled(item)
                    update_event_callbacks(item:get())
                end
                ref.enabled:set_callback(
                    on_enabled, true
                )
            end
        end
        local hitscan_fix do
            local ref = resource.main.ragebot.hitscan_fix
            local function to_u8(value)
                return math.floor(value) % 0x100
            end
            local function to_le32(value)
                value = math.floor(value)
                if value < 0 then
                    value = value + 0x100000000
                end
                return {
                    value % 0x100,
                    math.floor(value / 0x100) % 0x100,
                    math.floor(value / 0x10000) % 0x100,
                    math.floor(value / 0x1000000) % 0x100
                }
            end
            local function join(first, second)
                local bytes = { }
                for i = 1, #first do
                    bytes[#bytes + 1] = first[i]
                end
                for i = 1, #second do
                    bytes[#bytes + 1] = second[i]
                end
                return bytes
            end
            local function cmp_imm32(address, register, original)
                return {
                    kind = 'cmp_imm32',
                    address = address,
                    register = register,
                    original = join({ 0x81, register }, to_le32(original)),
                    build = function(value)
                        return join({ 0x81, register }, to_le32(value))
                    end
                }
            end
            local function push_imm8(address, original)
                return {
                    kind = 'push_imm8',
                    address = address,
                    original = { 0x6A, original },
                    build = function(value)
                        return { 0x6A, to_u8(value) }
                    end
                }
            end
            local function mov_esi_imm32(address, original)
                return {
                    kind = 'mov_esi_imm32',
                    address = address,
                    original = join({ 0xBE }, to_le32(original)),
                    build = function(value)
                        return join({ 0xBE }, to_le32(value))
                    end
                }
            end
            local function disp32(address, prefix, original)
                return {
                    kind = 'disp32',
                    address = address,
                    prefix = prefix,
                    original = join(prefix, to_le32(original)),
                    build = function(value)
                        return join(prefix, to_le32(value))
                    end
                }
            end
            local function bytes(address, original, patched)
                return {
                    kind = 'bytes',
                    address = address,
                    original = original,
                    patched = patched
                }
            end
            local sample_patches = {
                cmp_imm32(0x4333278D, 0xFF, 0x80),
                cmp_imm32(0x4333285D, 0xF9, 0x80)
            }
            local seed_redirect_patches = {
                disp32(0x433326CF, { 0x0F, 0xB6, 0x88 }, 0x4346FC50),
                disp32(0x4333273E, { 0x0F, 0xB6, 0x87 }, 0x4346FC50),
                disp32(0x433327B3, { 0x0F, 0xB6, 0x91 }, 0x4346FC50),
                disp32(0x4333281F, { 0x0F, 0xB6, 0x80 }, 0x4346FC50)
            }
            local percent_cap_patches = {
                push_imm8(0x43332890, 0x64)
            }
            local hitbox_cap_patches = {
                push_imm8(0x433337EA, 0x13),
                push_imm8(0x43333C88, 0x13)
            }
            local hitbox_mask_patches = {
                mov_esi_imm32(0x43333349, 0xCA)
            }
            local distance_bypass_patches = {
                bytes(0x43333078, { 0x76, 0x27 }, { 0xEB, 0x27 }),
                bytes(0x433330A8, { 0x76, 0x0D }, { 0xEB, 0x0D })
            }
            local groups = {
                sample = sample_patches,
                seed = seed_redirect_patches,
                percent_cap = percent_cap_patches,
                hitbox_cap = hitbox_cap_patches,
                hitbox_mask = hitbox_mask_patches,
                distance_bypass = distance_bypass_patches
            }
            local fixed_seed_table = ffi.new('unsigned char[512]')
            for i = 0, 511 do
                fixed_seed_table[i] = i % 256
            end
            local fixed_seed_address = nil
            local has_seed_address, seed_address = pcall(function()
                return tonumber(ffi.cast(
                    'uintptr_t', ffi.cast('void*', fixed_seed_table)
                ))
            end)
            if has_seed_address and seed_address >= 0 and seed_address <= 0xFFFFFFFF then
                fixed_seed_address = seed_address
            else
                local has_fallback_address, fallback_address = pcall(function()
                    return tonumber(ffi.cast(
                        'unsigned int', ffi.cast('void*', fixed_seed_table)
                    ))
                end)
                if has_fallback_address
                    and fallback_address >= 0
                    and fallback_address <= 0xFFFFFFFF then
                    fixed_seed_address = fallback_address
                end
            end
            local function get_fixed_seed_address()
                fixed_seed_table[0] = fixed_seed_table[0]
                return fixed_seed_address
            end
            local function read_bytes(address, length)
                local result = { }
                local success = pcall(function()
                    local pointer = ffi.cast('unsigned char*', address)
                    for i = 1, length do
                        result[i] = pointer[i - 1]
                    end
                end)
                return success and result or nil
            end
            local function write_bytes(address, values)
                return pcall(function()
                    local pointer = ffi.cast('unsigned char*', address)
                    for i = 1, #values do
                        pointer[i - 1] = values[i]
                    end
                end)
            end
            local function matches(first, second)
                if first == nil or #first ~= #second then
                    return false
                end
                for i = 1, #first do
                    if first[i] ~= second[i] then
                        return false
                    end
                end
                return true
            end
            local function is_patch_valid(patch)
                local current = read_bytes(patch.address, #patch.original)
                if matches(current, patch.original) then
                    return true
                end
                if patch.kind == 'bytes' then
                    return matches(current, patch.patched)
                end
                if current == nil then
                    return false
                end
                if patch.kind == 'cmp_imm32' then
                    return current[1] == 0x81 and current[2] == patch.register
                end
                if patch.kind == 'push_imm8' then
                    return current[1] == 0x6A
                end
                if patch.kind == 'mov_esi_imm32' then
                    return current[1] == 0xBE
                end
                for i = 1, #patch.prefix do
                    if current[i] ~= patch.prefix[i] then
                        return false
                    end
                end
                return true
            end
            local function is_group_valid(group)
                for i = 1, #group do
                    if not is_patch_valid(group[i]) then
                        return false
                    end
                end
                return true
            end
            local valid = fixed_seed_address ~= nil
            for _, group in pairs(groups) do
                valid = valid and is_group_valid(group)
            end
            local active = { }
            local values = { }
            local function apply_group(group, value)
                for i = 1, #group do
                    local patch = group[i]
                    local patched = patch.kind == 'bytes'
                        and patch.patched
                        or patch.build(value)
                    if not write_bytes(patch.address, patched) then
                        return false
                    end
                end
                return true
            end
            local function restore_group(name)
                if not active[name] then
                    return
                end
                local group = groups[name]
                for i = 1, #group do
                    local patch = group[i]
                    write_bytes(patch.address, patch.original)
                end
                active[name] = false
                values[name] = nil
            end
            local function update_group(name, enabled, value)
                if not enabled then
                    restore_group(name)
                    return
                end
                if active[name] and values[name] == value then
                    return
                end
                if apply_group(groups[name], value) then
                    active[name] = true
                    values[name] = value
                end
            end
            local function restore_all()
                for name in pairs(groups) do
                    restore_group(name)
                end
            end
            local duck_peek_active = nil
            local airborne = nil
            local post_landing_ticks = 0
            local last_sample_count = nil
            local function get_sample_count()
                if not ref.spread_samples:get() then
                    return nil
                end
                if software.is_duck_peek_assist() then
                    return 128
                end
                if not localplayer.is_onground
                    or post_landing_ticks > 0 then
                    return 256
                end
                return ref.sample_count:get()
            end
            local function update()
                if not valid then
                    return
                end
                if not ref.enabled:get() then
                    restore_all()
                    return
                end
                local samples = get_sample_count()
                local use_fixed_seed = ref.fixed_seed_order:get()
                    or (samples ~= nil and samples > 128)
                update_group('seed', use_fixed_seed, get_fixed_seed_address())
                update_group('sample', samples ~= nil, samples)
                update_group(
                    'percent_cap',
                    ref.percent_cap.enabled:get(),
                    ref.percent_cap.value:get()
                )
                update_group(
                    'hitbox_cap',
                    ref.hitbox_cap.enabled:get(),
                    ref.hitbox_cap.value:get()
                )
                update_group(
                    'hitbox_mask',
                    ref.hitbox_mask.enabled:get(),
                    ref.hitbox_mask.value:get()
                )
                update_group(
                    'distance_bypass', ref.distance_bypass:get(), true
                )
            end
            local function on_setup_command()
                local is_active = software.is_duck_peek_assist()
                local is_airborne = not localplayer.is_onground
                local was_airborne = airborne == true
                if is_airborne or was_airborne then
                    post_landing_ticks = 4
                end
                local samples = get_sample_count()
                local should_update = duck_peek_active ~= is_active
                    or airborne ~= is_airborne
                    or last_sample_count ~= samples
                duck_peek_active = is_active
                airborne = is_airborne
                last_sample_count = samples
                if should_update and ref.enabled:get()
                    and ref.spread_samples:get() then
                    update()
                end
                if not is_airborne and post_landing_ticks > 0 then
                    post_landing_ticks = post_landing_ticks - 1
                end
            end
            local function on_shutdown()
                restore_all()
            end
            local callbacks do
                local function on_value_changed()
                    update()
                end
                ref.enabled:set_callback(on_value_changed, true)
                ref.spread_samples:set_callback(on_value_changed)
                ref.sample_count:set_callback(on_value_changed)
                ref.fixed_seed_order:set_callback(on_value_changed)
                ref.percent_cap.enabled:set_callback(on_value_changed)
                ref.percent_cap.value:set_callback(on_value_changed)
                ref.hitbox_cap.enabled:set_callback(on_value_changed)
                ref.hitbox_cap.value:set_callback(on_value_changed)
                ref.hitbox_mask.enabled:set_callback(on_value_changed)
                ref.hitbox_mask.value:set_callback(on_value_changed)
                ref.distance_bypass:set_callback(on_value_changed)
            end
            utils.event_callback('setup_command', on_setup_command)
            utils.event_callback('shutdown', on_shutdown)
        end
    end
    local anim_breaker do
        local ref = resource.main.animations
        local ANIMATION_LAYER_MOVEMENT_MOVE = 6
        local ANIMATION_LAYER_LEAN = 12
        local anim_data = {
            layers = {
                [0] = { cycle = 0, weight = 0 },
                [1] = { cycle = 0, weight = 0 },
                [2] = { cycle = 0, weight = 0 },
                [3] = { cycle = 0, weight = 0 },
                [4] = { cycle = 0, weight = 0 },
                [5] = { cycle = 0, weight = 0 },
                [6] = { cycle = 0, weight = 0 },
                [7] = { cycle = 0, weight = 0 },
                [8] = { cycle = 0, weight = 0 },
                [9] = { cycle = 0, weight = 0 },
                [10] = { cycle = 0, weight = 0 },
                [11] = { cycle = 0, weight = 0 },
                [12] = { cycle = 0, weight = 0 },
                [13] = { cycle = 0, weight = 0 },
                [14] = { cycle = 0, weight = 0 },
                [15] = { cycle = 0, weight = 0 },
            },
            server_anim_states = { },
            last_sim_time = 0,
            last_velocity = 0,
            last_duck_amount = 0,
            last_weapon = nil,
        }
        local function update_air_legs(player, layer)
            if player == nil or layer == nil then
                return
            end
            local value = ref.air_legs:get()
            if value == 'Static' then
                local weight = ref.air_legs_weight:get()
                entity.set_prop(player, 'm_flPoseParameter', weight * 0.01, 6)
                return
            end
            if value == 'Moonwalk' then
                layer.weight = 1.0
                layer.cycle = (globals.curtime() * 0.55) % 1
                return
            end
            if value == 'Kangaroo' then
                entity.set_prop(player, 'm_flPoseParameter', math.random(), 3)
                entity.set_prop(player, 'm_flPoseParameter', math.random(), 7)
                entity.set_prop(player, 'm_flPoseParameter', math.random(), 6)
                return
            end
        end
        local function update_ground_legs(player)
            local value = ref.ground_legs:get()
            if value == 'Static' then
                entity.set_prop(player, 'm_flPoseParameter', 1.0, 0)
                override.set(software.antiaimbot.other.leg_movement, 'Always slide')
                return
            end
            if value == 'Jitter' then
                local tickcount = globals.tickcount()
                local offset_1 = ref.legs_offset_1:get()
                local offset_2 = ref.legs_offset_2:get()
                local speed = ref.legs_jitter_time:get()
                local mul = 1.0 / (tickcount % (speed * 4) >= (speed * 2) and 200 or 400)
                local offset = tickcount % (speed * 2) >= (speed) and offset_1 or offset_2
                entity.set_prop(player, 'm_flPoseParameter', offset * mul, 0)
                override.set(software.antiaimbot.other.leg_movement, 'Always slide')
                return
            end
            if value == 'Moonwalk' then
                entity.set_prop(player, 'm_flPoseParameter', 0.0, 7)
                override.set(software.antiaimbot.other.leg_movement, 'Never slide')
                return
            end
            if value == 'Kangaroo' then
                entity.set_prop(player, 'm_flPoseParameter', math.random(), 3)
                entity.set_prop(player, 'm_flPoseParameter', math.random(), 7)
                entity.set_prop(player, 'm_flPoseParameter', math.random(), 6)
                override.unset(software.antiaimbot.other.leg_movement)
                return
            end
            if value == 'Pacan4ik' then
                local offset_1 = ref.legs_offset_1:get() * 0.01
                local offset_2 = ref.legs_offset_2:get() * 0.01
                local leg_movement = utils.random_int(0, 1) == 0
                    and 'Off' or 'Always slide'
                entity.set_prop(player, 'm_flPoseParameter', utils.random_float(offset_1, offset_2), 0)
                override.set(software.antiaimbot.other.leg_movement, leg_movement)
                return
            end
            override.unset(software.antiaimbot.other.leg_movement)
        end
        local function update_pitch_on_land(player, animstate)
            if not ref.options:get 'Pitch zero on land' then
                return
            end
            if animstate.hit_in_ground_animation then
                entity.set_prop(player, 'm_flPoseParameter', 0.5, 12)
            end
        end
        local function update_move_lean(layer)
            if not ref.options:get 'Move lean' then
                return
            end
            local value = ref.move_lean:get()
            if value == -1 or not localplayer.is_moving then
                return
            end
            layer.weight = value
        end
        local function update_animfix_data(cmd)
            local me = entity.get_local_player()
            if me == nil then
                return
            end
            local entity_info = c_entity(me)
            if entity_info == nil then
                return
            end
            local anim_state = entity_info:get_anim_state()
            if anim_state == nil then
                return
            end
            local layer_move = entity_info:get_anim_overlay(ANIMATION_LAYER_MOVEMENT_MOVE)
            local layer_lean = entity_info:get_anim_overlay(ANIMATION_LAYER_LEAN)
            if localplayer.is_onground then
                update_ground_legs(me)
                update_pitch_on_land(me, anim_state)
            else
                update_air_legs(me, layer_move)
            end
            update_move_lean(layer_lean)
            local sim_time = globals.servertickcount()
            local vel_x, vel_y = entity.get_prop(me, 'm_vecVelocity')
            local velocity = math.sqrt(vel_x * vel_x + vel_y * vel_y)
            local duck_amount = entity.get_prop(me, 'm_flDuckAmount')
            local ducking = entity.get_prop(me, 'm_bDucking') == 1
            local on_ground = bit.band(entity.get_prop(me, 'm_fFlags'), 1) == 1
            local current_weapon = entity.get_player_weapon(me)
            if velocity < 0.1 then
                velocity = 0
            end
            local server_state = {
                layers = { },
                time = sim_time,
                ducking = ducking,
                on_ground = on_ground,
                velocity = velocity,
                duck_amount = duck_amount,
                weapon = current_weapon
            }
            for layer_idx, _ in pairs(anim_data.layers) do
                local layer = entity_info:get_anim_overlay(layer_idx)
                if layer ~= nil then
                    server_state.layers[layer_idx] = {
                        cycle = layer.cycle,
                        weight = layer.weight
                    }
                end
            end
            table.insert(anim_data.server_anim_states, server_state)
            if #anim_data.server_anim_states > 60 then
                table.remove(anim_data.server_anim_states, 1)
            end
        end
        local function update_animfix_render()
            if not ref.options:get 'Smooth animfix' then
                return
            end
            local me = entity.get_local_player()
            if me == nil then
                return
            end
            local entity_info = c_entity(me)
            if entity_info == nil then
                return
            end
            local anim_state = entity_info:get_anim_state()
            if anim_state == nil then
                return
            end
            local current_time = globals.realtime()
            local server_states = anim_data.server_anim_states
            if #server_states < 2 then
                return
            end
            local state1, state2
            for i = #server_states - 1, 1, -1 do
                if server_states[i].time <= current_time and server_states[i + 1].time >= current_time then
                    state1 = server_states[i]
                    state2 = server_states[i + 1]
                    break
                end
            end
            if not state1 or not state2 then
                state1 = server_states[#server_states - 1]
                state2 = server_states[#server_states]
            end
            local t = (current_time - state1.time) / (state2.time - state1.time)
            t = math.max(0, math.min(t, 1))
            for layer_idx, _ in pairs(anim_data.layers) do
                local layer = entity_info:get_anim_overlay(layer_idx)
                if layer and state1.layers[layer_idx] and state2.layers[layer_idx] then
                    local cycle1 = state1.layers[layer_idx].cycle
                    local cycle2 = state2.layers[layer_idx].cycle
                    local weight1 = state1.layers[layer_idx].weight
                    local weight2 = state2.layers[layer_idx].weight
                    if (layer_idx == 1 or layer_idx == 2) and state1.weapon ~= state2.weapon then
                        layer.cycle = cycle2
                        layer.weight = weight2
                    else
                        layer.cycle = utils.lerp(cycle1, cycle2, t)
                        layer.weight = utils.lerp(weight1, weight2, t)
                    end
                end
            end
            local velocity = utils.lerp(state1.velocity, state2.velocity, t)
            local duck_amount = utils.lerp(state1.duck_amount, state2.duck_amount, t)
            local current_weapon = state1.weapon
            anim_data.last_velocity = velocity
            anim_data.last_duck_amount = duck_amount
            anim_data.last_weapon = current_weapon
        end
        local function restore_values()
            override.unset(software.antiaimbot.other.leg_movement)
        end
        local function on_shutdown()
            restore_values()
        end
        local function on_pre_render()
            local me = entity.get_local_player()
            if me == nil or not entity.is_alive(me) then
                return
            end
            local entity_info = c_entity(me)
            if entity_info == nil then
                return
            end
            local animstate = entity_info:get_anim_state()
            if animstate == nil then
                return
            end
            local layer_move = entity_info:get_anim_overlay(ANIMATION_LAYER_MOVEMENT_MOVE)
            local layer_lean = entity_info:get_anim_overlay(ANIMATION_LAYER_LEAN)
            update_animfix_render()
            if localplayer.is_onground then
                update_ground_legs(me)
                update_pitch_on_land(me, animstate)
            else
                update_air_legs(me, layer_move)
            end
            update_move_lean(layer_lean)
        end
        local function update_event_callbacks(value)
            if not value then
                restore_values()
                utils.event_callback(
                    'setup_command',
                    update_animfix_data,
                    false
                )
            end
            utils.event_callback(
                'shutdown',
                on_shutdown,
                value
            )
            utils.event_callback(
                'pre_render',
                on_pre_render,
                value
            )
        end
        local callbacks do
            local function on_options(item)
                local value = item:get 'Smooth animfix'
                utils.event_callback(
                    'setup_command',
                    update_animfix_data,
                    value
                )
            end
            ref.options:set_callback(
                on_options, true
            )
            update_event_callbacks(true)
        end
    end
    local miscellaneous do
        local fps_optimize do
            local ref = resource.main.miscellaneous.fps_optimize
            local changed = false
            local tree = { } do
                local function wrap(convar, value)
                    local item = { }
                    item.convar = convar
                    item.old_value = nil
                    item.new_value = value
                    return item
                end
                tree['Blood'] = {
                    wrap(cvar.violence_hblood, 0)
                }
                tree['Bloom'] = {
                    wrap(cvar.mat_disable_bloom, 1)
                }
                tree['Decals'] = {
                    wrap(cvar.r_drawdecals, 0)
                }
                tree['Shadows'] = {
                    wrap(cvar.r_shadows, 0),
                    wrap(cvar.cl_csm_static_prop_shadows, 0),
                    wrap(cvar.cl_csm_shadows, 0),
                    wrap(cvar.cl_csm_world_shadows, 0),
                    wrap(cvar.cl_foot_contact_shadows, 0),
                    wrap(cvar.cl_csm_viewmodel_shadows, 0),
                    wrap(cvar.cl_csm_rope_shadows, 0),
                    wrap(cvar.cl_csm_sprite_shadows, 0),
                    wrap(cvar.cl_csm_translucent_shadows, 0),
                    wrap(cvar.cl_csm_entity_shadows, 0),
                    wrap(cvar.cl_csm_world_shadows_in_viewmodelcascad, 0)
                }
                tree['Sprites'] = {
                    wrap(cvar.r_drawsprites, 0)
                }
                tree['Particles'] = {
                    wrap(cvar.r_drawparticles, 0)
                }
                tree['Ropes'] = {
                    wrap(cvar.r_drawropes, 0)
                }
                tree['Dynamic lights'] = {
                    wrap(cvar.mat_disable_fancy_blending, 1)
                }
                tree['Map details'] = {
                    wrap(cvar.func_break_max_pieces, 0),
                    wrap(cvar.props_break_max_pieces, 0)
                }
                tree['Weapon effects'] = {
                    wrap(cvar.muzzleflash_light, 0),
                    wrap(cvar.r_drawtracers_firstperson, 0)
                }
            end
            local function restore_convars()
                if not changed then
                    return
                end
                for _, v in pairs(tree) do
                    for i = 1, #v do
                        local item = v[i]
                        local convar = item.convar
                        if item.old_value == nil then
                            goto continue
                        end
                        convar:set_int(item.old_value)
                        item.old_value = nil
                        ::continue::
                    end
                end
                changed = false
            end
            local function update_convars()
                if changed then
                    return
                end
                local values = ref.list:get()
                for i = 1, #values do
                    local value = values[i]
                    local items = tree[value]
                    for j = 1, #items do
                        local item = items[j]
                        local convar = item.convar
                        if convar == nil or item.old_value ~= nil then
                            goto continue
                        end
                        item.old_value = convar:get_int()
                        convar:set_int(item.new_value)
                        ::continue::
                    end
                end
                changed = true
            end
            local function on_shutdown()
                restore_convars()
            end
            local function on_net_update_end()
                update_convars()
            end
            local callbacks do
                local function on_list(item)
                    restore_convars()
                    update_convars()
                end
                local function on_enabled(item)
                    local value = item:get()
                    if value then
                        ref.list:set_callback(on_list, true)
                    else
                        ref.list:unset_callback(on_list)
                    end
                    if not value then
                        restore_convars()
                    end
                    utils.event_callback(
                        'shutdown',
                        on_shutdown,
                        value
                    )
                    utils.event_callback(
                        'net_update_end',
                        on_net_update_end,
                        value
                    )
                end
                ref.enabled:set_callback(
                    on_enabled, true
                )
            end
        end
        local trash_talk do
            local ref = resource.main.miscellaneous.trash_talk
            local MESSAGES = {
                ['On Kill'] = { },
                ['On Death'] = { },
                ['Revenge'] = {{{'1',1.2}}},
                ['Revenge reply'] = {}
            }
            local pending_killer, awaiting_reply = nil,nil
            local query = { }
            local last_msg = { }
            local bags = { }
            local PHRASES_URL = 'https://raw.githubusercontent.com/skeetcs2/Radiant.lua/refs/heads/main/Phrases.txt'
            local function trim_text(value)
                return (tostring(value or ''):gsub('^%s+', ''):gsub('%s+$', ''))
            end
            local function split_phrase_parts(line)
                local parts = { }
                for part in (line .. '|'):gmatch('(.-)|') do
                    part = trim_text(part)
                    if part ~= '' then
                        parts[#parts + 1] = { part, 1.2 }
                    end
                end
                return parts
            end
            local BUILTIN_PHRASES = {
                "𝘤𝘳𝘺𝘪𝘯𝘨? 𝘳𝘢𝘥𝘪𝘢𝘯𝘵 𝘥𝘰𝘦𝘴𝘯'𝘵 𝘤𝘢𝘳𝘦.",
                "закрой ебало пидорас",
                "🔱 𝖨𝖳𝖲 𝖭𝖮𝖳 𝖫𝖴𝖢𝖪, 𝖨𝖳𝖲 𝖩𝖴𝖲𝖳 𝖠 𝖲𝖪𝖨𝖫𝖫 𝖨𝖲𝖲𝖴𝖤 🔱",
                "─── 𝘠𝘖𝘜 𝘊𝘈𝘕𝘕𝘖𝘛 𝘋𝘌𝘍𝘌𝘈𝘛 𝘛𝘏𝘌 𝘖𝘕𝘌 𝘞𝘏𝘖 𝘏𝘈𝘚 𝘕𝘖𝘛𝘏𝘐𝘕𝘎 𝘛𝘖 𝘓𝘖𝘚𝘌 ───",
                "❖ ɢᴇᴛ ɢᴏᴏᴅ, ɢᴇᴛ ʀᴀᴅɪᴀɴᴛ, ɢᴇᴛ sᴋᴇᴇᴛ ❖",
                "𝚖𝚎𝚝𝚊 𝚊𝚗𝚝𝚒-𝚊𝚒𝚖𝚜: 𝚗𝚘 𝚖𝚎𝚛𝚌𝚢, 𝚓𝚞𝚜𝚝 𝚖𝚒𝚜𝚜𝚎𝚜 𝚏𝚘𝚛 𝚢𝚘𝚞",
                "𝒹𝑜𝓃𝓉 𝒽𝒾𝓉 𝓂𝓎 𝒶𝒶? 𝑔𝑒𝓉 𝓇𝒶𝒹𝒾𝒶𝓃𝓉 𝓈𝑜 𝓉𝒽𝒶𝓉 𝓉𝒽𝑒𝓎 𝒹𝑜𝓃𝓉 𝒽𝒾𝓉 𝓎𝑜𝓊 𝑒𝒾𝓉𝒽𝑒𝓇 >_<",
                "✧･ﾟ: ✧･ﾟ: ᴍᴀsᴛᴇʀ ᴛʜᴇ ᴍᴇᴛᴀ :･ﾟ✧:･ﾟ✧",
                "☠️ 𝚗𝚘 𝚖𝚎𝚛𝚌𝚢, 𝚓𝚞𝚜𝚝 𝚛𝚎𝚜𝚞𝚕𝚝𝚜 ☠️",
                "»» ᴠɪsɪᴛ ᴏᴜʀ ᴘʀɪᴠᴀᴛᴇ ᴄʟᴜʙ ʜᴇʀᴇ »» 𝐭.𝐦𝐞/𝐠𝐫𝐨𝐮𝐩𝐬𝐤𝐞𝐞𝐭",
                "░▒▓ ᴛɪʀᴇᴅ ᴏғ ʙᴇɪɴɢ ᴀ ʟᴏsᴇʀ? ᴄʜᴇᴄᴋ ᴛʜɪs ᴏᴜᴛ ▓▒░ ➔ 𝐭.𝐦𝐞/𝐠𝐫𝐨𝐮𝐩𝐬𝐤𝐞𝐞𝐭",
                "⌱ ɴᴇᴡ ᴇʀᴀ ᴏғ ʜ𝟺ᴄᴋɪɴɢ: ᴍᴏʀᴇ ɪɴᴛᴇʟʟɪɢᴇɴᴄᴇ ⌱",
                "▰▱ loading new mindset 𝟿𝟿% ▰▰",
                "⎾ 𝘠𝘖𝘜𝘙 𝘔𝘖𝘝𝘌𝘔𝘌𝘕𝘛𝘚 𝘈𝘙𝘌 𝘛𝘖𝘖𝘖 𝘗𝘙𝘌𝘋𝘐𝘊𝘛𝘈𝘉𝘓𝘌 ⏌",
                "⚜ 𝘚𝘒𝘌𝘌𝘛.𝘊𝘊 ── 𝘜𝘕𝘔𝘐𝘚𝘚𝘈𝘉𝘓𝘌 ⚜",
                "▰▰▰ 𝗦𝗞𝗘𝗘𝗧.𝗖𝗖 𝗢𝗪𝗡𝗦 𝗧𝗛𝗜𝗦 𝗦𝗘𝗥𝗩𝗘𝗥 ▰▰▰",
                "❖ ɢᴀᴍᴇsᴇɴsᴇ: ɴᴇᴡ ᴇʀᴀ ᴏғ ᴅᴏᴍɪɴᴀᴛɪᴏɴ ❖",
                "删游戏吧，垃圾 ╮(￣▽￣)╭",
                "闭嘴吧，下等生物 (✖╭╮✖)",
                "给爷爬 ᕙ(⇀‸↼″)ᕗ",
                "ᴘʀᴇᴅɪᴄᴛᴇᴅ ᴡɪᴛʜ ʟᴀɢᴄᴏᴍᴘ 𝟶",
                "✧･ﾟ: ✧･ﾟ: ᴘʀɪᴠᴀᴛᴇ ᴄʟᴜʙ + ʟᴀɢᴄᴏᴍᴘ 𝟶 = ᴜɴʜɪᴛᴛᴀʙʟᴇ :･ﾟ✧:･ﾟ✧",
                "1 петушара ебаная",
                "лордмаус напастил, но тебе не помогло",
                "Такого даже скит не забустит",
                "не плачь пидор завтра школа",
                "юид полиция подъехала открывай дверь уебыч",
                "ЪЪЪЪ))))",
                "Европа ФМ передает что твоя мать шлюха чачача",
                "death: даже ангелы иногда платят кровью",
                "death: чушка ебанная",
                "[revenge] 1",
                "[revenge] соси лошара ебанный без скита",
                "[revenge] карма пидорас.",
                "[reply] закрой ебало хач",
                "[reply] нет",
            }
            local builtin_applied = false
            local BUILTIN_SPECIAL = {
                ['[revenge]'] = 'revenge',
                ['[reply]'] = 'reply',
                ['death:'] = 'death',
                ['[death]'] = 'death'
            }
            local function apply_phrases(kills, deaths, revenge, replies)
                local updated = 0
                if #kills > 0 then
                    MESSAGES['On Kill'] = kills
                    bags['On Kill'] = nil
                    last_msg['On Kill'] = nil
                    updated = updated + #kills
                end
                if #deaths > 0 then
                    MESSAGES['On Death'] = deaths
                    bags['On Death'] = nil
                    last_msg['On Death'] = nil
                    updated = updated + #deaths
                end
                if #revenge>0 then MESSAGES['Revenge']=revenge; bags['Revenge']=nil; updated=updated+#revenge end
                MESSAGES['Revenge reply']=replies
                bags['Revenge reply']=nil
                return updated
            end
            local function apply_builtin_phrases()
                if builtin_applied then
                    return
                end
                local kills, deaths, revenge, replies = { }, { }, { }, { }
                for i = 1, #BUILTIN_PHRASES do
                    local line = BUILTIN_PHRASES[i]
                    local target = kills
                    local lower = string.lower(line)
                    for prefix, kind in pairs(BUILTIN_SPECIAL) do
                        if string.sub(lower, 1, #prefix) == prefix then
                            line = line:sub(#prefix + 1)
                            line = (line:gsub('^%s+', ''))
                            if kind == 'revenge' then
                                target = revenge
                            elseif kind == 'reply' then
                                target = replies
                            else
                                target = deaths
                            end
                            break
                        end
                    end
                    local parts = split_phrase_parts(line)
                    if #parts > 0 then
                        target[#target + 1] = parts
                    end
                end
                if #kills > 0 or #deaths > 0 or #revenge > 0 then
                    apply_phrases(kills, deaths, revenge, replies)
                    builtin_applied = true
                end
            end
            local PHRASES_NAME = 'radiant_phrases.txt'
            local PHRASES_RELATIVE = 'csgo/radiant_phrases.txt'
            local k32 = nil
            local native_read = nil
            local native_write = nil
            do
                local declarations = {
                    'typedef void* radiant_file;',
                    'typedef unsigned long radiant_dword;',
                    'radiant_file CreateFileA(const char*, radiant_dword, radiant_dword, void*, radiant_dword, radiant_dword, radiant_file);',
                    'int ReadFile(radiant_file, void*, radiant_dword, radiant_dword*, void*);',
                    'int WriteFile(radiant_file, const void*, radiant_dword, radiant_dword*, void*);',
                    'int CloseHandle(radiant_file);',
                    'radiant_dword GetFileSize(radiant_file, radiant_dword*);',
                    'radiant_dword GetEnvironmentVariableA(const char*, char*, radiant_dword);'
                }
                for i = 1, #declarations do
                    pcall(ffi.cdef, declarations[i])
                end
                local ok_kernel, kernel32 = pcall(ffi.load, 'kernel32')
                if ok_kernel and kernel32 ~= nil then
                    k32 = kernel32
                    local invalid = ffi.cast('radiant_file', -1)
                    native_read = function(path)
                        local handle = k32.CreateFileA(path, 0x80000000, 1, nil, 3, 0x80, nil)
                        if handle == invalid then
                            return nil
                        end
                        local size = tonumber(k32.GetFileSize(handle, nil))
                        if size == nil or size <= 0 or size > 1048576 then
                            k32.CloseHandle(handle)
                            return nil
                        end
                        local buffer = ffi.new('char[?]', size)
                        local read = ffi.new('radiant_dword[1]')
                        local ok = k32.ReadFile(handle, buffer, size, read, nil) ~= 0
                        k32.CloseHandle(handle)
                        if not ok then
                            return nil
                        end
                        return ffi.string(buffer, tonumber(read[0]))
                    end
                    native_write = function(path, data)
                        local handle = k32.CreateFileA(path, 0x40000000, 0, nil, 2, 0x80, nil)
                        if handle == invalid then
                            return false
                        end
                        local written = ffi.new('radiant_dword[1]')
                        local ok = k32.WriteFile(handle, data, #data, written, nil) ~= 0
                        k32.CloseHandle(handle)
                        return ok and tonumber(written[0]) == #data
                    end
                end
            end
            local function env_value(name)
                local ok, value = pcall(function ()
                    return os ~= nil and type(os.getenv) == 'function' and os.getenv(name) or nil
                end)
                if ok and type(value) == 'string' and value ~= '' then
                    return value
                end
                if k32 ~= nil then
                    local buffer = ffi.new('char[512]')
                    local size = tonumber(k32.GetEnvironmentVariableA(name, buffer, 512))
                    if size ~= nil and size > 0 and size < 512 then
                        return ffi.string(buffer)
                    end
                end
                return nil
            end
            local function documents_path()
                local home = env_value('USERPROFILE')
                if home == nil then
                    return nil
                end
                return home .. '\\Documents\\' .. PHRASES_NAME
            end
            local function read_phrases_file()
                local path = documents_path()
                if path ~= nil and native_read ~= nil then
                    local body = native_read(path)
                    if type(body) == 'string' and #body > 0 then
                        return body
                    end
                end
                local ok, body = pcall(readfile, PHRASES_RELATIVE)
                if ok and type(body) == 'string' and #body > 0 then
                    return body
                end
                return nil
            end
            local function write_phrases_file(body)
                local path = documents_path()
                if path ~= nil and native_write ~= nil then
                    if native_write(path, body) then
                        return path
                    end
                end
                if pcall(writefile, PHRASES_RELATIVE, body) then
                    return PHRASES_RELATIVE
                end
                return nil
            end
            local function parse_phrases(body)
                local kills, deaths, revenge, replies = {},{},{},{}
                for raw_line in tostring(body):gmatch('[^\r\n]+') do
                    local line = trim_text(raw_line)
                    if line ~= '' and line:sub(1, 1) ~= '#' and line:sub(1, 2) ~= '//' then
                        local target = kills
                        local section, rest = line:match('^%[([%a_]+)%]%s*(.+)$')
                        if section == nil then
                            section, rest = line:match('^([%a_]+)%s*:%s*(.+)$')
                        end
                        if section ~= nil then
                            local key = section:lower()
                            if key == 'kill' or key == 'kills' then
                                line = trim_text(rest)
                            elseif key == 'revenge' then
                                target=revenge; line=trim_text(rest)
                            elseif key == 'reply' or key == 'revenge_reply' then
                                target=replies; line=trim_text(rest)
                            elseif key == 'death' or key == 'deaths' then
                                target = deaths
                                line = trim_text(rest)
                            end
                        end
                        local parts = split_phrase_parts(line)
                        if #parts > 0 then
                            target[#target + 1] = parts
                        end
                    end
                end
                return kills, deaths, revenge, replies
            end
            local function handle_phrases(body, store)
                if type(body) ~= 'string' or trim_text(body) == '' then
                    return 0, false
                end
                local kills, deaths, revenge, replies = parse_phrases(body)
                if #kills + #deaths + #revenge == 0 then return 0, false end
                local updated = apply_phrases(kills, deaths, revenge, replies)
                if updated > 0 then
                    if store then
                        return updated, write_phrases_file(body) ~= nil
                    end
                end
                return updated, false
            end
            local request_generation = 0
            local phrases_alive = true
            local function start_phrases_request(manual)
                request_generation = request_generation + 1
                local generation = request_generation
                local attempts = 0
                if http_get == nil then
                    if manual then client.error_log('radiant: unable to refresh trashtalk (HTTP unavailable)') end
                    return
                end
                local function attempt()
                    if not phrases_alive or generation ~= request_generation then return end
                    attempts = attempts + 1
                    local url = PHRASES_URL
                    if manual then
                        url = url .. '?refresh=' .. tostring(client.random_int(1, 2147483646)) .. tostring(attempts)
                    end
                    local function failed()
                        if not phrases_alive or generation ~= request_generation then return end
                        if manual then
                            client.error_log('radiant: unable to refresh trashtalk; existing phrases retained')
                        elseif attempts < 15 then
                            client.delay_call(20, attempt)
                        end
                    end
                    local ok = pcall(http_get, url, function(success, response)
                        if not phrases_alive or generation ~= request_generation then return end
                        local body, status = nil, nil
                        if type(response) == 'table' then
                            body, status = response.body, tonumber(response.status)
                        elseif type(response) == 'string' then
                            body = response
                        end
                        if not success or (status ~= nil and (status < 200 or status >= 300)) or type(body) ~= 'string' then
                            failed(); return
                        end
                        local updated, stored = handle_phrases(body, true)
                        if updated == 0 then
                            failed()
                        elseif manual and not stored then
                            client.error_log('radiant: trashtalk updated for this session, but could not be saved')
                        end
                    end)
                    if not ok then failed() end
                end
                attempt()
            end
            do
                local cached_body = read_phrases_file()
                if cached_body ~= nil then
                    handle_phrases(cached_body, false)
                end
                apply_builtin_phrases()
            end
            resource.general.global.on_download_phrases = function()
                start_phrases_request(true)
            end
            client.set_event_callback('shutdown', function()
                phrases_alive = false
                request_generation = request_generation + 1
            end)
            client.delay_call(1, function()
                if request_generation == 0 then start_phrases_request(false) end
            end)
            local function clear_query()
                for i = 1, #query do
                    query[i] = nil
                end
            end
            local function in_warmup_period()
                local game_rules = entity.get_game_rules()
                if game_rules == nil then
                    return false
                end
                local warmup_period = entity.get_prop(
                    game_rules, 'm_bWarmupPeriod'
                )
                return warmup_period == 1
            end
            local function shuffled_indices(n)
                local arr = { }
                for i = 1, n do
                    arr[i] = i
                end
                for i = n, 2, -1 do
                    local j = client.random_int(1, i)
                    arr[i], arr[j] = arr[j], arr[i]
                end
                return arr
            end
            local function find_random_msg(type)
                local msg_list = MESSAGES[type]
                if msg_list == nil or #msg_list == 0 then
                    return nil
                end
                local n = #msg_list
                if n == 1 then
                    return msg_list[1]
                end
                local bag = bags[type]
                if bag == nil or #bag == 0 then
                    bag = shuffled_indices(n)
                    if last_msg[type] ~= nil and bag[#bag] == last_msg[type] then
                        bag[#bag], bag[1] = bag[1], bag[#bag]
                    end
                    bags[type] = bag
                end
                local idx = table.remove(bag)
                last_msg[type] = idx
                return msg_list[idx]
            end
            local function send_to_queue(type, context)
                if not ref.triggers:get(type=='Revenge reply' and 'Revenge' or type) then
                    return
                end
                local msg = find_random_msg(type)
                if msg == nil then
                    return
                end
                local cooldown = math.max(0.05, ref.cooldown:get() / 1000)
                for i = 1, #msg do
                    local data = msg[i]
                    table.insert(query, {
                        data[1],
                        i == 1 and 0 or cooldown,
                        context
                    })
                end
            end
            local function format_placeholders(text, context)
                local me = entity.get_local_player()
                local values = { }
                values['%name'] = me and entity.get_player_name(me) or 'player'
                local kills, deaths, ping = 0, 0, 0
                local resource_ent = entity.get_player_resource()
                if me ~= nil and resource_ent ~= nil then
                    kills = entity.get_prop(resource_ent, 'm_iKills', me) or 0
                    deaths = entity.get_prop(resource_ent, 'm_iDeaths', me) or 0
                    ping = entity.get_prop(resource_ent, 'm_iPing', me) or 0
                end
                values['%kills'] = tostring(kills)
                values['%kill'] = tostring(kills)
                values['%deaths'] = tostring(deaths)
                values['%death'] = tostring(deaths)
                values['%kd'] = string.format('%.2f', kills / math.max(1, deaths))
                if me ~= nil then
                    values['%hp'] = tostring(entity.get_prop(me, 'm_iHealth') or 0)
                    values['%health'] = values['%hp']
                    values['%armor'] = tostring(entity.get_prop(me, 'm_ArmorValue') or 0)
                    values['%money'] = tostring(entity.get_prop(me, 'm_iAccount') or 0)
                    local team_num = entity.get_prop(me, 'm_iTeamNum')
                    values['%team'] = team_num == 3 and 'CT' or (team_num == 2 and 'T' or '?')
                    local weapon = entity.get_player_weapon(me)
                    if weapon ~= nil then
                        local classname = entity.get_classname(weapon) or ''
                        values['%weapon'] = classname:gsub('^weapon_', '')
                        values['%ammo'] = tostring(entity.get_prop(weapon, 'm_iClip1') or 0)
                    else
                        values['%weapon'] = 'none'
                        values['%ammo'] = '0'
                    end
                else
                    values['%hp'] = '0'; values['%health'] = '0'
                    values['%armor'] = '0'; values['%money'] = '0'
                    values['%team'] = '?'; values['%weapon'] = 'none'; values['%ammo'] = '0'
                end
                values['%ping'] = tostring(ping)
                values['%fps'] = tostring(math.floor(1 / math.max(0.0001, globals.frametime())))
                values['%speed'] = tostring(math.floor(localplayer.velocity:length()))
                values['%velocity'] = values['%speed']
                local ok_map, map_name = pcall(globals.mapname)
                values['%map'] = (ok_map and map_name) and map_name or 'unknown'
                local h, m, s = client.system_time()
                values['%time'] = string.format('%02d:%02d:%02d', h or 0, m or 0, s or 0)
                if type(context) == 'table' then
                    values['%victim'] = context.victim or 'enemy'
                    values['%enemy'] = context.victim or 'enemy'
                    values['%killer'] = context.killer or 'enemy'
                else
                    values['%victim'] = 'enemy'
                    values['%enemy'] = 'enemy'
                    values['%killer'] = 'enemy'
                end
                return (text:gsub('%%%w+', function(token)
                    local value = values[token:lower()]
                    return value ~= nil and value or token
                end))
            end
            local function say_to_chat(text, context)
                text = format_placeholders(text, context)
                if resource.emoji ~= nil then
                    text = resource.emoji.sanitize(text)
                end
                text=tostring(text):gsub('[%c]',' '):gsub('[";\\]',' '):sub(1,180)
                client.exec('say "' .. text .. '"')
                if context and context.revenge_userid then
                    awaiting_reply={userid=context.revenge_userid, until_time=globals.realtime()+60}
                end
            end
            local function on_player_death(e)
                if not ref.enabled:get() then return end
                local me = entity.get_local_player()
                if me == nil then return end
                local userid = client.userid_to_entindex(e.userid)
                local attacker = client.userid_to_entindex(e.attacker)
                if ref.triggers:get('Revenge') and pending_killer and e.userid==pending_killer then
                    send_to_queue('Revenge',{
                        victim=entity.get_player_name(userid) or 'enemy',
                        killer=entity.get_player_name(userid) or 'enemy',
                        revenge_userid=e.userid
                    })
                    pending_killer=nil
                end
                if me == userid and me ~= attacker then
                    if attacker and entity.is_enemy(attacker) then pending_killer=e.attacker end
                    local context = {
                        killer = attacker and entity.get_player_name(attacker) or 'enemy',
                        victim = me and entity.get_player_name(me) or 'you'
                    }
                    send_to_queue('On Death', context)
                    return
                end
                if me ~= userid and me == attacker then
                    local context = {
                        victim = userid and entity.get_player_name(userid) or 'enemy',
                        enemy = userid and entity.get_player_name(userid) or 'enemy'
                    }
                    send_to_queue('On Kill', context)
                    return
                end
            end
            local function on_player_say(e)
                if not ref.enabled:get() or not ref.triggers:get('Revenge') or not awaiting_reply then return end
                if globals.realtime()>awaiting_reply.until_time then awaiting_reply=nil; return end
                if e.userid~=awaiting_reply.userid then return end
                local id=client.userid_to_entindex(e.userid)
                if not id or not entity.is_enemy(id) then return end
                awaiting_reply=nil
                send_to_queue('Revenge reply',{victim=entity.get_player_name(id) or 'enemy'})
            end
            client.set_event_callback('player_say',on_player_say)
            client.set_event_callback('level_init',function() pending_killer=nil; awaiting_reply=nil; clear_query() end)
            client.set_event_callback('player_disconnect',function(e)
                if pending_killer==e.userid then pending_killer=nil end
                if awaiting_reply and awaiting_reply.userid==e.userid then awaiting_reply=nil end
            end)
            local function on_net_update_start()
                if not ref.enabled:get() then clear_query(); awaiting_reply=nil; pending_killer=nil; return end
                local me_now = entity.get_local_player()
                local msg = query[1]
                if msg == nil then
                    return
                end
                msg[2] = msg[2] - globals.frametime()
                if msg[2] > 0 then
                    return
                end
                say_to_chat(msg[1], msg[3])
                table.remove(query, 1)
            end
            local function update_event_callbacks(value)
                if not value then
                    clear_query()
                end
                utils.event_callback(
                    'player_death',
                    on_player_death,
                    value
                )
                utils.event_callback(
                    'net_update_start',
                    on_net_update_start,
                    value
                )
            end
            client.set_event_callback('paint_ui',function()
                update_event_callbacks(ref.enabled:get())
                if not ref.enabled:get() or not ref.triggers:get('Revenge') then pending_killer=nil; awaiting_reply=nil end
            end)
            local callbacks do
                local function on_enabled(item)
                    update_event_callbacks(item:get())
                end
                ref.enabled:set_callback(
                    on_enabled, true
                )
            end
        end
        local clantag do
            local ref = resource.main.miscellaneous.clantag
            local TAG = 'radiant'
            local old_text = nil
            local original_tag = nil
            local original_known = false
            local function remember_original_tag()
                if not original_known then
                    original_known = true
                    local ok, value = pcall(function ()
                        local me = entity.get_local_player()
                        if me == nil then
                            return ''
                        end
                        return entity.get_prop(me, 'm_szClan') or ''
                    end)
                    if ok then
                        original_tag = value
                    end
                end
            end
            local function set_clan_tag(text)
                if old_text ~= text then
                    remember_original_tag()
                    old_text = text
                    client.set_clan_tag(text)
                end
            end
            local function unset_clan_tag()
                remember_original_tag()
                local original = original_tag or ''
                old_text = nil
                client.set_clan_tag(original)
                client.delay_call(
                    0.3, client.set_clan_tag, original
                )
            end
            local function apply()
                if not ref.enabled:get() then
                    return
                end
                set_clan_tag(TAG)
            end
            local function on_shutdown()
                unset_clan_tag()
            end
            local callbacks do
                local function on_enabled(item)
                    local value = item:get()
                    if value then
                        old_text = nil
                        apply()
                    else
                        unset_clan_tag()
                    end
                    utils.event_callback(
                        'setup_command',
                        apply,
                        value
                    )
                    utils.event_callback(
                        'shutdown',
                        on_shutdown,
                        value
                    )
                end
                ref.enabled:set_callback(
                    on_enabled, true
                )
            end
        end
        local fast_ladder do
            local ref = resource.main.miscellaneous.fast_ladder
            local MOVETYPE_LADDER = 9
            local function is_throwing_grenade(wpn)
                local weapon_info = csgo_weapons(wpn)
                if weapon_info == nil or weapon_info.type ~= 'grenade' then
                    return false
                end
                local throw_time = entity.get_prop(wpn, 'm_fThrowTime')
                if throw_time == nil or throw_time == 0 then
                    return false
                end
                return true
            end
            local function on_setup_command(cmd)
                local me = entity.get_local_player()
                if me == nil then
                    return
                end
                local movetype = entity.get_prop(me, 'm_movetype')
                if movetype ~= MOVETYPE_LADDER or localplayer.is_onground then
                    return
                end
                cmd.yaw = math.floor(0.5 + cmd.yaw)
                cmd.roll = 0
                local wpn = entity.get_player_weapon(me)
                if wpn == nil then
                    return
                end
                if is_throwing_grenade(wpn) then
                    return
                end
                local forward = vector(entity.get_prop(me, 'm_vecLadderNormal'))
                if forward:lengthsqr() == 0 then
                    return
                end
                local view = vector(client.camera_angles())
                local angle = vector(forward:angles())
                local delta_yaw = angle.y - view.y + 180
                local delta_pitch = angle.x - view.x
                delta_yaw = utils.normalize(delta_yaw, -180, 180)
                delta_pitch = utils.clamp(delta_pitch, -89, 89)
                local abs_yaw = math.abs(delta_yaw)
                local pitch = 89
                local yaw_offset = -90
                local is_looking_down = delta_pitch < -45
                local is_looking_to_right = delta_yaw > 0
                local is_sidemove = cmd.sidemove > 0
                local is_forwardmove = cmd.forwardmove > 0
                if abs_yaw > 70 and abs_yaw < 135 then
                    if cmd.forwardmove ~= 0 or cmd.sidemove == 0 then
                        return
                    end
                    if not is_looking_to_right then
                        yaw_offset = -yaw_offset
                    end
                    if is_looking_to_right then
                        is_sidemove = not is_sidemove
                    end
                    cmd.in_back = is_sidemove and 1 or 0
                    cmd.in_forward = is_sidemove and 0 or 1
                    if is_looking_to_right then
                        is_sidemove = not is_sidemove
                    end
                    cmd.in_moveleft = is_sidemove and 1 or 0
                    cmd.in_moveright = is_sidemove and 0 or 1
                    cmd.pitch = pitch
                    cmd.yaw = utils.normalize(angle.y + yaw_offset, -180, 180)
                    return
                end
                if cmd.sidemove ~= 0 or cmd.forwardmove == 0 then
                    return
                end
                if not is_looking_to_right then
                    yaw_offset = -yaw_offset
                end
                if not is_looking_down then
                    is_forwardmove = not is_forwardmove
                end
                cmd.in_back = is_forwardmove and 0 or 1
                cmd.in_forward = is_forwardmove and 1 or 0
                if not is_looking_to_right then
                    is_forwardmove = not is_forwardmove
                end
                cmd.in_moveleft = is_forwardmove and 1 or 0
                cmd.in_moveright = is_forwardmove and 0 or 1
                cmd.pitch = pitch
                cmd.yaw = utils.normalize(angle.y + yaw_offset, -180, 180)
            end
            local function update_event_callbacks(value)
                utils.event_callback(
                    'setup_command',
                    on_setup_command,
                    value
                )
            end
            local callbacks do
                local function on_enabled(item)
                    update_event_callbacks(item:get())
                end
                ref.enabled:set_callback(
                    on_enabled, true
                )
            end
        end
        local console_filter do
            local ref = resource.main.miscellaneous.console_filter
            local filter_enable = cvar.con_filter_enable
            local filter_text = cvar.con_filter_text
            local original_enable, original_text = nil, nil
            local function restore_values()
                if original_enable == nil then return end
                filter_enable:set_int(original_enable)
                filter_text:set_string(original_text or '')
                original_enable, original_text = nil, nil
            end
            local function update_values()
                if original_enable == nil then
                    original_enable = filter_enable:get_int()
                    original_text = filter_text:get_string()
                end
                filter_enable:set_int(1)
                filter_text:set_string('[gamesense]')
            end
            ref.enabled:set_callback(function(item)
                if item:get() then update_values() else restore_values() end
            end, true)
            utils.event_callback('shutdown', restore_values)
            utils.event_callback('level_init', function()
                if ref.enabled:get() then update_values() end
            end)
        end
        local reveal_enemy_team_chat do
            local ref = resource.main.miscellaneous.reveal_enemy_team_chat
            local game_state_api = panorama.open().GameStateAPI
            local cl_mute_enemy_team = cvar.cl_mute_enemy_team
            local cl_mute_all_but_friends_and_party = cvar.cl_mute_all_but_friends_and_party
            local chat_data = { }
            local function on_player_say(e)
                local entindex = client.userid_to_entindex(e.userid)
                if not entity.is_enemy(entindex) then
                    return
                end
                local xuid = game_state_api.GetPlayerXuidStringFromEntIndex(entindex)
                if game_state_api.IsSelectedPlayerMuted(xuid) then
                    return
                end
                if cl_mute_enemy_team:get_int() == 1 then
                    return
                end
                if cl_mute_all_but_friends_and_party:get_int() == 1 then
                    return
                end
                client.delay_call(0.2, function()
                    if chat_data[entindex] ~= nil and math.abs(globals.realtime() - chat_data[entindex]) < 0.4 then
                        return
                    end
                    local player_resource = entity.get_player_resource()
                    local last_place_name = entity.get_prop(entindex, 'm_szLastPlaceName')
                    local player_name = entity.get_player_name(entindex)
                    local team_literal = entity.get_prop(player_resource, 'm_iTeam', entindex) == 2 and "T" or "CT"
                    local state_literal = entity.is_alive(entindex) and 'Loc' or 'Dead'
                    local text = string.format(
                        'Cstrike_Chat_%s_%s',
                        team_literal,
                        state_literal
                    )
                    local localized_text = localize(text, {
                        s1 = player_name,
                        s2 = e.text,
                        s3 = localize(last_place_name ~= "" and last_place_name or 'UI_Unknown')
                    })
                    chat.print_player(entindex, localized_text)
                end)
            end
            local function on_player_chat(e)
                if not entity.is_enemy(e.entity) then
                    return
                end
                chat_data[e.entity] = globals.realtime()
            end
            local callbacks do
                local function on_enabled(item)
                    local value = item:get()
                    utils.event_callback(
                        'player_say',
                        on_player_say,
                        value
                    )
                    utils.event_callback(
                        'player_chat',
                        on_player_chat,
                        value
                    )
                end
                ref.enabled:set_callback(
                    on_enabled, true
                )
            end
        end
    end
    local logging_system do
        local ref = resource.main.logging_system
        local PADDING_H = 5
        local PADDING_V = 5
        local HITGROUP = {
            [0]  = 'generic',
            [1]  = 'head',
            [2]  = 'chest',
            [3]  = 'stomach',
            [4]  = 'left arm',
            [5]  = 'right arm',
            [6]  = 'left leg',
            [7]  = 'right leg',
            [8]  = 'neck',
            [10] = 'gear'
        }
        local HURT_ACTS = {
            ['knife'] = 'Knifed',
            ['inferno'] = 'Burned',
            ['hegrenade'] = 'Naded'
        }
        local dev_queue = { }
        local log_queue = { }
        local card_queue = { }
        local glass_queue = { }
        local card_add, cards_think
        local glass_add, glass_think
        local aimbot_data = { }
        local preview_alpha = 0.0
        local ref_draw_console_output = ui.reference('Misc', 'Miscellaneous', 'Draw console output')
        local ref_log_misses_due_to_spread = ui.reference('Rage', 'Other', 'Log misses due to spread')
        local function wrap_color(text, hex)
            return string.format(
                '\a%s%s\aDEFAULT',
                hex, text
            )
        end
        local function create_log_data(text)
            local list, count = text_fmt.color(text)
            local emoji_res = resource.emoji
            local out = { }
            local total = 0
            for i = 1, #list do
                local data = list[i]
                local hex = data[2] or 'ffffffc8'
                local col = color(utils.from_hex(hex))
                data[2] = col
                local str = data[1]
                if emoji_res == nil or not emoji_res.has_emoji(str) then
                    total = total + 1
                    out[total] = data
                else
                    local pos = 1
                    while true do
                        local s, e, short = emoji_res.find(str, pos)
                        if s == nil then
                            if pos <= #str then
                                total = total + 1
                                out[total] = { str:sub(pos), col }
                            end
                            break
                        end
                        if s > pos then
                            total = total + 1
                            out[total] = { str:sub(pos, s - 1), col }
                        end
                        total = total + 1
                        out[total] = { short, col, true }
                        pos = e + 1
                    end
                end
            end
            return { list = out, count = total }
        end
        local function print_dev(text, kind)
            local should_add = (
                ref.output:get 'Events' and
                ref.events_font:get() == 'Modern'
            )
            if not should_add then
                return
            end
            local data = create_log_data(text)
            data.liferemaining = 8
            data.modern = false
            data.kind = kind
            table.insert(dev_queue, data)
            if #dev_queue > 6 then
                table.remove(dev_queue, 1)
            end
        end
        local function clear_developer_logs()
            for i = 1, #dev_queue do
                dev_queue[i] = nil
            end
        end
        local function clear_crosshair_logs()
            for i = 1, #log_queue do
                log_queue[i] = nil
            end
            for i = 1, #card_queue do
                card_queue[i] = nil
            end
            for i = 1, #glass_queue do
                glass_queue[i] = nil
            end
        end
        local function add_crosshair_log(text, kind, accent_hex)
            if not ref.output:get 'Under crosshair' then
                return
            end
            local crosshair_style = ref.crosshair_text_style:get()
            if crosshair_style == 'New' then
                card_add(text, kind, accent_hex)
                return
            end
            if crosshair_style == 'Glass' then
                glass_add(text, kind, accent_hex)
                return
            end
            local data = create_log_data(text)
            local duration = ref.duration:get() * 0.1
            data.alpha = 0.0
            data.liferemaining = duration
            data.kind = kind or 'event'
            data.modern = ref.crosshair_text_style:get() == 'New'
            if accent_hex ~= nil then
                data.accent = color(utils.from_hex(accent_hex))
            end
            table.insert(log_queue, 1, data)
            if #log_queue > 6 then
                table.remove(log_queue, #log_queue)
            end
        end
        resource.emoji_notify = function(text)
            pcall(function()
                add_crosshair_log(text, 'event')
                print_dev(text)
            end)
        end
        local function print_raw(text)
            if not ref.output:get 'Console' then
                return
            end
            local list, count = text_fmt.color(text)
            for i = 1, count do
                local data = list[i]
                local str = data[1]
                local hex = data[2]
                local col = color(utils.from_hex(hex or 'ffffffc8'))
                if i ~= count then
                    str = str .. '\0'
                end
                client.color_log(col.r, col.g, col.b, str)
            end
        end
        local function prefixf(str)
            local hex = software.get_color(true)
            return '\a'.. hex .. '[radiant] '..
                   '\aDEFAULT' .. str
        end
        local function colorf(fmt, repl)
            local count = 0
            local result = fmt:gsub('%${(.-)}', function(str)
                count = count + 1
                return string.format(
                    '\a%s%s\aDEFAULT', repl[count], str
                )
            end)
            return result
        end
        local function get_hitgroup(id)
            return HITGROUP[id] or '?'
        end
        local MODERN_ANGEL = 'a8d8ffff'
        local MODERN_WHITE = 'f1f4ffff'
        local MODERN_MUTED = '7f8799ff'
        local MODERN_SEPARATOR = '\a' .. MODERN_MUTED .. '  •  \aDEFAULT'
        local function emoji_seg_size(code)
            if resource.emoji ~= nil then
                return resource.emoji.icon_size(code, 11)
            end
            return 0, 11
        end
        local function emoji_seg_draw(code, x, y, alpha)
            if resource.emoji ~= nil then
                return resource.emoji.draw_icon(code, x, y, alpha, 11)
            end
            return x
        end
        local NL_WHITE = '\aFFFFFFFF'
        local NL_DIM = '\a898989FF'
        local NL_DOT = '\194\183'
        local function nl_lerp(from, to, t)
            return from + (to - from) * math.min(t, 1)
        end
        local function nl_color(name)
            return color(ref[name].color:get())
        end
        local function nl_gradient_word(word, from, to)
            local out = { }
            local count = 0
            for _ in word:gmatch('.[\128-\191]*') do
                count = count + 1
            end
            local index = 0
            for ch in word:gmatch('.[\128-\191]*') do
                index = index + 1
                local weight = count <= 1 and 0 or (index - 1) / (count - 1)
                out[#out + 1] = string.format(
                    '\a%02X%02X%02XFF%s',
                    math.floor(from[1] + (to[1] - from[1]) * weight + 0.5),
                    math.floor(from[2] + (to[2] - from[2]) * weight + 0.5),
                    math.floor(from[3] + (to[3] - from[3]) * weight + 0.5),
                    ch
                )
            end
            return table.concat(out)
        end
        local function nl_console(text)
            return '\aC0C0C0ff[ '
                .. nl_gradient_word('RADIANT', { 232, 244, 255 }, { 160, 210, 250 })
                .. '\aC0C0C0ff ]\aC7E4FFff \226\150\190 \aC0C0C0ff'
                .. text
        end
        local function nl_msg_hit(name, hitbox, damage, hc, bt, hex)
            local col = '\a' .. hex
            return NL_WHITE .. 'Hit '
                .. NL_WHITE .. tostring(name)
                .. NL_WHITE .. "'s "
                .. col .. tostring(hitbox)
                .. NL_WHITE .. ' for '
                .. col .. tostring(damage)
                .. NL_WHITE .. ' damage { hc: '
                .. col .. string.format('%d%%', hc)
                .. NL_DIM .. ' ' .. NL_DOT
                .. NL_WHITE .. ' bt: '
                .. col .. string.format('%dt', bt)
                .. NL_WHITE .. ' }'
        end
        local function nl_msg_miss(name, hitbox, reason, hc, bt, damage, hex)
            local col = '\a' .. hex
            return NL_WHITE .. 'Missed '
                .. NL_WHITE .. tostring(name)
                .. NL_WHITE .. "'s "
                .. col .. tostring(hitbox)
                .. NL_WHITE .. ' due to '
                .. col .. tostring(reason)
                .. NL_WHITE .. ' { hc: '
                .. col .. string.format('%d%%', hc)
                .. NL_DIM .. ' ' .. NL_DOT
                .. NL_WHITE .. ' bt: '
                .. col .. string.format('%dt', bt)
                .. NL_WHITE .. ' } { damage: '
                .. col .. tostring(damage)
                .. NL_DIM .. 'hp'
                .. NL_WHITE .. ' }'
        end
        local function nl_msg_hurt(act, name, damage, health, hex)
            local col = '\a' .. hex
            return col .. tostring(act)
                .. NL_WHITE .. ' '
                .. NL_WHITE .. tostring(name)
                .. NL_WHITE .. ' for '
                .. col .. tostring(damage)
                .. NL_WHITE .. ' damage { '
                .. col .. tostring(health)
                .. NL_DIM .. 'hp'
                .. NL_WHITE .. ' left }'
        end
        local function nl_msg_purchase(name, weapon, hex)
            local col = '\a' .. hex
            return NL_WHITE .. 'Purchase '
                .. NL_WHITE .. tostring(name)
                .. NL_WHITE .. ' bought '
                .. col .. tostring(weapon)
        end
        local function nl_msg_kill(name, weapon, headshot, hex)
            local col = '\a' .. hex
            return NL_WHITE .. 'Killed '
                .. col .. tostring(name)
                .. NL_WHITE .. ' with '
                .. col .. tostring(weapon)
                .. (headshot and (NL_WHITE .. ' ' .. col .. '(headshot)') or '')
        end
        local function nl_msg_evaded(name, dist_text, hex)
            local col = '\a' .. hex
            return NL_WHITE .. 'Evaded '
                .. NL_WHITE .. tostring(name)
                .. NL_WHITE .. "'s bullet { distance: "
                .. col .. tostring(dist_text)
                .. NL_WHITE .. ' }'
        end
        local function nl_msg_dormant_hit(name, hitbox, damage, health, hex)
            local col = '\a' .. hex
            return NL_WHITE .. 'Dormant hit '
                .. NL_WHITE .. tostring(name)
                .. NL_WHITE .. "'s "
                .. col .. tostring(hitbox)
                .. NL_WHITE .. ' for '
                .. col .. tostring(damage)
                .. NL_WHITE .. ' damage { '
                .. col .. tostring(health)
                .. NL_DIM .. 'hp'
                .. NL_WHITE .. ' left }'
        end
        local function nl_msg_dormant_miss(name, hitbox, accuracy_text, hex)
            local col = '\a' .. hex
            return NL_WHITE .. 'Dormant missed '
                .. NL_WHITE .. tostring(name)
                .. NL_WHITE .. "'s "
                .. col .. tostring(hitbox)
                .. NL_WHITE .. ' { accuracy: '
                .. col .. tostring(accuracy_text)
                .. NL_WHITE .. ' }'
        end
        local function minimal_name(name)
            local text = tostring(name or '?'):gsub('%c', '')
            local out, count = {}, 0
            for ch in text:gmatch('.[\128-\191]*') do
                count = count + 1
                if count > 24 then out[#out + 1] = '...'; break end
                out[#out + 1] = ch
            end
            return table.concat(out)
        end
        local function minimal_hit(name, hitbox, damage, hc, bt, hex)
            local accent = '\a' .. hex
            return '\aF1F4FFFFhit ' .. accent .. minimal_name(name)
                .. '\aA6ABBAFF / ' .. '\aF1F4FFFF' .. tostring(hitbox)
                .. '\aA6ABBAFF / ' .. accent .. '-' .. tostring(damage) .. ' hp'
                .. '\aA6ABBAFF  hc ' .. string.format('%d%%', hc or 0)
                .. ' / bt ' .. string.format('%dt', bt or 0)
        end
        local function minimal_miss(name, hitbox, reason, hc, bt, damage, hex)
            local accent = '\a' .. hex
            return '\aF1F4FFFFmiss ' .. accent .. minimal_name(name)
                .. '\aA6ABBAFF / ' .. '\aF1F4FFFF' .. tostring(hitbox)
                .. '\aA6ABBAFF / ' .. accent .. tostring(reason)
                .. '\aA6ABBAFF  hc ' .. string.format('%d%%', hc or 0)
                .. ' / bt ' .. string.format('%dt', bt or 0)
                .. ' / dmg ' .. tostring(damage or 0)
        end
        local CARD = {
            fade_time = 0.3,
            start_y = 8,
            max_width = 840,
            spacing = 7,
            max_stored = 24,
            padding_x = 0,
            padding_y = 2,
            slide_out = 5,
            speed = 6,
            pos_speed = 12
        }
        local card_preview_alpha = 0
        local function card_rounded_rect(x, y, w, h, radius, r, g, b, a)
            if radius < 1 or radius * 2 >= math.min(w, h) then
                renderer.rectangle(x, y, w, h, r, g, b, a)
                return
            end
            renderer.rectangle(x + radius, y, w - radius * 2, h, r, g, b, a)
            renderer.rectangle(x, y + radius, w, h - radius * 2, r, g, b, a)
            renderer.circle(x + radius, y + radius, r, g, b, a, radius, 0, 1)
            renderer.circle(x + w - radius, y + radius, r, g, b, a, radius, 0, 1)
            renderer.circle(x + radius, y + h - radius, r, g, b, a, radius, 0, 1)
            renderer.circle(x + w - radius, y + h - radius, r, g, b, a, radius, 0, 1)
        end
        local function card_rounded_outline(x, y, w, h, radius, r, g, b, a)
            if radius < 1 or radius * 2 >= math.min(w, h) then
                renderer.rectangle(x, y, w, 1, r, g, b, a)
                renderer.rectangle(x, y + h - 1, w, 1, r, g, b, a)
                renderer.rectangle(x, y, 1, h, r, g, b, a)
                renderer.rectangle(x + w - 1, y, 1, h, r, g, b, a)
                return
            end
            renderer.rectangle(x + radius, y, w - radius * 2, 1, r, g, b, a)
            renderer.rectangle(x + radius, y + h - 1, w - radius * 2, 1, r, g, b, a)
            renderer.rectangle(x, y + radius, 1, h - radius * 2, r, g, b, a)
            renderer.rectangle(x + w - 1, y + radius, 1, h - radius * 2, r, g, b, a)
            renderer.circle_outline(x + radius, y + radius, r, g, b, a, radius, 180, 0.25, 1)
            renderer.circle_outline(x + w - radius, y + radius, r, g, b, a, radius, 270, 0.25, 1)
            renderer.circle_outline(x + radius, y + h - radius, r, g, b, a, radius, 90, 0.25, 1)
            renderer.circle_outline(x + w - radius, y + h - radius, r, g, b, a, radius, 0, 0.25, 1)
        end
        local function card_draw(entry, screen_w, rounding)
            local alpha = math.max(0, math.min(1, entry.alpha))
            local drag_hx, drag_hy = drag_layout.offset('hitlogs')
            local text_x = math.floor((screen_w - entry.width) * 0.5 + 0.5) + drag_hx
            local text_y = math.floor(entry.y + entry.offset + 0.5) + drag_hy
            drag_layout.track('hitlogs', text_x, text_y, entry.width, entry.height or 14)
            for j = 1, entry.count do
                local segment = entry.list[j]
                local col = segment[2]
                if segment[3] ~= nil then
                else
                    renderer.text(text_x, text_y,
                        col.r, col.g, col.b, math.floor(col.a * alpha + 0.5),
                        '', 0, segment[1])
                end
                text_x = text_x + (entry.widths[j] or 0)
            end
        end
        card_add = function(text, kind, accent_hex)
            local data = create_log_data(text)
            local accent = accent_hex ~= nil
                and color(utils.from_hex(accent_hex))
                or color(127, 161, 227, 255)
            local live = 0
            for i = 1, #card_queue do
                if not card_queue[i].removing then
                    live = live + 1
                end
            end
            local limit = math.max(1, ref.card_limit:get())
            while live >= limit do
                local retired = false
                for i = 1, #card_queue do
                    if not card_queue[i].removing then
                        card_queue[i].removing = true
                        live = live - 1
                        retired = true
                        break
                    end
                end
                if not retired then
                    break
                end
            end
            table.insert(card_queue, {
                list = data.list,
                count = data.count,
                widths = { },
                kind = kind or 'event',
                accent = accent,
                time = globals.curtime(),
                duration = ref.duration:get() * 0.1 + CARD.fade_time,
                removing = false,
                alpha = 0,
                offset = 0,
                target_y = nil,
                measured = false,
                text_width = 0,
                width = 0,
                height = 0,
                y = 0
            })
            while #card_queue > CARD.max_stored do
                table.remove(card_queue, 1)
            end
        end
        local function card_preview_draw(text, kind, accent, alpha_value, base_y, screen_w, rounding, index)
            local data = create_log_data(text)
            local width = 0
            local height = 0
            local widths = { }
            for j = 1, data.count do
                local w, h
                if data.list[j][3] ~= nil then
                    w, h = 0, 0
                else
                    w, h = renderer.measure_text('', data.list[j][1])
                end
                widths[j] = w
                width = width + w
                height = math.max(height, h)
            end
            local entry_height = height + CARD.padding_y * 2
            card_draw({
                list = data.list,
                count = data.count,
                widths = widths,
                width = width + CARD.padding_x * 2,
                height = entry_height,
                kind = kind,
                accent = accent,
                alpha = alpha_value,
                y = base_y + index * (entry_height + CARD.spacing),
                offset = 0
            }, screen_w, rounding)
        end
        cards_think = function()
            local frametime = globals.frametime()
            local curtime = globals.curtime()
            local screen_w, screen_h = client.screen_size()
            local base_y = math.floor(utils.lerp(
                screen_h * 0.5 + 50,
                screen_h - 200,
                ref.offset_y:get() * 0.01
            ))
            drag_layout.begin_frame('hitlogs')
            local limit = math.max(1, ref.card_limit:get())
            local rounding = ref.card_rounding:get()
            local max_visible = math.min(6, limit)
            local live = 0
            for i = 1, #card_queue do
                if not card_queue[i].removing then
                    live = live + 1
                end
            end
            while live > limit do
                local retired = false
                for i = 1, #card_queue do
                    if not card_queue[i].removing then
                        card_queue[i].removing = true
                        live = live - 1
                        retired = true
                        break
                    end
                end
                if not retired then
                    break
                end
            end
            local stack_y = base_y
            local shown = 0
            for i = #card_queue, 1, -1 do
                local entry = card_queue[i]
                if not entry.measured then
                    local width = 0
                    local height = 0
                    for j = 1, entry.count do
                        local w, h
                        if entry.list[j][3] ~= nil then
                            w, h = 0, 0
                        else
                            w, h = renderer.measure_text('', entry.list[j][1])
                        end
                        entry.widths[j] = w
                        width = width + w
                        height = math.max(height, h)
                    end
                    entry.text_width = width
                    entry.width = width + CARD.padding_x * 2
                    entry.height = height + CARD.padding_y * 2
                    entry.y = base_y + CARD.start_y
                    entry.measured = true
                end
                if not entry.removing then
                    if entry.duration - CARD.fade_time < curtime - entry.time or shown >= max_visible then
                        entry.removing = true
                    else
                        entry.target_y = stack_y
                        stack_y = stack_y + entry.height + CARD.spacing
                        shown = shown + 1
                    end
                end
                if entry.removing then
                    entry.offset = nl_lerp(entry.offset, CARD.slide_out, frametime * CARD.speed * 2)
                    entry.alpha = nl_lerp(entry.alpha, 0, frametime * CARD.speed * 3)
                else
                    entry.alpha = nl_lerp(entry.alpha, 1, frametime * CARD.speed * 3)
                    if entry.target_y ~= nil then
                        entry.y = nl_lerp(entry.y, entry.target_y, frametime * CARD.pos_speed)
                    end
                end
                if entry.alpha < 0.01 and entry.removing then
                    table.remove(card_queue, i)
                elseif entry.alpha > 0.01 then
                    card_draw(entry, screen_w, rounding)
                end
            end
            local should_preview = #card_queue == 0 and ui.is_menu_open()
            card_preview_alpha = motion.interp(card_preview_alpha, should_preview and 1 or 0, 0.05)
            if card_preview_alpha > 0.01 then
                local demo_user = script.user or 'gamesense'
                card_preview_draw(
                    minimal_hit(demo_user, 'head', '100', 87, 2, nl_color('Hit'):to_hex()),
                    'hit_head',
                    nl_color('Hit'),
                    card_preview_alpha,
                    base_y, screen_w, rounding, 0
                )
                card_preview_draw(
                    minimal_miss(demo_user, 'stomach', 'spread', 74, 2, 93, nl_color('Miss'):to_hex()),
                    'miss',
                    nl_color('Miss'),
                    card_preview_alpha,
                    base_y, screen_w, rounding, 1
                )
            end
        end
        local GLASS = {
            height = 30,
            pad = 14,
            spacing = 6,
            slide = 24,
            speed = 6,
            pos_speed = 10,
            max_stored = 24
        }
        local glass_preview_alpha = 0
        local function glass_measure(entry)
            local text_width = 0
            local text_height = 0
            entry.widths = { }
            for j = 1, entry.count do
                local w, h
                if entry.list[j][3] ~= nil then
                    w, h = 0, 0
                else
                    w, h = renderer.measure_text('b', entry.list[j][1])
                end
                entry.widths[j] = w
                text_width = text_width + w
                text_height = math.max(text_height, h or 0)
            end
            entry.text_width = text_width
            entry.text_height = text_height
        end
        local function glass_draw_card(entry, x_center, y, alpha_value)
            if alpha_value <= 0.01 then
                return
            end
            if not entry.measured then
                glass_measure(entry)
                entry.measured = true
            end
            local a = math.floor(255 * alpha_value + 0.5)
            local w = GLASS.pad * 2 + entry.text_width
            local h = GLASS.height
            local x = math.floor(x_center - w * 0.5 + 0.5)
            drag_layout.track('hitlogs', x, y, w, h)
            local radius = math.min(ref.card_rounding:get(), math.floor(h * 0.5))
            if renderer.blur ~= nil then
                pcall(renderer.blur, x, y, w, h, a, radius)
            end
            card_rounded_rect(x, y, w, h, radius, 9, 10, 13, math.floor(a * 0.78))
            local tx = x + GLASS.pad
            local ty = math.floor(y + (h - (entry.text_height or 12)) * 0.5 + 0.5)
            for j = 1, entry.count do
                local seg = entry.list[j]
                if seg[3] == nil then
                    local col = seg[2]
                    renderer.text(
                        tx, ty,
                        col.r, col.g, col.b, math.floor(col.a * alpha_value + 0.5),
                        'b', 0, seg[1]
                    )
                end
                tx = tx + (entry.widths[j] or 0)
            end
        end
        glass_add = function(text, kind, accent_hex)
            local data = create_log_data(text)
            local accent = accent_hex ~= nil
                and color(utils.from_hex(accent_hex))
                or color(127, 161, 227, 255)
            local live = 0
            for i = 1, #glass_queue do
                if not glass_queue[i].removing then
                    live = live + 1
                end
            end
            local limit = math.max(1, ref.card_limit:get())
            while live >= limit do
                local retired = false
                for i = 1, #glass_queue do
                    if not glass_queue[i].removing then
                        glass_queue[i].removing = true
                        live = live - 1
                        retired = true
                        break
                    end
                end
                if not retired then
                    break
                end
            end
            local entry = {
                list = data.list,
                count = data.count,
                kind = kind or 'event',
                accent = accent,
                time = globals.curtime(),
                duration = ref.duration:get() * 0.1,
                removing = false,
                alpha = 0,
                slide = 1,
                measured = false
            }
            table.insert(glass_queue, entry)
            while #glass_queue > GLASS.max_stored do
                table.remove(glass_queue, 1)
            end
        end
        glass_think = function()
            local frametime = globals.frametime()
            local curtime = globals.curtime()
            local screen_w, screen_h = client.screen_size()
            local base_y = math.floor(utils.lerp(
                screen_h * 0.5 + 50,
                screen_h - 200,
                ref.offset_y:get() * 0.01
            ))
            local limit = math.max(1, ref.card_limit:get())
            local live = 0
            for i = 1, #glass_queue do
                if not glass_queue[i].removing then
                    live = live + 1
                end
            end
            while live > limit do
                local retired = false
                for i = 1, #glass_queue do
                    if not glass_queue[i].removing then
                        glass_queue[i].removing = true
                        live = live - 1
                        retired = true
                        break
                    end
                end
                if not retired then
                    break
                end
            end
            local drag_hx, drag_hy = drag_layout.offset('hitlogs')
            drag_layout.begin_frame('hitlogs')
            local stack_y = base_y + 8 + drag_hy
            local shown = 0
            for i = #glass_queue, 1, -1 do
                local entry = glass_queue[i]
                if not entry.removing then
                    if curtime - entry.time > entry.duration or shown >= limit then
                        entry.removing = true
                    else
                        shown = shown + 1
                    end
                end
                if entry.removing then
                    entry.alpha = nl_lerp(entry.alpha, 0, frametime * GLASS.speed * 3)
                    entry.slide = nl_lerp(entry.slide, 1, frametime * GLASS.speed)
                else
                    entry.alpha = nl_lerp(entry.alpha, 1, frametime * GLASS.speed * 3)
                    entry.slide = nl_lerp(entry.slide, 0, frametime * GLASS.pos_speed)
                end
                if entry.alpha < 0.01 and entry.removing then
                    table.remove(glass_queue, i)
                else
                    local direction = i % 2 == 0 and 1 or -1
                    local x_center = screen_w * 0.5 + entry.slide * GLASS.slide * direction + drag_hx
                    glass_draw_card(entry, x_center, stack_y, entry.alpha)
                    stack_y = stack_y + GLASS.height + GLASS.spacing
                end
            end
            local should_preview = #glass_queue == 0 and ui.is_menu_open()
            glass_preview_alpha = motion.interp(glass_preview_alpha, should_preview and 1 or 0, 0.05)
            if glass_preview_alpha > 0.01 then
                local demo_user = script.user or 'gamesense'
                local preview_specs = {
                    {
                        text = minimal_hit(demo_user, 'head', '100', 87, 2, nl_color('Hit'):to_hex()),
                        kind = 'hit_head',
                        accent = nl_color('Hit')
                    },
                    {
                        text = minimal_miss(demo_user, 'stomach', 'spread', 74, 2, 93, nl_color('Miss'):to_hex()),
                        kind = 'miss',
                        accent = nl_color('Miss')
                    }
                }
                local preview_y = base_y + 8 + drag_hy
                for i = 1, #preview_specs do
                    local spec = preview_specs[i]
                    local data = create_log_data(spec.text)
                    local entry = {
                        list = data.list,
                        count = data.count,
                        kind = spec.kind,
                        accent = spec.accent
                    }
                    glass_measure(entry)
                    glass_draw_card(entry, screen_w * 0.5 + drag_hx, preview_y, glass_preview_alpha)
                    preview_y = preview_y + GLASS.height + GLASS.spacing
                end
            end
        end
        local function modern_prefix(kind, event_hex)
            kind = string.upper(tostring(kind or 'EVENT'))
            return '\a' .. MODERN_ANGEL .. 'RADIANT'
                .. '\a' .. MODERN_MUTED .. '  |  '
                .. '\a' .. (event_hex or MODERN_WHITE)
                .. kind .. '\aDEFAULT  '
        end
        local function modern_pair(label, value, value_hex)
            return '\a' .. MODERN_MUTED .. string.upper(tostring(label)) .. ' '
                .. '\a' .. (value_hex or MODERN_WHITE) .. tostring(value)
                .. '\aDEFAULT'
        end
        local function modern_join(...)
            local values = { ... }
            return table.concat(values, MODERN_SEPARATOR)
        end
        _G.radiant_log = _G.radiant_log or {}
        function _G.radiant_log.dormant_hit(e)
            if not ref.enabled:get() then
                return
            end
            local console_style = ref.console_text_style:get()
            local crosshair_style = ref.crosshair_text_style:get()
            local name = entity.get_player_name(e.userid)
            local damage = e.dmg_health or e.damage or 0
            local health = e.health or 0
            local hitgroup = e.hitgroup or 0
            local default_hex = software.get_color(true)
            local default_text = string.format(
                'Dormant hit %s in the %s for %s damage (%s health remaining)',
                wrap_color(name, default_hex),
                wrap_color(get_hitgroup(hitgroup), default_hex),
                wrap_color(damage, default_hex),
                wrap_color(health, default_hex)
            )
            local hit_hex = nl_color('Hit'):to_hex()
            local modern_text = nl_msg_dormant_hit(name, get_hitgroup(hitgroup), damage, health, hit_hex)
            if console_style == 'Default' then
                print_raw(prefixf(default_text))
                print_dev(default_text, 'hit')
            else
                print_raw(nl_console(modern_text))
                print_dev(modern_text, 'hit')
            end
            if crosshair_style == 'Default' then
                add_crosshair_log(default_text, 'hit')
            else
                add_crosshair_log(modern_text, 'hit', hit_hex)
            end
        end
        function _G.radiant_log.dormant_miss(e)
            if not ref.enabled:get() then
                return
            end
            local console_style = ref.console_text_style:get()
            local crosshair_style = ref.crosshair_text_style:get()
            local name = entity.get_player_name(e.userid)
            local hitbox = e.aim_hitbox or '?'
            local accuracy = e.accuracy or 0
            local accuracy_value = type(accuracy) == 'number' and accuracy or 0
            if accuracy_value <= 1 then
                accuracy_value = accuracy_value * 100
            end
            local accuracy_text = tostring(math.floor(accuracy_value + 0.5)) .. '%'
            local default_hex = software.get_color(true)
            local default_text = string.format(
                'Dormant missed %s ~ group: %s ~ accuracy: %s',
                wrap_color(name, default_hex),
                wrap_color(hitbox, default_hex),
                wrap_color(accuracy_text, default_hex)
            )
            local miss_hex = nl_color('Miss'):to_hex()
            local modern_text = nl_msg_dormant_miss(name, hitbox, accuracy_text, miss_hex)
            if console_style == 'Default' then
                print_raw(prefixf(default_text))
                print_dev(default_text, 'miss')
            else
                print_raw(nl_console(modern_text))
                print_dev(modern_text, 'miss')
            end
            if crosshair_style == 'Default' then
                add_crosshair_log(default_text, 'miss')
            else
                add_crosshair_log(modern_text, 'miss', miss_hex)
            end
        end
                local function draw_shadow(x, y, w, h, alpha)
            local center = math.floor(0.5 + w * 0.5)
            local col_begin  = color(0, 0, 0, 0)
            local col_finish = color(0, 0, 0, 100 * alpha)
            renderer.gradient(
                x, y, center, h,
                col_begin.r, col_begin.g, col_begin.b, col_begin.a,
                col_finish.r, col_finish.g, col_finish.b, col_finish.a,
                true
            )
            renderer.gradient(
                x + center, y, center, h,
                col_finish.r, col_finish.g, col_finish.b, col_finish.a,
                col_begin.r, col_begin.g, col_begin.b, col_begin.a,
                true
            )
        end
        local function draw_outline(x, y, w, h, alpha)
            local thickness = 1
            local center = math.floor(0.5 + w * 0.5)
            local col_center = color(0, 0, 0, 50 * alpha)
            local col_edge   = color(0, 0, 0, 0)
            renderer.gradient(
                x, y, center, thickness,
                col_edge.r, col_edge.g, col_edge.b, col_edge.a,
                col_center.r, col_center.g, col_center.b, col_center.a,
                true
            )
            renderer.gradient(
                x + center, y, center, thickness,
                col_center.r, col_center.g, col_center.b, col_center.a,
                col_edge.r, col_edge.g, col_edge.b, col_edge.a,
                true
            )
            renderer.gradient(
                x, y + h - thickness, center, thickness,
                col_edge.r, col_edge.g, col_edge.b, col_edge.a,
                col_center.r, col_center.g, col_center.b, col_center.a,
                true
            )
            renderer.gradient(
                x + center, y + h - thickness, center, thickness,
                col_center.r, col_center.g, col_center.b, col_center.a,
                col_edge.r, col_edge.g, col_edge.b, col_edge.a,
                true
            )
        end
        local function update_developer_logs()
            local dt = globals.frametime()
            for i = #dev_queue, 1, -1 do
                local data = dev_queue[i]
                data.liferemaining = data.liferemaining - dt
                if data.liferemaining <= 0 then
                    table.remove(dev_queue, i)
                end
            end
        end
        local function draw_developer_logs()
            local x = 8
            local y = 5
            local surface_font_tall = surface.text_tall(63) + 1
            for i = 1, #dev_queue do
                local data = dev_queue[i]
                local alpha = 1.0
                local timeleft = data.liferemaining
                if timeleft < 0.5 then
                    local f = utils.clamp(timeleft, 0.0, 0.5) / 0.5
                    if i == 1 and f < 0.2 then
                        y = y - surface_font_tall * (1.0 - f / 0.2)
                    end
                    alpha = f
                end
                if data.modern then
                    local flags = '-'
                    local width_arr = { }
                    local width = 0
                    local height = 0
                    for j = 1, data.count do
                        local buffer = data.list[j]
                        local measure
                        if buffer[3] ~= nil then
                            measure = vector(emoji_seg_size(buffer[1]))
                        else
                            measure = vector(renderer.measure_text(flags, buffer[1]))
                        end
                        width_arr[j] = measure
                        width = width + measure.x
                        height = math.max(height, measure.y)
                    end
                    local box_w = width + 16
                    local box_h = math.max(19, height + 7)
                    renderer.gradient(
                        x, y, box_w, box_h,
                        8, 10, 17, 225 * alpha,
                        18, 14, 30, 210 * alpha,
                        true
                    )
                    renderer.rectangle(x, y, 2, box_h, 127, 161, 227, 230 * alpha)
                    renderer.gradient(
                        x + 2, y, box_w - 2, 1,
                        127, 161, 227, 220 * alpha,
                        58, 171, 218, 215 * alpha,
                        true
                    )
                    local text_x = x + 8
                    local text_y = y + math.floor((box_h - height) * 0.5)
                    for j = 1, data.count do
                        local buffer = data.list[j]
                        local col = buffer[2]
                        if buffer[3] ~= nil then
                            emoji_seg_draw(buffer[1], text_x, text_y, col.a * alpha)
                        else
                            renderer.text(
                                text_x, text_y,
                                col.r, col.g, col.b, col.a * alpha,
                                flags, nil, buffer[1]
                            )
                        end
                        text_x = text_x + width_arr[j].x
                    end
                    y = y + box_h + 3
                else
                    local text_x = x
                    local max_width = 0
                    local width_arr = { }
                    for j = 1, data.count do
                        local buffer = data.list[j]
                        local text_size
                        if buffer[3] ~= nil then
                            text_size = vector(emoji_seg_size(buffer[1]))
                        else
                            text_size = vector(surface.measure_text(63, buffer[1]))
                        end
                        width_arr[j] = text_size
                        max_width = max_width + text_size.x
                    end
                    local half_width = math.floor(0.5 * max_width)
                    surface.fade(x, y, half_width, surface_font_tall, 0, 0, 0, 0, 0, 0, 0, 50 * alpha, true)
                    surface.fade(x + half_width, y, half_width, surface_font_tall, 0, 0, 0, 50 * alpha, 0, 0, 0, 0, true)
                    for j = 1, data.count do
                        local buffer = data.list[j]
                        local col = buffer[2]
                        if buffer[3] ~= nil then
                            emoji_seg_draw(buffer[1], text_x, y, col.a * alpha)
                        else
                            surface.text(63, text_x, y, col.r, col.g, col.b, col.a * alpha, buffer[1])
                        end
                        text_x = text_x + width_arr[j].x
                    end
                    y = y + surface_font_tall
                end
            end
        end
        local function update_crosshair_logs()
            local dt = globals.frametime()
            for i = #log_queue, 1, -1 do
                local data = log_queue[i]
                data.liferemaining = data.liferemaining - dt
                if data.liferemaining > 0 then
                    data.alpha = motion.interp(
                        data.alpha, 1, 0.05
                    )
                    goto continue
                end
                data.alpha = motion.interp(
                    data.alpha, 0, 0.05
                )
                if data.alpha <= 0.0 then
                    table.remove(log_queue, i)
                end
                ::continue::
            end
        end
        local function draw_crosshair_logs()
            local current_style = ref.crosshair_text_style:get()
            local screen_size = vector(client.screen_size())
            local drag_hx, drag_hy = drag_layout.offset('hitlogs')
            drag_layout.begin_frame('hitlogs')
            local position = vector(
                screen_size.x * 0.5 + drag_hx,
                utils.lerp(
                    screen_size.y * 0.5 + 50,
                    screen_size.y - 200,
                    ref.offset_y:get() * 0.01
                ) + drag_hy
            )
            local queue_list = { unpack(log_queue) }
            local should_preview = next(queue_list) == nil and ui.is_menu_open()
            preview_alpha = motion.interp(preview_alpha, should_preview, 0.05)
            if preview_alpha > 0.01 then
                local preview_logs = { }
                if current_style == 'Default' then
                    local hex = software.get_color(true)
                    preview_logs[1] = {
                        text = string.format(
                            'Hit %s in the %s for %s damage (%s health remaining)',
                            wrap_color(script.user, hex),
                            wrap_color('stomach', hex),
                            wrap_color('93', hex),
                            wrap_color('7', hex)
                        ),
                        kind = 'hit'
                    }
                    preview_logs[2] = {
                        text = string.format('Missed shot due to %s', wrap_color('spread', hex)),
                        kind = 'miss'
                    }
                end
                for i = 1, #preview_logs do
                    local preview = preview_logs[i]
                    local data = create_log_data(preview.text)
                    data.alpha = preview_alpha
                    data.liferemaining = 0.0
                    data.kind = preview.kind
                    data.modern = current_style == 'New'
                    data.accent = preview.accent ~= nil
                        and color(utils.from_hex(preview.accent))
                        or nil
                    queue_list[#queue_list + 1] = data
                end
            end
            for i = 1, #queue_list do
                local data = queue_list[i]
                local alpha = data.alpha
                local modern = data.modern == true
                local flags = modern and '-' or ''
                local size_arr = { }
                local text_size = vector()
                for j = 1, data.count do
                    local buffer = data.list[j]
                    local measure
                    if buffer[3] ~= nil then
                        measure = vector(emoji_seg_size(buffer[1]))
                    else
                        measure = vector(renderer.measure_text(flags, buffer[1]))
                    end
                    size_arr[j] = measure
                    text_size.x = text_size.x + measure.x
                    text_size.y = math.max(text_size.y, measure.y)
                end
                local padding_h = modern and 9 or PADDING_H
                local padding_v = modern and 5 or PADDING_V
                local box_size = text_size + vector(padding_h * 2, padding_v * 2)
                local height = box_size.y + (modern and 4 or 3)
                local rect_pos = position:clone()
                rect_pos.x = rect_pos.x - box_size.x * 0.5
                drag_layout.track(
                    'hitlogs', rect_pos.x, rect_pos.y, box_size.x, box_size.y
                )
                if modern then
                    local direction = i % 2 == 0 and 1 or -1
                    rect_pos.x = rect_pos.x + (1 - alpha) * 14 * direction
                    local accent = data.accent or color(127, 161, 227, 255)
                    renderer.gradient(
                        rect_pos.x, rect_pos.y,
                        box_size.x, box_size.y,
                        8, 10, 17, 225 * alpha,
                        18, 14, 30, 215 * alpha,
                        true
                    )
                    renderer.rectangle(
                        rect_pos.x, rect_pos.y,
                        2, box_size.y,
                        accent.r, accent.g, accent.b, 235 * alpha
                    )
                    renderer.gradient(
                        rect_pos.x + 2, rect_pos.y,
                        box_size.x - 2, 1,
                        127, 161, 227, 230 * alpha,
                        58, 171, 218, 225 * alpha,
                        true
                    )
                    renderer.rectangle(
                        rect_pos.x, rect_pos.y + box_size.y - 1,
                        box_size.x, 1,
                        0, 0, 0, 130 * alpha
                    )
                else
                    local radius = math.min(10, math.floor(box_size.y * 0.4))
                    card_rounded_rect(rect_pos.x - 3, rect_pos.y - 3, box_size.x + 6, box_size.y + 6, radius + 3, 0, 0, 0, math.floor(30 * alpha + 0.5))
                    card_rounded_rect(rect_pos.x - 2, rect_pos.y - 2, box_size.x + 4, box_size.y + 4, radius + 2, 0, 0, 0, math.floor(45 * alpha + 0.5))
                    card_rounded_rect(rect_pos.x, rect_pos.y, box_size.x, box_size.y, radius, 8, 10, 17, math.floor(220 * alpha + 0.5))
                    card_rounded_outline(rect_pos.x, rect_pos.y, box_size.x, box_size.y, radius, 0, 0, 0, math.floor(140 * alpha + 0.5))
                end
                local text_pos = vector(
                    rect_pos.x + padding_h,
                    rect_pos.y + padding_v
                )
                for j = 1, data.count do
                    local buffer = data.list[j]
                    local text = buffer[1]
                    local col = buffer[2]
                    if buffer[3] ~= nil then
                        emoji_seg_draw(buffer[1], text_pos.x, text_pos.y, col.a * alpha)
                    else
                        renderer.text(
                            text_pos.x, text_pos.y,
                            col.r, col.g, col.b, col.a * alpha,
                            flags, nil, text
                        )
                    end
                    text_pos.x = text_pos.x + size_arr[j].x
                end
                position.y = position.y + height * alpha
            end
        end
        local function on_paint_developer_logs()
            update_developer_logs()
            draw_developer_logs()
        end
        local function on_paint_crosshair_logs()
            local current_style = ref.crosshair_text_style:get()
            if current_style == 'New' then
                cards_think()
                return
            end
            if current_style == 'Glass' then
                glass_think()
                return
            end
            update_crosshair_logs()
            draw_crosshair_logs()
        end
        local function on_aim_fire(e)
            local me = entity.get_local_player()
            if me == nil then
                return
            end
            local history = globals.tickcount() - e.tick
            local server_tick = globals.servertickcount()
            aimbot_data[e.id] = {
                original = e,
                history = history,
                server_tick = server_tick
            }
        end
        local function on_aim_hit(e)
            local target = e.target
            if target == nil then
                return
            end
            local aim_data = aimbot_data[e.id]
            if aim_data == nil then
                return
            end
            local console_style = ref.console_text_style:get()
            local crosshair_style = ref.crosshair_text_style:get()
            local elapsed = math.max(globals.servertickcount() - aim_data.server_tick - 1, 0)
            local health = entity.get_prop(target, 'm_iHealth')
            local target_name = entity.get_player_name(target)
            local damage = e.damage or 0
            local hitgroup = e.hitgroup
            local wanted_damage = aim_data.original.damage
            local wanted_hitgroup = aim_data.original.hitgroup
            local backtrack = aim_data.history or 0
            local hit_chance = aim_data.original.hitchance or aim_data.original.hit_chance or 0
            local gamesense_text do
                local hex = software.get_color(true)
                gamesense_text = string.format(
                    'Hit %s in the %s for %s damage (%s health remaining)',
                    wrap_color(target_name, hex),
                    wrap_color(get_hitgroup(e.hitgroup), hex),
                    wrap_color(damage, hex),
                    wrap_color(health, hex)
                )
            end
            local radiant_text do
                local hit_hex = nl_color('Hit'):to_hex()
                local actual_group = get_hitgroup(hitgroup)
                local expected_group = get_hitgroup(wanted_hitgroup)
                local group_text = actual_group
                local damage_text = tostring(damage)
                if wanted_hitgroup ~= nil and hitgroup ~= wanted_hitgroup then
                    group_text = string.format('%s/%s', actual_group, expected_group)
                end
                if wanted_damage ~= nil and damage ~= wanted_damage then
                    damage_text = string.format('%d/%d', damage, wanted_damage)
                end
                local base = nl_msg_hit(target_name, group_text, damage_text, hit_chance, backtrack, hit_hex)
                radiant_text = {
                    log = minimal_hit(target_name, group_text, damage_text, hit_chance, backtrack, hit_hex),
                    dev = base,
                    raw = base,
                    accent = hit_hex
                }
            end
            local log_kind = get_hitgroup(hitgroup) == 'head' and 'hit_head' or 'hit'
            if console_style == 'Default' then
                print_raw(prefixf(gamesense_text))
                print_dev(gamesense_text, log_kind)
            elseif console_style == 'New' then
                print_raw(nl_console(radiant_text.raw))
                print_dev(radiant_text.dev, log_kind)
            end
            if crosshair_style == 'Default' then
                add_crosshair_log(gamesense_text, log_kind)
            else
                add_crosshair_log(radiant_text.log, log_kind, radiant_text.accent)
            end
        end
        local function on_aim_miss(e)
            local me = entity.get_local_player()
            if me == nil then
                return
            end
            local target = e.target
            if target == nil then
                return
            end
            local aim_data = aimbot_data[e.id]
            if aim_data == nil then
                return
            end
            local reason = e.reason
            local target_name = entity.get_player_name(target)
            local wanted_hitgroup = aim_data.original.hitgroup
            local backtrack = aim_data.history or 0
            local hit_chance = aim_data.original.hitchance or aim_data.original.hit_chance or 0
            if reason == '?' then
                reason = 'resolver'
            end
            local console_style = ref.console_text_style:get()
            local crosshair_style = ref.crosshair_text_style:get()
            local gamesense_text = string.format(
                'Missed shot due to %s', reason
            )
            local radiant_text do
                local miss_hex = nl_color('Miss'):to_hex()
                local base = nl_msg_miss(
                    target_name,
                    get_hitgroup(wanted_hitgroup),
                    reason,
                    hit_chance,
                    backtrack,
                    aim_data.original.damage or 0,
                    miss_hex
                )
                radiant_text = {
                    log = minimal_miss(target_name, get_hitgroup(wanted_hitgroup), reason,
                        hit_chance, backtrack, aim_data.original.damage or 0, miss_hex),
                    dev = base,
                    raw = base,
                    accent = miss_hex
                }
            end
            if console_style == 'Default' then
                print_raw(prefixf(gamesense_text))
                print_dev(gamesense_text, 'miss')
            elseif console_style == 'New' then
                print_raw(nl_console(radiant_text.raw))
                print_dev(radiant_text.dev, 'miss')
            end
            if crosshair_style == 'Default' then
                add_crosshair_log(gamesense_text, 'miss')
            else
                add_crosshair_log(radiant_text.log, 'miss', radiant_text.accent)
            end
        end
        local function on_player_hurt(e)
            local me = entity.get_local_player()
            local userid = client.userid_to_entindex(e.userid)
            local attacker = client.userid_to_entindex(e.attacker)
            if me == userid or me ~= attacker then
                return
            end
            local act = HURT_ACTS[e.weapon]
            if act == nil then
                return
            end
            local name = entity.get_player_name(userid)
            local health = e.health or 0
            local damage = e.dmg_health or 0
            local console_style = ref.console_text_style:get()
            local crosshair_style = ref.crosshair_text_style:get()
            local gamesense_text do
                local hex = software.get_color(true)
                gamesense_text = string.format(
                    '%s %s for %s damage',
                    act,
                    wrap_color(name, hex),
                    wrap_color(damage, hex)
                )
            end
            local radiant_text do
                local event_hex = nl_color('Event'):to_hex()
                local base = nl_msg_hurt(string.lower(act), name, damage, health, event_hex)
                radiant_text = {
                    log = base,
                    dev = base,
                    raw = base,
                    accent = event_hex
                }
            end
            if console_style == 'Default' then
                print_raw(prefixf(gamesense_text))
                print_dev(gamesense_text, 'hurt')
            elseif console_style == 'New' then
                print_raw(nl_console(radiant_text.raw))
                print_dev(radiant_text.dev, 'hurt')
            end
            if crosshair_style == 'Default' then
                add_crosshair_log(gamesense_text, 'hurt')
            else
                add_crosshair_log(radiant_text.log, 'hurt', radiant_text.accent)
            end
        end
        local function on_item_purchase(e)
            local userid = client.userid_to_entindex(e.userid)
            if userid == nil or not entity.is_enemy(userid) then
                return
            end
            local weapon = e.weapon
            if weapon == 'weapon_unknown' then
                return
            end
            weapon = weapon:gsub('^weapon_', ''):gsub('^item_', '')
            local name = entity.get_player_name(userid)
            local console_style = ref.console_text_style:get()
            local crosshair_style = ref.crosshair_text_style:get()
            local gamesense_text do
                local hex = software.get_color(true)
                gamesense_text = string.format(
                    '%s bought %s',
                    wrap_color(name, hex),
                    wrap_color(weapon, hex)
                )
            end
            local radiant_text do
                local event_hex = nl_color('Event'):to_hex()
                local base = nl_msg_purchase(name, weapon, event_hex)
                radiant_text = {
                    log = base,
                    dev = base,
                    raw = base,
                    accent = event_hex
                }
            end
            if console_style == 'Default' then
                print_raw(prefixf(gamesense_text))
                print_dev(gamesense_text, 'purchase')
            elseif console_style == 'New' then
                print_raw(nl_console(radiant_text.raw))
                print_dev(radiant_text.dev, 'purchase')
            end
            if crosshair_style == 'Default' then
                add_crosshair_log(gamesense_text, 'purchase')
            else
                add_crosshair_log(radiant_text.log, 'purchase', radiant_text.accent)
            end
        end
        local last_self_hurt = -math.huge
        local last_self_hurt_tick = -1
        local evaded_cooldown = { }
        local function on_evaded_hurt(e)
            local me = entity.get_local_player()
            if me == nil then
                return
            end
            if client.userid_to_entindex(e.userid) == me then
                last_self_hurt = globals.realtime()
                last_self_hurt_tick = globals.tickcount()
            end
        end
        local function on_player_death_log(e)
            local me = entity.get_local_player()
            if me == nil then
                return
            end
            local victim = client.userid_to_entindex(e.userid)
            local attacker = client.userid_to_entindex(e.attacker)
            if victim == nil or victim == me or attacker ~= me then
                return
            end
            local name = entity.get_player_name(victim) or 'enemy'
            local weapon = (e.weapon or ''):gsub('^weapon_', '')
            local headshot = e.headshot == true or tonumber(e.headshot) == 1
            local console_style = ref.console_text_style:get()
            local crosshair_style = ref.crosshair_text_style:get()
            local gamesense_text do
                local hex = software.get_color(true)
                gamesense_text = string.format(
                    'Killed %s%s',
                    wrap_color(name, hex),
                    headshot and wrap_color(' (headshot)', hex) or ''
                )
            end
            local radiant_text do
                local hit_hex = nl_color('Hit'):to_hex()
                local weapon_name = weapon:gsub('^weapon_', ''):gsub('^item_', '')
                local base = nl_msg_kill(name, weapon_name, headshot, hit_hex)
                radiant_text = {
                    log = base,
                    dev = base,
                    raw = base,
                    accent = hit_hex
                }
            end
            if console_style == 'Default' then
                print_raw(prefixf(gamesense_text))
                print_dev(gamesense_text, 'kill')
            elseif console_style == 'New' then
                print_raw(nl_console(radiant_text.raw))
                print_dev(radiant_text.dev, 'kill')
            end
            if crosshair_style == 'Default' then
                add_crosshair_log(gamesense_text, 'kill')
            else
                add_crosshair_log(radiant_text.log, 'kill', radiant_text.accent)
            end
        end
        local function on_bullet_impact(e)
            local me = entity.get_local_player()
            if me == nil or not entity.is_alive(me) then
                return
            end
            local shooter = client.userid_to_entindex(e.userid)
            local ix, iy, iz = tonumber(e.x), tonumber(e.y), tonumber(e.z)
            if shooter == nil or shooter == me or not entity.is_enemy(shooter) then
                return
            end
            if ix == nil or iy == nil or iz == nil then
                return
            end
            local impact = vector(ix, iy, iz)
            local enemy_view = vector(entity.get_origin(shooter))
            if enemy_view.x == nil then
                return
            end
            enemy_view.z = enemy_view.z + 64
            local closest_ray_point = type(math.closest_ray_point) == 'function'
                and math.closest_ray_point or nil
            local function ray_point(point, origin, dest)
                if closest_ray_point ~= nil then
                    return closest_ray_point(point, origin, dest)
                end
                local dir = dest - origin
                local length = dir:length()
                if length == 0 then
                    return origin
                end
                local unit = dir * (1 / length)
                local projected = (point - origin):dot(unit)
                return origin + unit * projected
            end
            local my_dist = nil
            local closest = nil
            for _, id in ipairs(entity.get_players(true) or {}) do
                if entity.is_alive(id) then
                    local head_x, head_y, head_z = entity.hitbox_position(id, 0)
                    if head_x ~= nil then
                        local head = vector(head_x, head_y, head_z)
                        local point = ray_point(head, enemy_view, impact)
                        local d = head:dist(point)
                        if id ~= me and not entity.is_enemy(id) then
                            if closest == nil or d < closest then
                                closest = d
                            end
                        elseif id == me then
                            my_dist = d
                        end
                    end
                end
            end
            if my_dist == nil then
                return
            end
            local dist = my_dist
            if not (dist < 40 or (closest ~= nil and dist == closest and dist < 128)) then
                return
            end
            local name = entity.get_player_name(shooter) or 'enemy'
            local now = globals.realtime()
            if now - (evaded_cooldown[e.userid] or 0) < 1.0 then
                return
            end
            evaded_cooldown[e.userid] = now
            local shot_tick = globals.tickcount()
            client.delay_call(totime(1), function()
                if last_self_hurt > now or last_self_hurt_tick >= shot_tick then
                    return
                end
                local console_style = ref.console_text_style:get()
                local crosshair_style = ref.crosshair_text_style:get()
                local dist_text = string.format('%d', math.floor(dist + 0.5))
                local gamesense_text do
                    local hex = software.get_color(true)
                    gamesense_text = string.format(
                        'Evaded %s\'s shot (%s units)',
                        wrap_color(name, hex),
                        wrap_color(dist_text, hex)
                    )
                end
                local radiant_text do
                    local event_hex = nl_color('Event'):to_hex()
                    local base = nl_msg_evaded(name, dist_text .. 'u', event_hex)
                    radiant_text = {
                        log = base,
                        dev = base,
                        raw = base,
                        accent = event_hex
                    }
                end
                if console_style == 'Default' then
                    print_raw(prefixf(gamesense_text))
                    print_dev(gamesense_text, 'evaded')
                elseif console_style == 'New' then
                    print_raw(nl_console(radiant_text.raw))
                    print_dev(radiant_text.dev, 'evaded')
                end
                if crosshair_style == 'Default' then
                    add_crosshair_log(gamesense_text, 'evaded')
                else
                    add_crosshair_log(radiant_text.log, 'evaded', radiant_text.accent)
                end
            end)
        end
        local function update_event_callbacks(value)
            if not value then
                utils.event_callback('paint_ui', on_paint_developer_logs, false)
                utils.event_callback('paint_ui', on_paint_crosshair_logs, false)
                utils.event_callback('aim_fire', on_aim_fire, false)
                utils.event_callback('aim_hit', on_aim_hit, false)
                utils.event_callback('aim_miss', on_aim_miss, false)
                utils.event_callback('player_hurt', on_player_hurt, false)
                utils.event_callback('item_purchase', on_item_purchase, false)
                utils.event_callback('player_death', on_player_death_log, false)
                utils.event_callback('bullet_impact', on_bullet_impact, false)
                utils.event_callback('player_hurt', on_evaded_hurt, false)
                clear_crosshair_logs()
            end
        end
        local callbacks do
            local function on_events_font(item)
                local is_modern = item:get() == 'Modern'
                local is_default = item:get() == 'Default'
                if not is_modern then
                    clear_developer_logs()
                end
                utils.event_callback(
                    'paint_ui',
                    on_paint_developer_logs,
                    is_modern
                )
                override.unset(ref_draw_console_output)
                if is_modern then
                    override.set(ref_draw_console_output, false)
                end
                if is_default then
                    override.set(ref_draw_console_output, true)
                end
            end
            local function on_events(item)
                local is_aimbot = item:get 'Aimbot'
                local is_purchase = item:get 'Purchase'
                local is_kill = item:get 'Kill'
                local is_evaded = item:get 'Evaded shot'
                utils.event_callback(
                    'aim_fire',
                    on_aim_fire,
                    is_aimbot
                )
                utils.event_callback(
                    'aim_hit',
                    on_aim_hit,
                    is_aimbot
                )
                utils.event_callback(
                    'aim_miss',
                    on_aim_miss,
                    is_aimbot
                )
                utils.event_callback(
                    'player_hurt',
                    on_player_hurt,
                    is_aimbot
                )
                utils.event_callback(
                    'item_purchase',
                    on_item_purchase,
                    is_purchase
                )
                utils.event_callback(
                    'player_death',
                    on_player_death_log,
                    is_kill
                )
                utils.event_callback(
                    'bullet_impact',
                    on_bullet_impact,
                    is_evaded
                )
                utils.event_callback(
                    'player_hurt',
                    on_evaded_hurt,
                    is_evaded
                )
            end
            local function on_output(item)
                local is_events = item:get 'Events'
                local is_crosshair = item:get 'Under crosshair'
                if not is_events then
                    utils.event_callback(
                        'paint_ui',
                        on_paint_developer_logs,
                        false
                    )
                    override.unset(ref_draw_console_output)
                    clear_developer_logs()
                end
                if is_events then
                    ref.events_font:set_callback(on_events_font, true)
                else
                    ref.events_font:unset_callback(on_events_font)
                end
                if not is_crosshair then
                    clear_crosshair_logs()
                end
                utils.event_callback(
                    'paint_ui',
                    on_paint_crosshair_logs,
                    is_crosshair
                )
            end
            local function on_enabled(item)
                local value = item:get()
                if not value then
                    clear_developer_logs()
                    override.unset(ref_draw_console_output)
                    ref.events_font:unset_callback(on_events_font)
                end
                if value then
                    override.set(ref_log_misses_due_to_spread, false)
                else
                    override.unset(ref_log_misses_due_to_spread)
                end
                if value then
                    ref.output:set_callback(on_output, true)
                    ref.events:set_callback(on_events, true)
                else
                    ref.events:unset_callback(on_events)
                    ref.output:unset_callback(on_output)
                end
                update_event_callbacks(value)
            end
            ref.enabled:set_callback(
                on_enabled, true
            )
        end
    end
    local autobuy do
        local ref = resource.main.autobuy
        local mp_afterroundmoney = cvar.mp_afterroundmoney
        local primary_items = {
            ['AWP'] = 'awp',
            ['Scout'] = 'ssg08',
            ['G3SG1 / SCAR-20'] = 'scar20'
        }
        local secondary_items = {
            ['P250'] = 'p250',
            ['Elites'] = 'elite',
            ['Five-seven / Tec-9 / CZ75'] = 'fn57',
            ['Deagle / Revolver'] = 'deagle'
        }
        local equipment_items = {
            ['Kevlar'] = 'vest',
            ['Kevlar + Helmet'] = 'vesthelm',
            ['Defuse kit'] = 'defuser',
            ['HE'] = 'hegrenade',
            ['Smoke'] = 'smokegrenade',
            ['Molotov'] = 'molotov',
            ['Taser'] = 'taser'
        }
        local function should_buy()
            local me = entity.get_local_player()
            if me == nil then
                return
            end
            local account = entity.get_prop(
                me, 'm_iAccount'
            )
            if ref.ignore_pistol_round:get() then
                if account <= 1000 then
                    return false
                end
            end
            if ref.only_16k:get() then
                local after_round_money = mp_afterroundmoney:get_int()
                return account >= 16000
                    or after_round_money >= 16000
            end
            return true
        end
        local function should_buy_reserved()
            local me = entity.get_local_player()
            if me == nil then
                return false
            end
            local weapons = utils.get_player_weapons(me)
            for i = 1, #weapons do
                local weapon = weapons[i]
                local weapon_info = csgo_weapons(weapon)
                if weapon_info == nil then
                    goto continue
                end
                local weapon_idx = weapon_info.idx
                if weapon_idx == 9 then
                    return false
                end
                ::continue::
            end
            return true
        end
        local function buy_primary(list)
            local item = primary_items[
                ref.primary:get()
            ]
            if item == nil then
                return
            end
            if item == 'awp' then
                local function on_awp()
                    if not should_buy_reserved() then
                        return
                    end
                    local reserv = primary_items[
                        ref.alternative:get()
                    ]
                    if reserv == nil then
                        return
                    end
                    client.exec('buy ' .. reserv)
                end
                local duration = client.latency() + 0.15
                client.delay_call(duration, on_awp)
            end
            table.insert(list, item)
        end
        local function buy_secondary(list)
            local item = secondary_items[
                ref.secondary:get()
            ]
            if item ~= nil then
                table.insert(list, item)
            end
        end
        local function has_item(list, item)
            for i = 1, #list do
                if list[i] == item then
                    return true
                end
            end
            return false
        end
        local function buy_equipment(list)
            local values = ref.equipment:get()
            for i = 1, #values do
                local value = equipment_items[
                    values[i]
                ]
                if value ~= nil and not has_item(list, value) then
                    table.insert(list, value)
                end
            end
        end
        local function buy_item(item)
            client.exec('buy ' .. item)
        end
        local function process_buy()
            if not should_buy() then
                return
            end
            local list = { }
            buy_primary(list)
            buy_secondary(list)
            buy_equipment(list)
            local want_molotov = has_item(list, 'molotov')
            local base = client.latency() + totime(8)
            local step = 0
            local function schedule(item)
                local delay = base + step * totime(2)
                step = step + 1
                client.delay_call(delay, function ()
                    buy_item(item)
                end)
            end
            for i = 1, #list do
                local item = list[i]
                if item ~= 'molotov' then
                    schedule(item)
                end
            end
            if want_molotov then
                schedule('molotov')
                schedule('incgrenade')
            end
        end
        local function on_round_prestart()
            client.delay_call(client.latency() + totime(8), process_buy)
        end
        local callbacks do
            local function on_enabled(item)
                utils.event_callback(
                    'round_prestart',
                    on_round_prestart,
                    item:get()
                )
            end
            ref.enabled:set_callback(
                on_enabled, true
            )
        end
    end
end
local antiaim = { } do
    local inverts = 0
    local inverted = false
    local delay_ticks = 0
    local skitter = {
        -1, 1, 0,
        -1, 1, 0,
        -1, 0, 1,
        -1, 0, 1
    }
    local buffer = { } do
        local ref = software.antiaimbot.angles
        local function override_value(item, ...)
            if ... == nil then
                return
            end
            override.set(item, ...)
        end
        local Buffer = { } do
            Buffer.__index = Buffer
            function Buffer:clear()
                for k in pairs(self) do
                    self[k] = nil
                end
            end
            function Buffer:copy(target)
                for k, v in pairs(target) do
                    self[k] = v
                end
            end
            function Buffer:unset()
                override.unset(ref.roll)
                override.unset(ref.freestanding[2])
                override.unset(ref.freestanding[1])
                override.unset(ref.edge_yaw)
                override.unset(ref.freestanding_body_yaw)
                override.unset(ref.body_yaw[2])
                override.unset(ref.body_yaw[1])
                override.unset(ref.yaw[2])
                override.unset(ref.yaw[1])
                override.unset(ref.yaw_jitter[2])
                override.unset(ref.yaw_jitter[1])
                override.unset(ref.yaw_base)
                override.unset(ref.pitch[2])
                override.unset(ref.pitch[1])
                override.unset(ref.enabled)
            end
            function Buffer:set()
                if self.pitch_offset ~= nil then
                    self.pitch_offset = utils.clamp(
                        self.pitch_offset, -89, 89
                    )
                end
                if self.yaw_offset ~= nil then
                    self.yaw_offset = utils.normalize(
                        self.yaw_offset, -180, 180
                    )
                end
                if self.jitter_offset ~= nil then
                    self.jitter_offset = utils.normalize(
                        self.jitter_offset, -180, 180
                    )
                end
                if self.body_yaw_offset ~= nil then
                    self.body_yaw_offset = utils.clamp(
                        self.body_yaw_offset, -180, 180
                    )
                end
                override_value(ref.enabled, self.enabled)
                override_value(ref.pitch[1], self.pitch)
                override_value(ref.pitch[2], self.pitch_offset)
                override_value(ref.yaw_base, self.yaw_base)
                override_value(ref.yaw[1], self.yaw)
                override_value(ref.yaw[2], self.yaw_offset)
                override_value(ref.yaw_jitter[1], self.yaw_jitter)
                override_value(ref.yaw_jitter[2], self.jitter_offset)
                override_value(ref.body_yaw[1], self.body_yaw)
                override_value(ref.body_yaw[2], self.body_yaw_offset)
                override_value(ref.freestanding_body_yaw, self.freestanding_body_yaw)
                override_value(ref.edge_yaw, self.edge_yaw)
                if self.freestanding == true then
                    override_value(ref.freestanding[1], true)
                    override_value(ref.freestanding[2], 'Always on')
                elseif self.freestanding == false then
                    override_value(ref.freestanding[1], false)
                    override_value(ref.freestanding[2], 'On hotkey')
                end
                override_value(ref.roll, self.roll)
            end
        end
        setmetatable(buffer, Buffer)
        antiaim.buffer = buffer
    end
    local safe_head = { } do
        local ref = resource.antiaim.features.safe_head
        local function should_update()
            return ref.enabled:get()
        end
        local safe_head_until_tick = 0
        local function is_enemy_headshot_lethal(me, enemy)
            local my_health = entity.get_prop(me, 'm_iHealth') or 0
            if my_health <= 0 then
                return false
            end
            local ex, ey, ez = utils.get_eye_position(enemy)
            if ex == nil then
                return nil
            end
            local hx, hy, hz = entity.hitbox_position(me, 0)
            if hx == nil then
                return nil
            end
            local ent, damage = client.trace_bullet(enemy, ex, ey, ez, hx, hy, hz, false)
            if ent ~= me then
                damage = 0
            end
            if damage ~= nil and damage >= my_health then
                return true
            end
            local vx, vy, vz = entity.get_prop(enemy, 'm_vecVelocity')
            if vx ~= nil then
                local eye_vec = vector(ex, ey, ez)
                local vel_vec = vector(vx, vy, vz)
                local p = utils.extrapolate(eye_vec, vel_vec, 32)
                local ent2, damage2 = client.trace_bullet(enemy, p.x, p.y, p.z, hx, hy, hz, false)
                if ent2 ~= me then
                    damage2 = 0
                end
                if damage2 ~= nil and damage2 >= my_health then
                    return true
                end
            end
            return false
        end
        local function can_lethal_hit_stomach(me, enemy)
            local my_health = entity.get_prop(me, 'm_iHealth') or 0
            if my_health <= 0 then
                return false
            end
            local ex, ey, ez = utils.get_eye_position(enemy)
            if ex == nil then
                return nil
            end
            local sx, sy, sz = entity.hitbox_position(me, 3)
            if sx == nil then
                return nil
            end
            local ent, damage = client.trace_bullet(enemy, ex, ey, ez, sx, sy, sz, false)
            if ent ~= me then
                damage = 0
            end
            if damage ~= nil and damage >= my_health then
                return true
            end
            local vx, vy, vz = entity.get_prop(enemy, 'm_vecVelocity')
            if vx ~= nil then
                local eye_vec = vector(ex, ey, ez)
                local vel_vec = vector(vx, vy, vz)
                local p = utils.extrapolate(eye_vec, vel_vec, 16)
                local ent2, damage2 = client.trace_bullet(enemy, p.x, p.y, p.z, sx, sy, sz, false)
                if ent2 ~= me then
                    damage2 = 0
                end
                if damage2 ~= nil and damage2 >= my_health then
                    return true
                end
            end
            return false
        end
        local function get_condition(me, threat)
            local weapon = entity.get_player_weapon(me)
            if weapon == nil then
                return nil
            end
            local weapon_info = csgo_weapons(weapon)
            if weapon_info == nil then
                return nil
            end
            local weapon_type = weapon_info.type
            local weapon_index = weapon_info.idx
            local is_knife = weapon_type == 'knife'
            local is_taser = weapon_index == 31
            local my_origin = vector(entity.get_origin(me))
            local threat_origin = vector(entity.get_origin(threat))
            local delta = threat_origin - my_origin
            local height = -delta.z
            local distancesqr = delta:length2dsqr()
            if localplayer.is_onground then
                local is_distance_state = not localplayer.is_moving
                    or localplayer.is_crouched
                if is_distance_state and height >= 10 and distancesqr > 1000 * 1000 then
                    return 'Distance'
                end
                if localplayer.is_crouched then
                    if height >= 48 then
                        return 'Crouch'
                    end
                else
                    if not localplayer.is_moving and height >= 24 then
                        return 'Standing'
                    end
                end
                return nil
            end
            if localplayer.is_crouched then
                if is_taser and height > -20 and distancesqr < 500 * 500 then
                    return 'Air crouch taser'
                end
                if is_knife  then
                    return 'Air crouch knife'
                end
                if height > 160 then
                    return 'Air crouch'
                end
            end
            return nil
        end
        local function update_buffer(condition)
            if condition == 'Air crouch knife' then
                buffer.pitch = 'Default'
                buffer.yaw_base = 'At targets'
                buffer.yaw = '180'
                buffer.yaw_offset = 37
                buffer.yaw_left = 0
                buffer.yaw_right = 0
                buffer.yaw_jitter = 'Off'
                buffer.jitter_offset = 0
                buffer.body_yaw = 'Static'
                buffer.body_yaw_offset = 1
                buffer.freestanding_body_yaw = false
                buffer.roll = 0
                return
            end
            buffer.pitch = 'Default'
            buffer.yaw_base = 'At targets'
            buffer.yaw = '180'
            buffer.yaw_offset = 0
            buffer.yaw_left = 0
            buffer.yaw_right = 0
            buffer.yaw_jitter = 'Off'
            buffer.jitter_offset = 0
            buffer.body_yaw = 'Static'
            buffer.body_yaw_offset = 180
            buffer.freestanding_body_yaw = false
            buffer.roll = 0
        end
        function safe_head:update(cmd)
            if not should_update() then
                return false
            end
            local me = entity.get_local_player()
            if me == nil then
                return false
            end
            local threat = client.current_threat()
            if threat == nil  then
                return false
            end
            local condition = get_condition(me, threat)
            if condition == nil then
                return false
            end
            local is_enabled = ref.conditions:get(condition)
            if not is_enabled then
                return false
            end
            if software.is_freestanding() then
                safe_head_until_tick = 0
                return false
            end
            local was_air = bit.band(localplayer.pre_flags or 0, 1) == 0
            local now_ground = bit.band(localplayer.post_flags or 0, 1) ~= 0
            if was_air and now_ground then
                safe_head_until_tick = 0
                return false
            end
            if entity.is_dormant ~= nil then
                local ok = pcall(function()
                    return entity.is_dormant(threat)
                end)
                if ok and entity.is_dormant(threat) then
                    safe_head_until_tick = 0
                    return false
                end
            end
            local vx, vy, vz = entity.get_prop(me, 'm_vecVelocity')
            local local_velocity = 0
            if vx ~= nil then
                local_velocity = vector(vx, vy, vz):length()
            end
            local ex, ey, ez = utils.get_eye_position(threat)
            local ox, oy, oz = entity.get_origin(me)
            local z_base = (localplayer.is_crouched and 45 or 60)
            local z_diff = math.ceil((oz + z_base) - (ez or 0))
            local is_jumping = not localplayer.is_onground
            local is_crouching = localplayer.is_crouched
            local is_standing = (local_velocity <= 1.1001) and (not is_crouching) and (not is_jumping)
            local wpn = entity.get_player_weapon(me)
            local winfo = wpn ~= nil and csgo_weapons(wpn) or nil
            local max_speed = (winfo and (winfo.max_speed_alt or winfo.max_speed)) or 250
            if entity.get_prop(me, 'm_bIsScoped') == 1 and winfo ~= nil and winfo.max_speed_alt ~= nil then
                max_speed = winfo.max_speed_alt
            end
            if is_crouching then
                max_speed = max_speed * 0.34
            end
            local is_accelerating = local_velocity > 1.1001 and local_velocity < (max_speed - max_speed * 0.1)
            local in_forward = (cmd.in_forward == 1) or ((cmd.forwardmove or 0) > 0)
            local in_back = (cmd.in_back == 1) or ((cmd.forwardmove or 0) < 0)
            local in_moveright = (cmd.in_moveright == 1) or ((cmd.sidemove or 0) > 0)
            local in_moveleft = (cmd.in_moveleft == 1) or ((cmd.sidemove or 0) < 0)
            local team = entity.get_prop(me, 'm_iTeamNum')
            local should_force_safe = false
            local winfo_me = winfo
            local is_knife = (winfo_me and winfo_me.type == 'knife') or false
            if is_knife and is_jumping and is_crouching and threat == client.current_threat() then
                should_force_safe = ((team == 3) and -35 or -20) < z_diff
            else
                local z_ok = (is_standing and (((team == 3) and -6 or 20) <= z_diff))
                    or (is_crouching and (not is_jumping) and (((team == 3) and -20 or -4) <= z_diff))
                local enemy_flags = entity.get_prop(threat, 'm_fFlags') or 0
                local enemy_on_ground = bit.band(enemy_flags, 1) ~= 0
                local evx, evy, evz = entity.get_prop(threat, 'm_vecVelocity')
                local enemy_speed2d = 0
                if evx ~= nil then
                    enemy_speed2d = math.sqrt(evx * evx + evy * evy)
                end
                local stomach_lethal = can_lethal_hit_stomach(me, threat)
                local motion_ok = (not enemy_on_ground and enemy_speed2d > 75) or (stomach_lethal ~= true)
                if z_ok and motion_ok then
                    local head_lethal = is_enemy_headshot_lethal(me, threat)
                    local now = globals.tickcount()
                    if head_lethal == false then
                        should_force_safe = true
                        safe_head_until_tick = now + 16
                    elseif head_lethal == true then
                        should_force_safe = false
                        safe_head_until_tick = 0
                    else
                        should_force_safe = safe_head_until_tick >= now
                    end
                end
            end
            if not should_force_safe then
                return false
            end
            buffer.pitch = 'Down'
            buffer.yaw_base = 'At targets'
            buffer.yaw = '180'
            local yaw_offset_value
            if is_standing then
                yaw_offset_value = 35
            elseif is_jumping then
                yaw_offset_value = 32
            elseif in_forward and (cmd.forwardmove or 0) > 0 then
                if is_accelerating then
                    yaw_offset_value = (in_moveright and (cmd.sidemove or 0) > 0) and 33
                        or (in_moveleft and (cmd.sidemove or 0) < 0) and 20 or 20
                else
                    yaw_offset_value = (in_moveright and (cmd.sidemove or 0) > 0) and 38
                        or (in_moveleft and (cmd.sidemove or 0) < 0) and 14 or 26
                end
            elseif in_back and (cmd.forwardmove or 0) < 0 then
                if is_accelerating then
                    yaw_offset_value = (in_moveright and (cmd.sidemove or 0) > 0) and 30
                        or (in_moveleft and (cmd.sidemove or 0) < 0) and 20 or 30
                else
                    yaw_offset_value = (in_moveright and (cmd.sidemove or 0) > 0) and 30
                        or (in_moveleft and (cmd.sidemove or 0) < 0) and 20 or 30
                end
            else
                yaw_offset_value = (in_moveright and (cmd.sidemove or 0) > 0) and 38
                    or (in_moveleft and (cmd.sidemove or 0) < 0) and 20 or 32
            end
            do
                local bias = 45
                local mirror = true
                if mirror then
                    yaw_offset_value = -yaw_offset_value
                end
                buffer.yaw_offset = yaw_offset_value + bias
            end
            buffer.yaw_left = 0
            buffer.yaw_right = 0
            buffer.yaw_jitter = 'Off'
            buffer.jitter_offset = 0
            buffer.body_yaw = 'Static'
            buffer.body_yaw_offset = 0
            buffer.freestanding_body_yaw = false
            buffer.roll = 0
            return true
        end
    end
    local edge_yaw = { } do
        local ref = resource.antiaim.hotkeys.edge_yaw
        local function get_state()
            if not localplayer.is_onground then
                return 'Air'
            end
            if localplayer.is_crouched then
                return 'Crouched'
            end
            if localplayer.is_moving then
                if software.is_slow_motion() then
                    return 'Slow Walk'
                end
                return 'Moving'
            end
            return 'Standing'
        end
        local function is_disabled()
            return ref.disablers:get(
                get_state()
            )
        end
        local function is_enabled()
            if not ref.enabled:get() then
                return false
            end
            if not ref.hotkey:get() then
                return false
            end
            return not is_disabled()
        end
        function edge_yaw:update(cmd)
            if not is_enabled() then
                buffer.edge_yaw = false
                return
            end
            buffer.edge_yaw = true
        end
    end
    local fakelag_clone = { } do
        local ref = resource.antiaim.fakelag
        local max_process_ticks_ref = ui.reference('Misc', 'Settings', 'sv_maxusrcmdprocessticks2')
        local max_process_ticks_cvar = cvar.sv_maxusrcmdprocessticks
        local HOTKEY_MODE = {
            [0] = 'Always on',
            [1] = 'On hotkey',
            [2] = 'Toggle',
            [3] = 'Off hotkey'
        }
        local function get_hotkey_value(_, mode, key)
            return HOTKEY_MODE[mode], key or 0
        end
        local function is_active()
            return ref.enabled:get() and ref.hotkey:get()
        end
        ui.set_visible(max_process_ticks_ref, false)
        function fakelag_clone:update(cmd)
            local is_active = is_active()
            local max_process_ticks = ref.limit:get() + 1
            local choke_limit = ref.limit:get()
            if software.is_double_tap_active() then
                max_process_ticks = math.max(max_process_ticks, 16)
            end
            if ref.unsafe_choke:get() and is_active then
                max_process_ticks = max_process_ticks + 1
                choke_limit = choke_limit + 1
            end
            if max_process_ticks == 15 then
                max_process_ticks = 16
            end
            override.set(max_process_ticks_ref, max_process_ticks)
            if max_process_ticks_cvar ~= nil then
                max_process_ticks_cvar:set_int(max_process_ticks, true)
            end
            override.set(software.antiaimbot.fake_lag.enabled[1], ref.enabled:get())
            override.set(software.antiaimbot.fake_lag.enabled[2], get_hotkey_value(ref.hotkey:get()))
            override.set(software.antiaimbot.fake_lag.amount, ref.amount:get())
            override.set(software.antiaimbot.fake_lag.variance, ref.variance:get())
            override.set(software.antiaimbot.fake_lag.limit, ref.limit:get())
            if ref.force_choke:get() and is_active and cmd ~= nil
                and cmd.chokedcommands < choke_limit then
                cmd.allow_send_packet = false
                cmd.no_choke = false
            end
        end
        function fakelag_clone:shutdown()
            local max_process_ticks = override.get(max_process_ticks_ref)
            override.unset(software.antiaimbot.fake_lag.enabled[1])
            override.unset(software.antiaimbot.fake_lag.enabled[2])
            override.unset(software.antiaimbot.fake_lag.amount)
            override.unset(software.antiaimbot.fake_lag.variance)
            override.unset(software.antiaimbot.fake_lag.limit)
            override.unset(max_process_ticks_ref)
            if max_process_ticks ~= nil and max_process_ticks_cvar ~= nil then
                max_process_ticks_cvar:set_int(max_process_ticks, true)
            end
        end
    end
    local builder = { } do
        local ref = resource.antiaim.builder
        local TEAM_T  = 2
        local TEAM_CT = 3
        local yaw_state = {
            switch = false,
            delay = 0,
            last_packets = 0,
            step = 1
        }
        local function get_move_direction(move_dir)
            local threshold = 0.1
            local list = { }
            if move_dir.x > threshold then
                table.insert(list, 'Forward')
            end
            if move_dir.x < -threshold then
                table.insert(list, 'Backward')
            end
            if move_dir.y > threshold then
                table.insert(list, 'Right')
            end
            if move_dir.y < -threshold then
                table.insert(list, 'Left')
            end
            return table.concat(list, '-')
        end
        local function get_enabled_direction(items)
            if items == nil or items.yaw_direction == nil then
                return nil
            end
            local direction = get_move_direction(localplayer.move_dir)
            local enabled = items['enabled_dir_' .. direction]
            if enabled == nil or not enabled:get() then
                return nil
            end
            return direction
        end
        local function update_pitch(items)
            buffer.pitch = 'Default'
        end
        local function update_yaw_base(items)
            if items.yaw_base == nil then
                buffer.yaw_base = 'At targets'
            else
                buffer.yaw_base = items.yaw_base:get()
            end
        end
        local function update_yaw(items)
            if items.yaw_type == nil then
                return true
            end
            local yaw_type = items.yaw_type:get() or 'Off'
            local yaw = items.yaw_amount ~= nil and items.yaw_amount:get() or 0
            local left_offset = items.yaw_left ~= nil and items.yaw_left:get() or 0
            local right_offset = items.yaw_right ~= nil and items.yaw_right:get() or 0
            local can_force_body_yaw = true
            local packets = localplayer.sent_packets or 0
            local direction = get_enabled_direction(items)
            if direction ~= nil then
                local item_left = items['yaw_left_dir_' .. direction]
                local item_right = items['yaw_right_dir_' .. direction]
                if item_left ~= nil then
                    left_offset = item_left:get()
                end
                if item_right ~= nil then
                    right_offset = item_right:get()
                end
            end
            buffer.yaw_left = 0
            buffer.yaw_right = 0
            if yaw_type == '1-way' then
                buffer.yaw = '180'
                buffer.yaw_offset = yaw
            elseif yaw_type == '2-way' or yaw_type == '3-way' then
                local delay_min = math.max(1, items.yaw_delay:get())
                local delay_max = math.max(delay_min, items.yaw_delay_second:get())
                if packets - yaw_state.last_packets >= yaw_state.delay then
                    yaw_state.delay = utils.random_int(delay_min, delay_max)
                    yaw_state.step = yaw_state.step + 1
                    yaw_state.last_packets = packets
                end
                buffer.yaw = '180'
                if yaw_type == '2-way' then
                    buffer.yaw_offset = yaw_state.step % 2 == 0
                        and left_offset
                        or right_offset
                else
                    local way = yaw_state.step % 3
                    buffer.yaw_offset = way == 0 and left_offset
                        or way == 1 and yaw
                        or right_offset
                end
            elseif yaw_type == 'Left & Right' then
                local side = localplayer.body_yaw > 0 and 'left' or 'right'
                if math.abs(localplayer.body_yaw or 0) < 1 then
                    side = inverted and 'left' or 'right'
                end
                if items.yaw_delayed_switch:get() then
                    local delay_min = math.max(1, items.yaw_switch_delay:get())
                    local delay_max = math.max(delay_min, items.yaw_switch_delay_second:get())
                    if packets - yaw_state.last_packets >= yaw_state.delay then
                        yaw_state.delay = utils.random_int(delay_min, delay_max)
                        yaw_state.switch = not yaw_state.switch
                        yaw_state.last_packets = packets
                    end
                    side = yaw_state.switch and 'left' or 'right'
                    can_force_body_yaw = false
                end
                buffer.yaw = '180'
                buffer.yaw_offset = side == 'left' and left_offset or right_offset
            else
                buffer.yaw = yaw_type
                buffer.yaw_offset = yaw
            end
            return can_force_body_yaw
        end
        local function update_jitter(items)
            if items.yaw_jitter == nil then
                return
            end
            local yaw_jitter = items.yaw_jitter:get()
            local jitter_offset = items.jitter_offset:get()
            if yaw_jitter ~= 'Off' then
                local randomize = math.abs(items.jitter_random:get())
                if randomize > 0 then
                    jitter_offset = jitter_offset + utils.random_int(
                        -randomize, randomize
                    )
                end
            end
            buffer.yaw_jitter = yaw_jitter
            buffer.jitter_offset = jitter_offset
        end
        local function update_body_yaw(items)
            if items.body_yaw == nil then
                return
            end
            local body_yaw = items.body_yaw:get()
            local body_yaw_offset = items.body_yaw_offset:get()
            local freestanding_body_yaw = false
            if body_yaw ~= 'Jitter' then
                freestanding_body_yaw = items.freestanding_body_yaw:get()
            end
            buffer.body_yaw = body_yaw
            buffer.body_yaw_offset = body_yaw_offset
            buffer.freestanding_body_yaw = freestanding_body_yaw
            if items.delay_from ~= nil and items.delay_to ~= nil then
                buffer.delay = utils.random_int(
                    items.delay_from:get(),
                    items.delay_to:get()
                )
            end
            if items.invert_chance ~= nil then
                buffer.invert_chance = items.invert_chance:get()
            end
        end
        function builder:get(state, team)
            local items = ref[state]
            if items == nil then
                return nil
            end
            return items[team]
        end
        function builder.get_team(player)
            local team = entity.get_prop(
                player, 'm_iTeamNum'
            )
            if team == TEAM_T then
                return 'Terrorist'
            end
            if team == TEAM_CT then
                return 'Counter-Terrorist'
            end
            return nil
        end
        function builder:is_active_ex(items)
            local angles = items.angles
            if angles == nil then
                return false
            end
            return angles.enabled == nil
                or angles.enabled:get()
        end
        function builder:is_active(state)
            local items = self:get(state)
            if items == nil then
                return false
            end
            return self:is_active_ex(items)
        end
        function builder:apply_ex(items)
            if items == nil then
                return false
            end
            local angles = items.angles
            if angles == nil then
                return false
            end
            buffer.enabled = true
            update_pitch(angles)
            update_yaw_base(angles)
            local can_force_body_yaw = update_yaw(angles)
            update_jitter(angles)
            if can_force_body_yaw ~= false then
                update_body_yaw(angles)
            end
            return true
        end
        function builder:apply(state, team)
            local items = self:get(
                state, team
            )
            if items == nil then
                return false, nil
            end
            if not self:is_active_ex(items) then
                return false, items
            end
            local angles = items.angles
            if angles == nil then
                return false
            end
            self:apply_ex(items)
            return true, items
        end
        function builder:update(cmd, team)
            local states = statement.get()
            local state = states[#states]
            if state == nil then
                return false, nil, nil
            end
            local active, items = self:apply(
                state, team
            )
            if not active or items == nil then
                local _, new_items = self:apply(
                    'Default', team
                )
                if new_items ~= nil then
                    items = new_items
                    state = 'Default'
                end
            end
            return true, items, state
        end
    end
    local freestanding = { } do
        local ref = resource.antiaim.hotkeys.freestanding
        local freestanding_side = nil
        local function is_value_near(value, target)
            return math.abs(target - value) <= 2.0
        end
        local function get_target_yaw(player)
            local threat = client.current_threat()
            if threat == nil then
                return nil
            end
            local player_origin = vector(
                entity.get_origin(player)
            )
            local threat_origin = vector(
                entity.get_origin(threat)
            )
            local delta = threat_origin - player_origin
            local _, yaw = delta:angles()
            return yaw - 180
        end
        local function get_approximated_side(yaw)
            if is_value_near(yaw, -90) then
                return -90
            end
            if is_value_near(yaw, 90) then
                return 90
            end
            return nil
        end
        local function get_side()
            local me = entity.get_local_player()
            if me == nil then
                return nil
            end
            local entity_data = c_entity(me)
            if entity_data == nil then
                return nil
            end
            local animstate = entity_data:get_anim_state()
            if animstate == nil then
                return nil
            end
            local target_yaw = get_target_yaw(me)
            if target_yaw == nil then
                return nil
            end
            return get_approximated_side(
                utils.normalize(animstate.eye_angles_y - target_yaw, -180, 180)
            )
        end
        local function get_state()
            if not localplayer.is_onground then
                return 'Air'
            end
            if localplayer.is_crouched then
                return 'Crouched'
            end
            if localplayer.is_moving then
                if software.is_slow_motion() then
                    return 'Slow Walk'
                end
                return 'Moving'
            end
            return 'Standing'
        end
        local function is_disabled()
            return ref.disablers:get(
                get_state()
            )
        end
        local function is_enabled()
            if ui.is_menu_open() then
                return false
            end
            if not ref.enabled:get() then
                return false
            end
            if not ref.hotkey:get() then
                return false
            end
            return not is_disabled()
        end
        local function update_freestanding_options(cmd, team)
            local items = builder:get(
                'Freestanding', team
            )
            if items ~= nil and items.override ~= nil and not items.override:get() then
                items = nil
            end
            if freestanding_side ~= nil then
                buffer.pitch = 'Default'
                if items ~= nil then
                    builder:apply_ex(items)
                end
            end
        end
        function freestanding:update(cmd, team)
            if not is_enabled() then
                freestanding_side = nil
                return
            end
            if cmd.chokedcommands == 0 then
                freestanding_side = get_side()
            end
            buffer.freestanding = true
            update_freestanding_options(cmd, team)
        end
    end
    local antiaim_on_use = { } do
        local legit_ref = resource.antiaim.features.legit_aa
        local is_interact_traced = false
        local function luasense_side(me)
            local enemy = client.current_threat()
            if not enemy or not entity.is_alive(enemy) or entity.is_dormant(enemy) then return 0 end
            local lx,ly,lz=entity.get_origin(me)
            local ex,ey,ez=entity.get_origin(enemy)
            if not lx or not ex then return 0 end
            local hx,hy,hz=entity.hitbox_position(enemy, 0)
            if hx and client.visible(hx,hy,hz) then return 0 end
            local yaw=math.atan2(ey-ly,ex-lx)
            local side_x,side_y=-math.sin(yaw)*55,math.cos(yaw)*55
            local _,left=client.trace_bullet(enemy,ex,ey,ez+70,lx+side_x,ly+side_y,lz+80,true)
            local _,right=client.trace_bullet(enemy,ex,ey,ez+70,lx-side_x,ly-side_y,lz+80,true)
            left,right=(left or 0)>0,(right or 0)>0
            if left == right then return 0 end
            return left and 1 or -1
        end
        local function should_update(cmd, items)
            local me = entity.get_local_player()
            if me == nil then
                return false
            end
            local weapon = entity.get_player_weapon(me)
            if weapon == nil then
                return false
            end
            local weapon_info = csgo_weapons(weapon)
            if weapon_info == nil then
                return false
            end
            local team = entity.get_prop(me, 'm_iTeamNum')
            local my_origin = vector(entity.get_origin(me))
            local is_weapon_bomb = weapon_info.idx == 49
            local is_defusing = entity.get_prop(me, 'm_bIsDefusing') == 1
            local is_rescuing = entity.get_prop(me, 'm_bIsGrabbingHostage') == 1
            local in_bomb_site = entity.get_prop(me, 'm_bInBombZone') == 1
            if is_defusing or is_rescuing then
                return false
            end
            if in_bomb_site then
                local angles = items.angles
                if not angles.bomb_e_fix:get() or is_weapon_bomb then
                    return false
                end
            end
            if team == 3 and cmd.pitch > 15 then
                local bombs = entity.get_all 'CPlantedC4'
                for i = 1, #bombs do
                    local bomb = bombs[i]
                    local origin = vector(
                        entity.get_origin(bomb)
                    )
                    local delta = origin - my_origin
                    local distancesqr = delta:lengthsqr()
                    if distancesqr < (62 * 62) then
                        return false
                    end
                end
            end
            local camera = vector(client.camera_angles())
            local forward = vector():init_from_angles(camera:unpack())
            local eye_pos = vector(client.eye_position())
            local end_pos = eye_pos + forward * 128
            local fraction, entindex = client.trace_line(
                me, eye_pos.x, eye_pos.y, eye_pos.z, end_pos.x, end_pos.y, end_pos.z
            )
            if fraction ~= 1 then
                if entindex == -1 then
                    return true
                end
                local classname = entity.get_classname(entindex)
                if classname == 'CWorld' then
                    return true
                end
                if classname == 'CFuncBrush' then
                    return true
                end
                if classname == 'CCSPlayer' then
                    return true
                end
                if classname == 'CHostage' then
                    local origin = vector(entity.get_origin(entindex))
                    local distance = eye_pos:distsqr(origin)
                    if distance < (84 * 84) then
                        return false
                    end
                end
                if not is_interact_traced then
                    is_interact_traced = true
                    return false
                end
            end
            return true
        end
        function antiaim_on_use:update(cmd, team)
            if cmd.in_use == 0 then
                is_interact_traced = false
                return false
            end
            if legit_ref.enabled:get() then
                local bomb_fix = { get = function() return legit_ref.fixes:get('Bomb') end }
                if not should_update(cmd, {angles={bomb_e_fix=bomb_fix}}) then return false end
                local me = entity.get_local_player()
                local weapon = me and entity.get_player_weapon(me)
                if not weapon or entity.get_classname(weapon) == 'CC4' then return false end
                if not legit_ref.fixes:get('General') or cmd.chokedcommands ~= 1 then
                    cmd.in_use = 0
                end
                buffer.enabled = true
                buffer.pitch = 'Off'
                buffer.yaw_base = 'Local view'
                buffer.yaw = '180'
                buffer.yaw_offset = 180
                buffer.yaw_left, buffer.yaw_right = 0, 0
                buffer.yaw_jitter, buffer.jitter_offset = 'Off', 0
                buffer.freestanding_body_yaw = true
                buffer.freestanding, buffer.edge_yaw = false, false
                buffer.roll, cmd.roll = 0, 0
                local side = luasense_side(me)
                if side == 0 then
                    buffer.body_yaw, buffer.body_yaw_offset = 'Jitter', 0
                else
                    buffer.body_yaw = 'Static'
                    buffer.body_yaw_offset = side == 1 and -180 or 180
                    if cmd.chokedcommands == 0 then cmd.allow_send_packet = false end
                end
                cmd.force_defensive = true
                return true
            end
            local items = builder:get(
                'Legit AA', team
            )
            if items == nil then
                return false
            end
            local angles = items.angles
            if angles == nil then
                return false
            end
            if angles.enabled ~= nil and not angles.enabled:get() then
                return false
            end
            if not should_update(cmd, items) then
                return false
            end
            buffer.yaw_base = 'Local view'
            builder:apply_ex(items)
            buffer.pitch = 'Custom'
            buffer.pitch_offset = cmd.pitch
            buffer.yaw_offset = buffer.yaw_offset + 180
            buffer.freestanding = false
            cmd.in_use = 0
            return true
        end
    end
    local roll_aa = { } do
        local ref = resource.antiaim.hotkeys.roll_aa
        function roll_aa:apply(cmd)
            if not ref.enabled:get() then
                return false
            end
            cmd.roll = ref.value:get()
            return true
        end
        function roll_aa:update(cmd, team)
            if not ref.enabled:get() then
                return false
            end
            if not ref.hotkey:get() then
                return
            end
            cmd.roll = ref.value:get()
            builder:apply('Roll AA', team)
        end
    end
    local manual_yaw = { } do
        local ref = resource.antiaim.hotkeys.manual_yaw
        local current_dir = nil
        local hotkey_data = { }
        local dir_rotations = {
            ['left'] = -90,
            ['right'] = 90,
            ['forward'] = 180,
            ['backward'] = 0
        }
        local function get_hotkey_state(old_state, state, mode)
            if old_state == state then
                return false
            end
            if mode == 2 then
                return true
            end
            return state == true
        end
        local function update_hotkey_state(data, state, mode)
            local active = get_hotkey_state(
                data.state, state, mode
            )
            data.state = state
            return active
        end
        local function update_hotkey_data(id, dir)
            local state, mode = ui.get(id)
            if hotkey_data[id] == nil then
                hotkey_data[id] = {
                    state = false
                }
            end
            local changed = update_hotkey_state(
                hotkey_data[id], state, mode
            )
            if not changed then
                return
            end
            if current_dir == dir then
                current_dir = nil
            else
                current_dir = dir
            end
        end
        local function on_paint_ui()
            if not ref.enabled:get() then
                current_dir=nil
                hotkey_data={}
                return
            end
            update_hotkey_data(ref.left_hotkey.ref, 'left')
            update_hotkey_data(ref.right_hotkey.ref, 'right')
            update_hotkey_data(ref.forward_hotkey.ref, 'forward')
            update_hotkey_data(ref.backward_hotkey.ref, 'backward')
            update_hotkey_data(ref.reset_hotkey.ref, nil)
        end
        local function is_firing(cmd)
            if cmd == nil or (cmd.in_attack ~= true and cmd.in_attack ~= 1) then
                return false
            end
            local me = entity.get_local_player()
            if me == nil then
                return false
            end
            local weapon = entity.get_player_weapon(me)
            if weapon == nil then
                return false
            end
            local next_attack = entity.get_prop(
                weapon, 'm_flNextPrimaryAttack'
            )
            if next_attack ~= nil and globals.curtime() < next_attack then
                return false
            end
            local clip = entity.get_prop(weapon, 'm_iClip1')
            if clip ~= nil and clip <= 0 then
                return false
            end
            return true
        end
        function manual_yaw:get()
            return current_dir
        end
        function manual_yaw:update(cmd, team)
            if not ref.enabled:get() then return false end
            on_paint_ui()
            local angle = dir_rotations[current_dir]
            if angle == nil then
                return false
            end
            if ref.options:get('On shot') and not is_firing(cmd) then
                return false
            end
            local active, items = builder:apply('Manual AA', team)
            local disable_modifiers = ref.options:get 'Disable yaw modifiers'
            local profile_yaw = disable_modifiers and 0 or (buffer.yaw_offset or 0)
            buffer.enabled = true
            buffer.yaw_base = 'Local view'
            buffer.yaw = '180'
            buffer.yaw_offset = utils.normalize(profile_yaw + angle, -180, 180)
            buffer.yaw_left = 0
            buffer.yaw_right = 0
            buffer.edge_yaw = false
            buffer.freestanding = false
            buffer.roll = 0
            if disable_modifiers then
                buffer.yaw_jitter = 'Off'
                buffer.jitter_offset = 0
            end
            if ref.options:get 'Freestanding body' then
                buffer.body_yaw = 'Static'
                buffer.body_yaw_offset = 180
                buffer.freestanding_body_yaw = true
            end
            roll_aa:apply(cmd)
            return true
        end
        utils.event_callback('paint_ui', on_paint_ui, true)
        antiaim.manual_yaw = manual_yaw
    end
    local avoid_backstab = { } do
        local ref = resource.antiaim.features.avoid_backstab
        local function is_weapon_knife(weapon)
            local weapon_info = csgo_weapons(weapon)
            if weapon_info == nil then
                return false
            end
            if weapon_info.idx == 31 then
                return false
            end
            if weapon_info.type ~= 'knife' then
                return false
            end
            return true
        end
        local function is_player_weapon_knife(player)
            local weapon = entity.get_player_weapon(player)
            if weapon == nil then
                return false
            end
            return is_weapon_knife(weapon)
        end
        local function get_targets(player)
            local targets = { }
            local player_team = entity.get_prop(player, 'm_iTeamNum')
            local player_resource = entity.get_player_resource()
            for i = 1, globals.maxplayers() do
                local is_connected = entity.get_prop(
                    player_resource, 'm_bConnected', i
                )
                if is_connected ~= 1 then
                    goto continue
                end
                local team = entity.get_prop(
                    player_resource, 'm_iTeam', i
                )
                if player == i or player_team == team then
                    goto continue
                end
                local is_alive = entity.get_prop(
                    player_resource, 'm_bAlive', i
                )
                if is_alive then
                    table.insert(targets, i)
                end
                ::continue::
            end
            return targets
        end
        local function get_backstab_angle(player)
            local best_delta = nil
            local best_target = nil
            local best_distancesqr = math.huge
            local origin = vector(
                entity.get_origin(player)
            )
            local me = entity.get_local_player()
            if me == nil then
                return false
            end
            local enemies = get_targets(me)
            for i = 1, #enemies do
                local enemy = enemies[i]
                if not is_player_weapon_knife(enemy) then
                    goto continue
                end
                local enemy_origin = vector(
                    entity.get_origin(enemy)
                )
                local delta = enemy_origin - origin
                local distancesqr = delta:lengthsqr()
                if distancesqr < best_distancesqr then
                    best_distancesqr = distancesqr
                    best_delta = delta
                    best_target = enemy
                end
                ::continue::
            end
            return best_target, best_distancesqr, best_delta
        end
        function avoid_backstab:update()
            if not ref.enabled:get() then
                return
            end
            local me = entity.get_local_player()
            if me == nil then
                return false
            end
            local target, distancesqr, delta = get_backstab_angle(me)
            local max_distance = ref.distance:get()
            local max_distance_sqr = max_distance * max_distance
            if target == nil or distancesqr > max_distance_sqr then
                return false
            end
            local angle = vector(
                delta:angles()
            )
            buffer.enabled = true
            buffer.yaw_base = 'Local view'
            buffer.yaw = 'Static'
            buffer.yaw_offset = angle.y
            buffer.freestanding_body_yaw = false
            buffer.edge_yaw = false
            buffer.freestanding = false
            buffer.roll = 0
            return true
        end
    end
    local warmup_round_end = { } do
        local ref = resource.antiaim.features.warmup_round_end
        local function are_enemies_dead()
            local me = entity.get_local_player()
            if me == nil then
                return false
            end
            local my_team = entity.get_prop(me, 'm_iTeamNum')
            local player_resource = entity.get_player_resource()
            for i = 1, globals.maxplayers() do
                local is_connected = entity.get_prop(
                    player_resource, 'm_bConnected', i
                )
                if is_connected ~= 1 then
                    goto continue
                end
                local player_team = entity.get_prop(
                    player_resource, 'm_iTeam', i
                )
                if me == i or player_team == my_team then
                    goto continue
                end
                local is_alive = entity.get_prop(
                    player_resource, 'm_bAlive', i
                )
                if is_alive == 1 then
                    return false
                end
                ::continue::
            end
            return true
        end
        local function should_update()
            local game_rules = entity.get_game_rules()
            if game_rules == nil then
                return false
            end
            local selection = ref.enabled:get() or { }
            local selected = { }
            for i = 1, #selection do
                selected[selection[i]] = true
            end
            local warmup_period = entity.get_prop(
                game_rules, 'm_bWarmupPeriod'
            )
            if warmup_period == 1 and selected['Warmup'] then
                return true
            end
            if are_enemies_dead() and selected['No enemies'] then
                return true
            end
            return false
        end
        function warmup_round_end:update()
            local selection = ref.enabled:get()
            if selection == nil or #selection == 0 then
                return false
            end
            if not should_update() then
                return false
            end
            buffer.enabled = true
            buffer.pitch = 'Custom'
            buffer.pitch_offset = 0
            buffer.yaw = 'Spin'
            buffer.yaw_offset = 100
            buffer.yaw_jitter = 'Off'
            buffer.jitter_offset = 0
            buffer.body_yaw = 'Static'
            buffer.body_yaw_offset = 1
            buffer.freestanding_body_yaw = false
            buffer.edge_yaw = false
            buffer.freestanding = false
            return true
        end
    end
    local dynamic_desync = { } do
        local ref = resource.antiaim.features.dynamic_desync
        local function get_side()
            local me = entity.get_local_player()
            if me == nil then
                return nil
            end
            local threat = client.current_threat()
            if threat == nil then
                return nil
            end
            local entity_data = c_entity(me)
            if entity_data == nil then
                return nil
            end
            local animstate = entity_data:get_anim_state()
            if animstate == nil or animstate.eye_angles_y == nil then
                return nil
            end
            local my_origin = vector(entity.get_origin(me))
            local threat_origin = vector(entity.get_origin(threat))
            local delta = threat_origin - my_origin
            local _, threat_yaw = delta:angles()
            local relative = utils.normalize(
                threat_yaw - animstate.eye_angles_y, -180, 180
            )
            return relative >= 0 and 1 or -1
        end
        local function apply_side(target, side)
            if target == nil or target.body_yaw_offset == nil then
                return
            end
            local magnitude = math.abs(target.body_yaw_offset)
            if magnitude < 1 then
                magnitude = 58
            end
            target.body_yaw = 'Static'
            target.body_yaw_offset = magnitude * side
        end
        function dynamic_desync:update(cmd)
            if not ref.enabled:get() then
                return
            end
            if not ref.hotkey:get() then
                return
            end
            if manual_yaw:get() ~= nil then
                return
            end
            local side = get_side()
            if side == nil then
                return
            end
            apply_side(buffer, side)
        end
    end
    local network_exploits = { extended_active = false } do
        local ref = resource.antiaim.exploits
        local extended_side, extended_next=1,0
        function network_exploits:extended_yaw(cmd)
            self.extended_active=false
            local e=ref.extended_yaw
            if not e.enabled:get() then extended_next=0; return false end
            local me=entity.get_local_player()
            if not me or not entity.is_alive(me) or not buffer.enabled then return false end
            local move=entity.get_prop(me,'m_MoveType')
            if move==8 or move==9 then return false end
            if cmd.in_attack==1 or cmd.in_attack==true or cmd.in_attack2==1 or cmd.in_attack2==true or cmd.in_use==1 or cmd.in_use==true then return false end
            if manual_yaw:get()~=nil and not e.manual:get() then return false end
            local mode=e.side:get()
            if mode=='Left' then extended_side=-1
            elseif mode=='Right' then extended_side=1
            elseif globals.curtime()>=extended_next then
                extended_side=-extended_side
                extended_next=globals.curtime()+e.interval:get()/1000
            end
            buffer.yaw_offset=utils.normalize((buffer.yaw_offset or 0)+extended_side*e.amount:get(),-180,180)
            buffer.body_yaw='Static'
            buffer.body_yaw_offset=extended_side*e.body:get()
            buffer.freestanding_body_yaw=false
            self.extended_active=true
            return true
        end
        client.set_event_callback('paint',function()
            if ref.extended_yaw.enabled:get() and ref.extended_yaw.indicator:get() and network_exploits.extended_active then
                renderer.indicator(176,220,255,255,'EXT EXP '..(extended_side<0 and 'L' or 'R'))
            end
        end)
        client.set_event_callback('round_start',function() extended_side=1; extended_next=0; network_exploits.extended_active=false end)
    end
    local defensive = { } do
        local ref = resource.antiaim.defensive
        local previous_sim, previous_player, until_tick = nil, nil, 0
        local way3 = {90, 180, -90, 180, 90}
        local way5 = {90, 135, 180, 225, 270}
        local function reset() previous_sim=nil; previous_player=nil; until_tick=0 end
        client.set_event_callback('round_start', reset)
        client.set_event_callback('level_init', reset)
        client.set_event_callback('net_update_end', function()
            local me=entity.get_local_player()
            if not ref.enabled:get() or not me or not entity.is_alive(me) then reset(); return end
            local sim=entity.get_prop(me, 'm_flSimulationTime')
            if type(sim) ~= 'number' then return end
            if previous_player ~= me then previous_sim=nil; until_tick=0; previous_player=me end
            if previous_sim and sim < previous_sim then
                local delta=previous_sim-sim
                if delta <= 1 then
                    local ticks=math.max(0, math.min(64, toticks(delta-client.latency())))
                    until_tick=globals.tickcount()+ticks
                else
                    until_tick=0
                end
            end
            previous_sim=sim
        end)
        local function current_state()
            if not localplayer.is_onground then
                return localplayer.is_crouched and 'Air Crouch' or 'Air'
            end
            if localplayer.is_crouched then return 'Crouched' end
            if localplayer.is_moving then
                return software.is_slow_motion() and 'Slow Walk' or 'Moving'
            end
            return 'Standing'
        end
        function defensive:apply(cmd, blocked)
            if blocked or not ref.enabled:get() or not buffer.enabled then return end
            local me=entity.get_local_player()
            if not me or not entity.is_alive(me) then return end
            if not ((ref.mode:get('Double Tap') and software.is_double_tap_active())
                or (ref.mode:get('On Shot Anti Aim') and software.is_on_shot_antiaim_active())) then return end
            if not exploit.get().shift then return end
            local state_match=ref.state:get(current_state())
            local on_peek=not state_match and ref.state:get('On Peek')
            if not state_match and not on_peek then return end
            local weapon=entity.get_player_weapon(me)
            local info=weapon and csgo_weapons(weapon)
            if not info or info.is_revolver or info.type=='grenade' then return end
            if cmd.in_use==1 or cmd.in_use==true then return end
            if not on_peek then cmd.force_defensive=true end
            if globals.tickcount() > until_tick - 2 then return end
            if manual_yaw:get() ~= nil or buffer.freestanding then return end
            local pitch=ref.pitch:get()
            if pitch=='Zero' then buffer.pitch='Custom'; buffer.pitch_offset=0
            elseif pitch=='Up' then buffer.pitch='Up'; buffer.pitch_offset=0
            elseif pitch=='Up Switch' then buffer.pitch='Custom'; buffer.pitch_offset=-utils.random_int(45,60)
            elseif pitch=='Down Switch' then buffer.pitch='Custom'; buffer.pitch_offset=utils.random_int(45,60)
            elseif pitch=='Random' then buffer.pitch='Custom'; buffer.pitch_offset=utils.random_int(-89,89)
            else buffer.pitch='Default'; buffer.pitch_offset=0 end
            local mode=ref.yaw:get()
            local packets=localplayer.sent_packets or 0
            local side=packets%2==0 and 1 or -1
            local value=0
            if mode=='Sideways' then value=side*90+utils.random_int(-30,30)
            elseif mode=='Forward' then value=side*180+utils.random_int(-30,30)
            elseif mode=='Spinbot' then value=-180+(globals.tickcount()%9)*40+utils.random_int(-30,30)
            elseif mode=='3-Way' then value=way3[packets%5+1]+utils.random_int(-15,15)
            elseif mode=='5-Way' then value=way5[packets%5+1]+utils.random_int(-15,15)
            elseif mode=='Random' then value=utils.random_int(-180,180) end
            buffer.yaw='180'
            buffer.yaw_offset=utils.normalize(value,-180,180)
            buffer.yaw_left,buffer.yaw_right=0,0
            buffer.yaw_jitter,buffer.jitter_offset='Off',0
        end
    end
    local function update_antiaims(cmd)
        network_exploits.extended_active = false
        fakelag_clone:update(cmd)
        local me = entity.get_local_player()
        if me == nil then
            return
        end
        local team = builder.get_team(me)
        if team == nil then
            return
        end
        local active, items, state = builder:update(cmd, team)
        if antiaim_on_use:update(cmd, team) then
            return 'legit'
        end
        if manual_yaw:update(cmd, team) then
            return 'manual'
        end
        if avoid_backstab:update() then
            return 'backstab'
        end
        roll_aa:update(cmd, team)
        edge_yaw:update(cmd)
        freestanding:update(cmd, team)
        safe_head:update(cmd)
        warmup_round_end:update()
    end
    local function update_inverter()
        if exploit.get().shift then
            local delay = math.max(
                1, buffer.delay or 1
            )
            delay_ticks = delay_ticks + 1
            if delay_ticks < delay then
                return
            end
        end
        local should_invert = true
        if buffer.body_yaw == 'Jitter' then
            local chance = buffer.invert_chance or 100
            local roll = utils.random_int(0, 100)
            should_invert = (roll <= chance)
        end
        inverts = inverts + 1
        if should_invert then
            inverted = not inverted
        end
        delay_ticks = 0
    end
    local function update_yaw_offset()
        if buffer.yaw_left == nil or buffer.yaw_right == nil then
            return
        end
        local side = 0
        local body_yaw_offset = buffer.body_yaw_offset or 0
        if body_yaw_offset < 0 then
            side = -1
        elseif body_yaw_offset > 0 then
            side = 1
        else
            side = inverted and -1 or 1
        end
        local yaw = buffer.yaw_offset or 0
        if side < 0 then
            buffer.yaw_offset = yaw + buffer.yaw_left
        else
            buffer.yaw_offset = yaw + buffer.yaw_right
        end
    end
    local function update_yaw_jitter()
        if buffer.yaw_jitter == 'Offset' then
            local yaw = buffer.yaw_offset or 0
            local offset = buffer.jitter_offset
            buffer.yaw_jitter = 'Off'
            buffer.jitter_offset = 0
            buffer.yaw_offset = yaw + (inverted and offset or 0)
            return
        end
        if buffer.yaw_jitter == 'Center' then
            local yaw = buffer.yaw_offset or 0
            local offset = buffer.jitter_offset
            if not inverted then
                offset = -offset
            end
            buffer.yaw_jitter = 'Off'
            buffer.jitter_offset = 0
            buffer.yaw_offset = yaw + offset / 2
            return
        end
        if buffer.yaw_jitter == 'Skitter' then
            local index = inverts % #skitter
            local multiplier = skitter[index + 1]
            local yaw = buffer.yaw_offset or 0
            local offset = buffer.jitter_offset
            buffer.yaw_jitter = 'Off'
            buffer.jitter_offset = 0
            buffer.yaw_offset = yaw + (offset * multiplier)
            return
        end
        if buffer.yaw_jitter == 'Spin' then
            local time = globals.curtime() * 3
            local yaw = buffer.yaw_offset or 0
            local offset = buffer.jitter_offset
            buffer.yaw_jitter = 'Off'
            buffer.jitter_offset = 0
            buffer.yaw_offset = yaw + utils.lerp(
                -offset, offset, time % 1
            )
            return
        end
    end
    local function update_body_yaw()
        if buffer.body_yaw == 'Jitter' then
            local offset = buffer.body_yaw_offset
            if offset == 0 then
                offset = 1
            end
            if not inverted then
                offset = -offset
            end
            buffer.body_yaw = 'Static'
            buffer.body_yaw_offset = offset
        end
    end
    local function update_buffer(cmd)
        if cmd.chokedcommands == 0 then
            update_inverter()
        end
        update_body_yaw()
        update_yaw_jitter()
        update_yaw_offset()
    end
    local function on_shutdown()
        fakelag_clone:shutdown()
        buffer:unset()
    end
    local function on_pre_config_save()
        fakelag_clone:shutdown()
        buffer:unset()
    end
    local function on_setup_command(cmd)
        buffer:clear()
        buffer:unset()
        local protected_state = update_antiaims(cmd)
        if protected_state ~= 'legit' then
            dynamic_desync:update(cmd)
            update_buffer(cmd)
            network_exploits:extended_yaw(cmd)
        end
        defensive:apply(cmd, protected_state ~= nil)
        buffer:set()
    end
    utils.event_callback(
        'shutdown',
        on_shutdown
    )
    utils.event_callback(
        'pre_config_save',
        on_pre_config_save
    )
    utils.event_callback(
        'setup_command',
        on_setup_command
    )
end
local render do
    local changers do
        local aspect_ratio do
            local ref = resource.render.changers.aspect_ratio
            local r_aspectratio = cvar.r_aspectratio
            local function shutdown_aspect_ratio()
                r_aspectratio:set_raw_float(
                    tostring(r_aspectratio:get_string())
                )
            end
            local function on_shutdown()
                shutdown_aspect_ratio()
            end
            local function update_event_callbacks(value)
                if not value then
                    shutdown_aspect_ratio()
                end
                utils.event_callback(
                    'shutdown',
                    on_shutdown,
                    value
                )
            end
            local callbacks do
                local function on_value(item)
                    r_aspectratio:set_raw_float(
                        item:get() * 0.01
                    )
                end
                local function on_enabled(item)
                    local value = item:get()
                    if value then
                        ref.value:set_callback(on_value, true)
                    else
                        ref.value:unset_callback(on_value)
                    end
                    update_event_callbacks(value)
                end
                ref.enabled:set_callback(
                    on_enabled, true
                )
            end
        end
        local third_person do
            local ref=resource.render.changers.third_person
            local native={ui.reference('Visuals','Effects','Force third person (alive)')}
            local saved, distance, owned=nil,0,false
            local cvs={cvar.cam_idealdist,cvar.c_mindistance,cvar.c_maxdistance}
            local function write(cv,value)
                if cv then
                    if cv.set_raw_float then cv:set_raw_float(value) else cv:set_float(value) end
                end
            end
            local function restore()
                if not owned then return end
                if saved then for i=1,3 do if saved[i] then write(cvs[i],saved[i]) end end end
                override.unset(native[1])
                if native[2] then override.unset(native[2]) end
                owned=false; saved=nil; distance=0
            end
            local function update()
                if not ref.enabled:get() then restore(); return end
                if not owned then
                    saved={}
                    for i=1,3 do
                        if cvs[i] then saved[i]=tonumber(cvs[i]:get_string()) end
                    end
                    owned=true; distance=0
                end
                override.set(native[1],true)
                local me=entity.get_local_player()
                if not me or not entity.is_alive(me) then distance=0; return end
                local active=not native[2] or ui.get(native[2])==true
                if not active then distance=0; return end
                local target=ref.distance:get()
                local dt=math.min(0.1,math.max(0,globals.absoluteframetime()))
                local speed=2+ref.zoom_speed:get()*0.45
                distance=distance+(target-distance)*(1-math.exp(-speed*dt))
                if math.abs(target-distance)<0.05 then distance=target end
                write(cvar.c_mindistance,0)
                write(cvar.c_maxdistance,math.max(200,target))
                write(cvar.cam_idealdist,distance)
            end
            client.set_event_callback('pre_render',update)
            client.set_event_callback('shutdown',restore)
        end
        local viewmodel do
            local ref = resource.render.changers.viewmodel
            local cl_bobup = cvar.cl_bobup
            local cl_bobamt_lat = cvar.cl_bobamt_lat
            local cl_bobamt_vert = cvar.cl_bobamt_vert
            local cl_righthand = cvar.cl_righthand
            local viewmodel_fov = cvar.viewmodel_fov
            local viewmodel_offset_x = cvar.viewmodel_offset_x
            local viewmodel_offset_y = cvar.viewmodel_offset_y
            local viewmodel_offset_z = cvar.viewmodel_offset_z
            local scope_value = 0.0
            local viewmodel_scope_cache = { }
            local function restore_viewmodel_scope()
                for i = 1, #viewmodel_scope_cache do
                    local weapon_idx = viewmodel_scope_cache[i]
                    local weapon_info = csgo_weapons[weapon_idx]
                    weapon_info.raw.hide_view_model_zoomed = true
                end
            end
            local function update_viewmodel_scope(weapon_info)
                if not weapon_info.raw.hide_view_model_zoomed then
                    return
                end
                weapon_info.raw.hide_view_model_zoomed = false
                table.insert(viewmodel_scope_cache, weapon_info.idx)
            end
            local function get_weapon_info()
                local me = entity.get_local_player()
                if me == nil then
                    return nil
                end
                local weapon = entity.get_player_weapon(me)
                if weapon == nil then
                    return nil
                end
                return csgo_weapons(weapon)
            end
            local function get_viewmodel_offset()
                local me = entity.get_local_player()
                if me == nil or not entity.is_alive(me) then
                    return nil, nil, nil
                end
                local weapon = entity.get_player_weapon(me)
                if weapon == nil then
                    return nil, nil, nil
                end
                local weapon_info = csgo_weapons(weapon)
                if weapon_info == nil then
                    return nil, nil, nil
                end
                local x = ref.offset_x:get() * 0.1
                local y = ref.offset_y:get() * 0.1
                local z = ref.offset_z:get() * 0.1
                local is_viewmodel_in_scope = (
                    ref.options:get 'Scope down sight'
                    or ref.options:get 'Viewmodel in scope'
                )
                if ref.options:get 'Legacy animation' then
                    local velocity = vector(
                        entity.get_prop(me, 'm_vecVelocity')
                    )
                    local modifier = math.min(
                        1.0, velocity:length() / 300
                    )
                    cl_bobup:set_raw_int(0)
                    cl_bobamt_lat:set_raw_float(0)
                    cl_bobamt_vert:set_raw_float(0)
                    viewmodel_offset_y:set_raw_float(y)
                    viewmodel_offset_z:set_raw_float(z)
                    y = y + math.sin(globals.realtime() * 6) * modifier * 0.8
                    z = z + math.sin(globals.realtime() * 3) * modifier * 0.2
                end
                if ref.options:get 'Scope down sight' then
                    local is_scoped = entity.get_prop(
                        me, 'm_bIsScoped'
                    )
                    scope_value = motion.interp(
                        scope_value, is_scoped == 1, 0.05
                    )
                    x = utils.lerp(x, -4.75, scope_value)
                    y = utils.lerp(y, -5, scope_value)
                    z = utils.lerp(z, -2, scope_value)
                else
                    scope_value = 0
                end
                if is_viewmodel_in_scope then
                    update_viewmodel_scope(weapon_info)
                else
                    restore_viewmodel_scope()
                end
                return x, y, z
            end
            local function update_knife_hand(is_knife)
                local is_right = cl_righthand:get_string() == '1'
                if is_right then
                    cl_righthand:set_raw_int(is_knife and 0 or 1)
                else
                    cl_righthand:set_raw_int(is_knife and 1 or 0)
                end
            end
            local function shutdown_viewmodel()
                restore_viewmodel_scope()
                cl_bobup:set_float(tonumber(cl_bobup:get_string()))
                cl_bobamt_lat:set_float(tonumber(cl_bobamt_lat:get_string()))
                cl_bobamt_vert:set_float(tonumber(cl_bobamt_vert:get_string()))
                viewmodel_fov:set_float(tonumber(viewmodel_fov:get_string()))
                viewmodel_offset_x:set_float(tonumber(viewmodel_offset_x:get_string()))
                viewmodel_offset_y:set_float(tonumber(viewmodel_offset_y:get_string()))
                viewmodel_offset_z:set_float(tonumber(viewmodel_offset_z:get_string()))
                cl_righthand:set_int(cl_righthand:get_string() == '1' and 1 or 0)
            end
            local function on_shutdown()
                shutdown_viewmodel()
            end
            local function on_pre_render()
                local x, y, z = get_viewmodel_offset()
                if x == nil or y == nil or z == nil then
                    return
                end
                viewmodel_offset_x:set_raw_float(x)
                viewmodel_offset_y:set_raw_float(y)
                viewmodel_offset_z:set_raw_float(z)
            end
            local old_weapon_index = nil
            local function on_pre_render_knife(cmd)
                local weapon_info = get_weapon_info()
                if weapon_info == nil then
                    return
                end
                local weapon_index = weapon_info.idx
                if old_weapon_index ~= weapon_index then
                    old_weapon_index = weapon_index
                    update_knife_hand(weapon_info.type == 'knife')
                end
            end
            local function update_event_callbacks(value)
                if not value then
                    shutdown_viewmodel()
                    utils.event_callback(
                        'pre_render',
                        on_pre_render_knife,
                        false
                    )
                end
                utils.event_callback(
                    'shutdown',
                    on_shutdown,
                    value
                )
                utils.event_callback(
                    'pre_render',
                    on_pre_render,
                    value
                )
            end
            local callbacks do
                local function on_fov(item)
                    viewmodel_fov:set_raw_float(
                        item:get() * 0.1
                    )
                end
                local function on_options(item)
                    local value = item:get 'Opposite knife hand'
                    if value then
                        local weapon_info = get_weapon_info()
                        if weapon_info ~= nil then
                            update_knife_hand(weapon_info.type == 'knife')
                        end
                    else
                        cl_righthand:set_raw_int(cl_righthand:get_string() == '1' and 1 or 0)
                    end
                    utils.event_callback(
                        'pre_render',
                        on_pre_render_knife,
                        value
                    )
                end
                local function on_enabled(item)
                    local value = item:get()
                    if not value then
                        shutdown_viewmodel()
                    end
                    if value then
                        ref.fov:set_callback(on_fov, true)
                        ref.options:set_callback(on_options, true)
                    else
                        ref.fov:unset_callback(on_fov)
                        ref.options:unset_callback(on_options)
                    end
                    update_event_callbacks(value)
                end
                ref.enabled:set_callback(
                    on_enabled, true
                )
            end
        end
        local custom_scope do
            local ref = resource.render.changers.custom_scope
            local fov_ref
            do
                local ok, value = pcall(ui.reference, 'MISC', 'Miscellaneous', 'Override FOV')
                if ok then fov_ref = value end
            end
            local zoom, unscoped_fov = nil, nil
            client.set_event_callback('override_view', function(view)
                if not ref.enabled:get() or not ref.zoom:get() then
                    zoom, unscoped_fov = nil, nil
                    return
                end
                local me = entity.get_local_player()
                if not me or not entity.is_alive(me) or type(view.fov) ~= 'number' then
                    zoom, unscoped_fov = nil, nil
                    return
                end
                local weapon = entity.get_player_weapon(me)
                if not weapon then zoom = nil; return end
                local scoped_value = entity.get_prop(me, 'm_bIsScoped')
                local scoped = scoped_value == 1 or scoped_value == true
                if not scoped then unscoped_fov = view.fov end
                local configured
                if fov_ref then
                    local ok, value = pcall(ui.get, fov_ref)
                    if ok and type(value) == 'number' and value >= 30 then configured = value end
                end
                local base = unscoped_fov or configured or 90
                local level = entity.get_prop(weapon, 'm_zoomLevel') or 0
                local target = scoped and math.max(30, math.min(200,
                    base - ref.zoom_fov:get() - (level >= 2 and 45 or 30))) or view.fov
                if zoom == nil then zoom = scoped and base or view.fov end
                local dt = math.max(0, math.min(globals.frametime(), 0.1))
                local speed = 1.5 + ref.zoom_speed:get() * 0.6
                zoom = zoom + (target - zoom) * (1 - math.exp(-speed * dt))
                if math.abs(zoom - target) < 0.01 then zoom = target end
                view.fov = zoom
            end)
            local RESOLUTION = 1 / 1080
            local alpha = 0.0
            local animation_target, animation_from, animation_start = 0,0,0
            local function safe_gradient(x,y,w,h,r1,g1,b1,a1,r2,g2,b2,a2,horizontal)
                local reverse=(horizontal and w<0) or (not horizontal and h<0)
                if w<0 then x=x+w; w=-w end
                if h<0 then y=y+h; h=-h end
                if w<1 or h<1 then return end
                if reverse then
                    r1,r2,g1,g2,b1,b2,a1,a2=r2,r1,g2,g1,b2,b1,a2,a1
                end
                renderer.gradient(x,y,w,h,r1,g1,b1,a1,r2,g2,b2,a2,horizontal)
            end
            local function draw_gradient(x, y, w, h, r1, g1, b1, a1, r2, g2, b2, a2, horizontal)
                local fade = ref.start_fade:get() * 0.01 * 2
                if horizontal then
                    local half_w = math.floor(w * fade * 0.5)
                    safe_gradient(x, y, half_w, h, r2, g2, b2, a2, r1, g1, b1, a1, true)
                    safe_gradient(x + half_w, y, w - half_w, h, r1, g1, b1, a1, r2, g2, b2, a2, true)
                else
                    local half_h = math.floor(h * fade * 0.5)
                    safe_gradient(x, y, w, half_h, r2, g2, b2, a2, r1, g1, b1, a1, false)
                    safe_gradient(x, y + half_h, w, h - half_h, r1, g1, b1, a1, r2, g2, b2, a2, false)
                end
            end
            local function on_paint()
                if not ref.enabled:get() then
                    override.unset(software.visuals.effects.remove_scope_overlay)
                end
            end
            local function on_paint_ui()
                if not ref.enabled:get() then
                    alpha=0
                    return
                end
                local me = entity.get_local_player()
                if me == nil or not entity.is_alive(me) then
                    alpha=0
                    return
                end
                override.set(software.visuals.effects.remove_scope_overlay, true)
                local is_scoped = entity.get_prop(
                    me, 'm_bIsScoped'
                )
                local target=(is_scoped==1 or is_scoped==true) and 1 or 0
                local now=globals.realtime()
                if target~=animation_target then
                    animation_from=alpha
                    animation_start=now
                    animation_target=target
                end
                local duration=0.8-(ref.animation_speed:get()-1)/49*0.68
                local progress=math.max(0,math.min(1,(now-animation_start)/duration))
                local smooth=progress*progress*(3-2*progress)
                alpha=animation_from+(animation_target-animation_from)*smooth
                if alpha == 0.0 then
                    return
                end
                local screen = vector(
                    client.screen_size()
                )
                local center = screen * 0.5
                local col = color(ref.color:get())
                local offset = ref.offset:get() * screen.y * RESOLUTION
                local position = ref.position:get() * screen.y * RESOLUTION
                local eased=alpha*alpha*(3-2*alpha)
                offset = math.floor(offset*eased)
                position = math.floor(math.max(offset+1,position*eased))
                local delta = position - offset
                local color_a = col:clone()
                local color_b = col:clone()
                color_a.a = color_a.a * alpha
                color_b.a = 0
                local style = ref.style:get()
                if style == 'Rotated' then
                    local function draw_gradient_line(x1, y1, x2, y2, c1, c2)
                        local dx, dy = x2 - x1, y2 - y1
                        local length = math.sqrt(dx * dx + dy * dy)
                        local steps = math.max(1, math.floor(length))
                        for i = 0, steps - 1 do
                            local t = i / steps
                            local nt = (i + 1) / steps
                            local r = c1.r + (c2.r - c1.r) * t
                            local g = c1.g + (c2.g - c1.g) * t
                            local b = c1.b + (c2.b - c1.b) * t
                            local a = c1.a + (c2.a - c1.a) * t
                            local x = x1 + dx * t
                            local y = y1 + dy * t
                            local nx = x1 + dx * nt
                            local ny = y1 + dy * nt
                            renderer.line(
                                math.floor(x + 0.5), math.floor(y + 0.5),
                                math.floor(nx + 0.5), math.floor(ny + 0.5),
                                r, g, b, a
                            )
                        end
                    end
                    local inv_sqrt2 = 1 / math.sqrt(2)
                    local dirs = {
                        { -1, -1 },
                        {  1, -1 },
                        { -1,  1 },
                        {  1,  1 },
                    }
                    for i = 1, 4 do
                        local dx, dy = dirs[i][1], dirs[i][2]
                        if dx < 0 and ref.exclude:get 'Left' then goto continue end
                        if dx > 0 and ref.exclude:get 'Right' then goto continue end
                        if dy < 0 and ref.exclude:get 'Top' then goto continue end
                        if dy > 0 and ref.exclude:get 'Bottom' then goto continue end
                        local ux, uy = dx * inv_sqrt2, dy * inv_sqrt2
                        local x1 = center.x + ux * offset
                        local y1 = center.y + uy * offset
                        local x2 = center.x + ux * position
                        local y2 = center.y + uy * position
                        draw_gradient_line(x1, y1, x2, y2, color_a, color_b)
                        ::continue::
                    end
                else
                    local render_fn = style == 'New' and draw_gradient or safe_gradient
                    if not ref.exclude:get 'Top' then
                        render_fn(
                            center.x, center.y - offset + 1, 1, -delta,
                            color_a.r, color_a.g, color_a.b, color_a.a,
                            color_b.r, color_b.g, color_b.b, color_b.a,
                            false
                        )
                    end
                    if not ref.exclude:get 'Bottom' then
                        render_fn(
                            center.x, center.y + offset, 1, delta,
                            color_a.r, color_a.g, color_a.b, color_a.a,
                            color_b.r, color_b.g, color_b.b, color_b.a,
                            false
                        )
                    end
                    if not ref.exclude:get 'Left' then
                        render_fn(
                            center.x - offset + 1, center.y, -delta, 1,
                            color_a.r, color_a.g, color_a.b, color_a.a,
                            color_b.r, color_b.g, color_b.b, color_b.a,
                            true
                        )
                    end
                    if not ref.exclude:get 'Right' then
                        render_fn(
                            center.x + offset, center.y, delta, 1,
                            color_a.r, color_a.g, color_a.b, color_a.a,
                            color_b.r, color_b.g, color_b.b, color_b.a,
                            true
                        )
                    end
                end
            end
            utils.event_callback('paint', on_paint, true)
            utils.event_callback('paint', on_paint_ui, true)
        end
    end
    local user_interface do
        local watermark do
            local ref = resource.render.user_interface.watermark
            local STYLE_PRIORITY = { 'Glass', 'New', 'Gamesense' }
            local function active_style()
                local hud = resource.hud
                if hud and hud.enabled:get() and hud.parts:get('Watermark') then
                    local selected = hud.watermark_style:get()
                    if selected == 'Original Glass' then return 'Glass' end
                    if selected == 'Gamesense' or selected == 'New' then return selected end
                    return nil
                end
                local sel = { ref.select:get() }
                if #sel <= 1 then
                    return sel[1]
                end
                local pick
                for i = 1, #STYLE_PRIORITY do
                    for j = 1, #sel do
                        if sel[j] == STYLE_PRIORITY[i] then
                            pick = STYLE_PRIORITY[i]
                            break
                        end
                    end
                    if pick ~= nil then
                        break
                    end
                end
                pick = pick or sel[1]
                pcall(function()
                    ref.select:set({ pick })
                end)
                return pick
            end
            local gamesense = { } do
                local SCRIPT_NAME = script.name:lower()
                local colors = {
                    red = color(214, 170, 140, 255),
                    green = color(176, 220, 255, 255),
                    orange = color(244, 220, 150, 255)
                }
                local smoothed_fps = 0
                local smoothed_var = 0
                local smoothed_ping = 0
                local last_update_time = 0
                local function create_section(col, flags, text, shift_x, shift_y)
                    local section = { }
                    section.color = col
                    section.flags = flags
                    section.text = text
                    section.shift_x = shift_x or 0
                    section.shift_y = shift_y or 0
                    return section
                end
                local function get_fps_color(fps)
                    if fps < 60 then
                        return colors.red
                    end
                    if fps < 120 then
                        return colors.orange
                    end
                    return colors.green
                end
                local function get_var_color(var)
                    if var < 2 then
                        return colors.green
                    end
                    if var < 3 then
                        return colors.orange
                    end
                    return colors.red
                end
                local function get_ping_color(ping)
                    if ping < 40 then
                        return colors.green
                    end
                    if ping < 100 then
                        return colors.orange
                    end
                    return colors.red
                end
                local function get_kd_color(kd)
                    if kd > 2 then
                        return colors.green
                    end
                    if kd > 0 and kd < 1 then
                        return colors.red
                    end
                    return colors.orange
                end
                local function draw_shadow(x, y, w, h)
                    local center = math.floor(0.5 + w * 0.5)
                    local col_begin  = color(0, 0, 0, 0)
                    local col_finish = color(0, 0, 0, 100)
                    renderer.gradient(
                        x, y, center, h,
                        col_begin.r, col_begin.g, col_begin.b, col_begin.a,
                        col_finish.r, col_finish.g, col_finish.b, col_finish.a,
                        true
                    )
                    renderer.gradient(
                        x + center, y, center, h,
                        col_finish.r, col_finish.g, col_finish.b, col_finish.a,
                        col_begin.r, col_begin.g, col_begin.b, col_begin.a,
                        true
                    )
                end
                local function draw_outline(x, y, width, height)
                    local thickness = 1
                    local center = math.floor(0.5 + width * 0.5)
                    local col_center = color(0, 0, 0, 50)
                    local col_edge   = color(0, 0, 0, 0)
                    renderer.gradient(
                        x, y, center, thickness,
                        col_edge.r, col_edge.g, col_edge.b, col_edge.a,
                        col_center.r, col_center.g, col_center.b, col_center.a,
                        true
                    )
                    renderer.gradient(
                        x + center, y, center, thickness,
                        col_center.r, col_center.g, col_center.b, col_center.a,
                        col_edge.r, col_edge.g, col_edge.b, col_edge.a,
                        true
                    )
                    renderer.gradient(
                        x, y + height - thickness, center, thickness,
                        col_edge.r, col_edge.g, col_edge.b, col_edge.a,
                        col_center.r, col_center.g, col_center.b, col_center.a,
                        true
                    )
                    renderer.gradient(
                        x + center, y + height - thickness, center, thickness,
                        col_center.r, col_center.g, col_center.b, col_center.a,
                        col_edge.r, col_edge.g, col_edge.b, col_edge.a,
                        true
                    )
                end
                function gamesense.paint_ui()
                    if active_style() ~= 'Gamesense' then
                        return
                    end
                    local time = globals.realtime()
                    if time - last_update_time > 0.5 then
                        smoothed_fps  = math.floor(0.5 + 1 / globals.frametime())
                        smoothed_var  = math.floor(0.5 + globalvars.absoluteframestarttimestddev * 1000)
                        smoothed_ping = math.floor(0.5 + client.latency() * 1000)
                        last_update_time = time
                    end
                    local col_white = color(194, 194, 194, 255)
                    local col_accent = color(ref.accent_color:get())
                    local list, count = { }, 0 do
                        if ref.display:get 'Logo' then
                            local col_gs_w = color(255, 255, 255, 255)
                            local col_gs = color(147, 197, 76, 255)
                            table.insert(list, {
                                create_section(col_gs_w, '', 'game'),
                                create_section(col_gs, '', 'sense')
                            })
                        end
                        if ref.display:get 'Username' then
                            table.insert(list, {
                                create_section(col_white, '', script.user)
                            })
                        end
                        if ref.display:get 'FPS' then
                            table.insert(list, {
                                create_section(get_fps_color(smoothed_fps), '', tostring(smoothed_fps)),
                                create_section(col_white, '-', 'FPS', 1, 2)
                            })
                        end
                        if ref.display:get 'Frametime variance' then
                            table.insert(list, {
                                create_section(get_var_color(smoothed_var), '', tostring(smoothed_var)),
                                create_section(col_white, '-', 'VAR', 1, 2)
                            })
                        end
                        if ref.display:get 'Ping' then
                            table.insert(list, {
                                create_section(get_ping_color(smoothed_ping), '', tostring(smoothed_ping)),
                                create_section(col_white, '-', 'PING', 1, 2)
                            })
                        end
                        if ref.display:get 'Speed' then
                            table.insert(list, {
                                create_section(col_white, '', math.floor(localplayer.velocity:length())),
                                create_section(col_white, '-', 'SPEED', 1, 2)
                            })
                        end
                        if ref.display:get 'K/D ratio' then
                            local kd = utils.get_player_kd(
                                entity.get_local_player()
                            )
                            if kd ~= nil then
                                table.insert(list, {
                                    create_section(get_kd_color(kd), '', string.format('%.1f', kd)),
                                    create_section(col_white, '-', 'K/D', 1, 2)
                                })
                            end
                        end
                        if ref.display:get 'Clock' then
                            table.insert(list, {
                                create_section(col_white, '', string.format(
                                    '%02d:%02d:%02d', client.system_time()
                                ))
                            })
                        end
                        count = #list
                    end
                    local measures = { }
                    local max_width = 0
                    local max_height = 0
                    for i = 1, count do
                        local data = list[i]
                        local sizes = { }
                        for j = 1, #data do
                            local section = data[j]
                            local text_size = vector(
                                renderer.measure_text(
                                    section.flags,
                                    section.text
                                )
                            )
                            max_width = max_width + text_size.x + section.shift_x
                            max_height = math.max(max_height, text_size.y)
                            sizes[j] = text_size
                        end
                        if i ~= count then
                            max_width = max_width + 12
                        end
                        measures[i] = sizes
                    end
                    local pos_variant = ref.position:get()
                    local total_width = max_width
                    local extra_margin  = 15
                    local height        = 20
                    local width         = total_width + extra_margin
                    local screen_size   = vector(client.screen_size())
                    local offset_border = 5
                    local x_pos = offset_border
                    local y_pos = offset_border
                    if pos_variant == 'Top-right' then
                        x_pos = screen_size.x - width - offset_border
                        y_pos = offset_border
                    end
                    if pos_variant == 'Top-center' then
                        x_pos = (screen_size.x - width) / 2
                        y_pos = offset_border
                    end
                    if pos_variant == 'Bottom-center' then
                        x_pos = (screen_size.x - width) / 2
                        y_pos = screen_size.y - height - offset_border
                    end
                    local wm_ox, wm_oy = drag_layout.offset('watermark')
                    drag_layout.begin_frame('watermark')
                    drag_layout.track(
                        'watermark', x_pos + wm_ox, y_pos + wm_oy, width, height
                    )
                    x_pos = x_pos + wm_ox
                    y_pos = y_pos + wm_oy
                    local gradient_offset = 10
                    local grad_left     = x_pos - gradient_offset
                    local grad_right    = x_pos + width + gradient_offset
                    local grad_width    = grad_right - grad_left
                    draw_shadow(grad_left, y_pos, grad_width, height)
                    draw_outline(grad_left, y_pos, grad_width, height)
                    local draw_x = x_pos + 5
                    local draw_y = y_pos + (height / 2)
                    local offset = 0
                    for i = 1, count do
                        local data = list[i]
                        local sizes = measures[i]
                        for j = 1, #data do
                            local section = data[j]
                            local text_size = sizes[j]
                            local text_color = section.color
                            renderer.text(
                                draw_x + offset + section.shift_x, draw_y - 6 + section.shift_y,
                                text_color.r, text_color.g, text_color.b, text_color.a,
                                section.flags, nil, section.text
                            )
                            offset = offset + text_size.x
                        end
                        offset = offset + 12
                    end
                end
            end
            local new = { } do
                local H = 40
                local PAD = 12
                local GAP = 6
                local ICON = 14
                local AVATAR = 30
                local ico_raw = {
                    user  = "iVBORw0KGgoAAAANSUhEUgAAAA4AAAAOCAYAAAAfSC3RAAAACXBIWXMAAAsTAAALEwEAmpwYAAAAjUlEQVR4nK3SvQkCQRAG0LMBUbAAFS4XUy1Fe7EPxcyfUq4RDTXS9MnCgYsu3Ah+MDDBPFg+tqr+GdTYtFNH0RwP76R9FoFn3zlFYFOATQTuC3AXgRNcM3TBuBO2eIg1VmkPoQyP0kSPlzjinj31hgMWJdBLBRRK+cw23eZwgGcAps/QLxUy7ZjfiirlBRljKcmxOAaTAAAAAElFTkSuQmCC",
                    fps   = "iVBORw0KGgoAAAANSUhEUgAAAA4AAAAOCAYAAAAfSC3RAAAACXBIWXMAAAsTAAALEwEAmpwYAAAAcElEQVR4nOWSMQqAMAxFCw6Cg1OX4iC4O4gXcPAq7YUcpKd9EqiYoYMZnPwQyM/P275zXwsYgQnoLNDMo0MHA7ADG9BUwFWBWQenChYLmFUgTwFIZYIFjMpHC5iUT38HfamTTAv0yssut9v715Wr6QJiYqmSoSEP8wAAAABJRU5ErkJggg==",
                    ping  = "iVBORw0KGgoAAAANSUhEUgAAAA4AAAAOCAYAAAAfSC3RAAAACXBIWXMAAAsTAAALEwEAmpwYAAAAjElEQVR4nGNgGLTg////+f///1/1////6f///xcgVhP/f1SQgksh3////wOhGMQWRdOYjUvjMiRFS0nRuB9J0X6sGv///6/3////N1CBQ////2ckVmMWmqAIsRqz0QRFidWYgiYICvqdSPwdWKMDFJnQSAVFbi40cKygIQvCllCxPKiaaSCDiE45VAMA4hN8SgjuVMkAAAAASUVORK5CYII=",
                    loss  = "iVBORw0KGgoAAAANSUhEUgAAAA4AAAAOCAYAAAAfSC3RAAAACXBIWXMAAAsTAAALEwEAmpwYAAAA10lEQVR4nK3SPUoDQBiE4eQU/pAqRSCdhYqNIDba5QJ6BS9gZ6+dhQfwCCnS6QG0kngDhZSCrY8MfpFVCCbgwMCw+72ws7udzn8L43gVoI8tTMvJ/UXDXZzi0ZduGjA5esBJZufQGu791HUDJre6CxNwUgsfuMVOnWBaTt6tvcxEk4C9OuIRNnGFiwZMvsQGjmu213Y8xKzpuF2ed5zVTPf3BQ3wiheMcF4e1Vr2Botud4j1epKncnLWhn+9Yzqn21n5+bvTEp9gD294x/5SUAMfxCtBy+gT/N9u6lmkdZEAAAAASUVORK5CYII=",
                    clock = "iVBORw0KGgoAAAANSUhEUgAAAA4AAAAOCAYAAAAfSC3RAAAACXBIWXMAAAsTAAALEwEAmpwYAAAAzElEQVR4nK2SQQ6CMBBFWekxRG9hDLpy7QrW4plYWMGQeBj1AHoUdPnMT4ak1gYX2uQnzHReO/NpkvxrASvgCFyAM9AAyyFgDJyADnDA1uQs16omBgq6AROL15J9p7bXxtrreshyleTFqdVkPqiZ9sFhlQ9a7gDUfuIKlBGwCXI7mfYN3ABPoBgCZbmLGFYYnFtcq12/ILPBpxE4B+bADHgAi7BA/0mWpxFY0F0mhnv9AxCsm+VeaVJ7uknOjz7AoG3NrOcmCXxv75f1AuUNNMS82KlpAAAAAElFTkSuQmCC",
                    empty = "iVBORw0KGgoAAAANSUhEUgAAAA4AAAAOCAYAAAAfSC3RAAAACXBIWXMAAAsTAAALEwEAmpwYAAABA0lEQVR4nIXSOU5DQRAE0C8v54B7mCUhI8AII5GAxe7LwHlYAt+DFBAfCHFA9lBb/dHo24aJZqa7pmuqqsI6BlUu9LGJc5zlvlu1F7Ywwx5O8YIad3jEO55xsgy8j298YoROUevkXTx20wbu4LqZvPByNe+JL73huLno4glHOfkv8Chpd+Ownf/oFbRny8BJO3o34jDBtNWwiy8Ml4AfQvHYXMRhhWCz9mTc47JKn+pSyaJpWIKTat1Q7aV3oxWCDAufD1OcflMcp9Rr/4DD53G7eJvgg1YAglFYdZUhWbQqYpVUQvIQYYoPvKbSzeTfbJfgCEQIFgGPNEWW5x5nfRBf+gHbOZ9a/7oVCwAAAABJRU5ErkJggg==",
                    sqrt  = "iVBORw0KGgoAAAANSUhEUgAAAA4AAAAOCAYAAAAfSC3RAAAACXBIWXMAAAsTAAALEwEAmpwYAAAAmUlEQVR4nM3QMQ4BQRQG4G01NgoaHdFqtEq1zgE0XIALqFxA4wYah3AHN9CQaEgUIj7ZZIolWUYh8SeTTF7mS/43SfKXQRujcIYox6AyDp4ziIEz3NBBBWkMquGEZdGDJnrovswXuKBeBDe5/uMwa+GK+btKKRpY4xzuKxyzvWJ2qmKPLe6YfkQ53A+VdyhFw4An2Wd9hX6eB259snjhlCxcAAAAAElFTkSuQmCC",
                }
                local icos = { }
                local icos_loaded = false
                local function load_icos()
                    if icos_loaded then
                        return
                    end
                    icos_loaded = true
                    for key, b64 in pairs(ico_raw) do
                        local ok, data = pcall(base64.decode, b64)
                        if ok and data then
                            local ok2, tex = pcall(renderer.load_png, data, 14, 14)
                            if ok2 then
                                icos[key] = tex
                            end
                        end
                    end
                end
                local function render_rec(x, y, w, h, radius, color)
                    if w <= 0 or h <= 0 then
                        return
                    end
                    radius = math.min(w / 2, h / 2, radius)
                    local r, g, b, a = color[1], color[2], color[3], color[4]
                    renderer.rectangle(x, y + radius, w, h - radius * 2, r, g, b, a)
                    renderer.rectangle(x + radius, y, w - radius * 2, radius, r, g, b, a)
                    renderer.rectangle(x + radius, y + h - radius, w - radius * 2, radius, r, g, b, a)
                    renderer.circle(x + radius, y + radius, r, g, b, a, radius, 180, 0.25)
                    renderer.circle(x - radius + w, y + radius, r, g, b, a, radius, 90, 0.25)
                    renderer.circle(x - radius + w, y - radius + h, r, g, b, a, radius, 0, 0.25)
                    renderer.circle(x + radius, y - radius + h, r, g, b, a, radius, -90, 0.25)
                end
                local function draw_bg(x, y, w, h)
                    render_rec(x, y, w, h, math.floor(h / 2), { 10, 10, 10, 150 })
                end
                local function draw_ico(name, x, y, a, r, g, b)
                    local tex = icos[name]
                    if not tex or a <= 0 then
                        return
                    end
                    renderer.texture(tex, x, y, ICON, ICON, r or 255, g or 255, b or 255, a, 'f')
                end
                local function measure(flags, text)
                    return renderer.measure_text(flags, text) or 0
                end
                local function lerp(a, b, t)
                    if t < 0 then t = 0 elseif t > 1 then t = 1 end
                    return a + (b - a) * t
                end
                local nc = { ok = false }
                pcall(function()
                    nc.GetNetChannelInfo = vtable_bind('engine.dll', 'VEngineClient014', 78, 'void*(__thiscall*)(void*)')
                    nc.GetAvgLoss = vtable_thunk(11, 'float(__thiscall*)(void*, int)')
                    nc.get_remote_framerate = vtable_thunk(25, 'void(__thiscall*)(void*, float*, float*, float*)')
                    nc.ok = nc.GetNetChannelInfo ~= nil
                end)
                local cache = {
                    fps = 0,
                    ping = 0,
                    var = 0,
                    loss = 0,
                    timeout = 0,
                    name = '',
                    clock = '00:00:00',
                    last = 0,
                    avatar = nil,
                    avatar_tried = false
                }
                local anim = { }
                local function ensure_anim(id)
                    local a = anim[id]
                    if a == nil then
                        a = { a = 0, w = 0 }
                        anim[id] = a
                    end
                    return a
                end
                local function update_metrics()
                    local now = globals.realtime()
                    if now - cache.last < 0.25 then
                        return
                    end
                    cache.last = now
                    local ft = globals.absoluteframetime()
                    if ft <= 0 then
                        ft = 0.001
                    end
                    cache.fps = math.floor(1 / ft + 0.5)
                    cache.var = math.floor(ft * 1000 + 0.5)
                    cache.loss = 0
                    cache.ping = 0
                    cache.timeout = 0
                    pcall(function()
                        local lp = entity.get_local_player()
                        local pr = entity.get_player_resource()
                        if lp and pr then
                            cache.ping = entity.get_prop(pr, 'm_iPing', lp) or 0
                        end
                    end)
                    if cache.ping == 0 then
                        pcall(function()
                            cache.ping = math.floor(client.latency() * 1000 + 0.5)
                        end)
                    end
                    if nc.ok then
                        pcall(function()
                            local info = nc.GetNetChannelInfo()
                            if info == nil then
                                return
                            end
                            if nc.get_remote_framerate then
                                local d0 = ffi.new('float[1]')
                                local d1 = ffi.new('float[1]')
                                local d2 = ffi.new('float[1]')
                                nc.get_remote_framerate(info, d0, d1, d2)
                                cache.var = math.floor((d1[0] or 0) * 1000 + 0.5)
                            end
                            if nc.GetAvgLoss then
                                local outgoing = nc.GetAvgLoss(info, 0) or 0
                                local incoming = nc.GetAvgLoss(info, 1) or 0
                                cache.loss = math.floor((outgoing + incoming) * 100 + 0.5)
                            end
                        end)
                    end
                    pcall(function()
                        local h, m, s = client.system_time()
                        cache.clock = string.format('%02d:%02d:%02d', h or 0, m or 0, s or 0)
                    end)
                    local name = script.user
                    pcall(function()
                        local lp = entity.get_local_player()
                        if lp then
                            local n = entity.get_player_name(lp)
                            if n and n ~= '' then
                                name = n
                            end
                        end
                    end)
                    cache.name = name or ''
                    pcall(function()
                        local ack = globals.commandack()
                        local last = globals.lastoutgoingcommand()
                        local choke = globals.chokedcommands()
                        local frozen = globals.servertickcount()
                        local score = 0
                        if (last - ack) > 48 then
                            score = score + 1
                        end
                        if frozen == 0 then
                            score = score + 2
                        end
                        if choke > 20 then
                            score = score + 1
                        end
                        cache.timeout = score >= 3 and 1 or 0
                    end)
                    if not cache.avatar_tried then
                        cache.avatar_tried = true
                        pcall(function()
                            local xuid = panorama.open().MyPersonaAPI.GetXuid()
                            cache.avatar = images.get_steam_avatar(xuid, 64)
                        end)
                    end
                end
                local ORDER = {
                    'branding',
                    'username',
                    'clock',
                    'fps',
                    'ping',
                    'var',
                    'loss',
                    'timeout'
                }
                local function paint_inner()
                    load_icos()
                    update_metrics()
                    local ar, ag, ab, aa = ref.accent_color:get()
                    aa = aa or 255
                    local function on(key)
                        return ref.display:get(key)
                    end
                    local vis = {
                        branding = on('Logo'),
                        username = on('Username') and cache.name ~= '',
                        clock    = on('Clock'),
                        fps      = on('FPS'),
                        ping     = on('Ping'),
                        var      = on('Frametime variance'),
                        loss     = on('Loss') and cache.loss > 0,
                        timeout  = on('Timeout') and cache.timeout > 0,
                        avatar   = on('Avatar') and cache.avatar ~= nil
                    }
                    local brand_name = 'Radiant'
                    local fps_str = tostring(cache.fps)
                    local ping_str = tostring(cache.ping)
                    local var_str = tostring(cache.var)
                    local loss_str = tostring(cache.loss) .. '%'
                    local function ico_w(has)
                        return has and (ICON + 4) or 0
                    end
                    local target = {
                        branding = measure('b', brand_name),
                        username = ico_w(icos.user) + measure('b', cache.name),
                        clock    = ico_w(icos.clock) + measure('b', cache.clock),
                        fps      = ico_w(icos.fps) + measure('b', fps_str),
                        ping     = ico_w(icos.ping) + measure('b', ping_str),
                        var      = ico_w(icos.sqrt) + measure('b', var_str),
                        loss     = ico_w(icos.loss) + measure('b', loss_str),
                        timeout  = ico_w(icos.empty) + measure('b', 'timeout'),
                        avatar   = AVATAR + 10
                    }
                    local dt = math.min(1, (globals.frametime() or 0.015) * 14)
                    local widths = { }
                    local alphas = { }
                    local any = false
                    local function step(id)
                        local st = ensure_anim(id)
                        local want = vis[id] and 1 or 0
                        st.a = lerp(st.a, want, dt)
                        st.w = lerp(st.w, vis[id] and target[id] or 0, dt)
                        if st.a < 0.01 then st.a = 0 end
                        if st.w < 0.5 then st.w = 0 end
                        widths[id] = st.w
                        alphas[id] = st.a * (aa / 255)
                        if st.w > 0.5 then
                            any = true
                        end
                    end
                    for i = 1, #ORDER do
                        step(ORDER[i])
                    end
                    step('avatar')
                    if not any then
                        return
                    end
                    local inner = 0
                    local order_shown = 0
                    if widths.avatar > 0.5 then
                        inner = inner + widths.avatar
                    end
                    for i = 1, #ORDER do
                        local id = ORDER[i]
                        if widths[id] > 0.5 then
                            inner = inner + widths[id]
                            order_shown = order_shown + 1
                        end
                    end
                    local gaps = math.max(0, order_shown - 1)
                    local total_w = math.floor(PAD * 2 + inner + GAP * gaps)
                    local sw, sh = client.screen_size()
                    local x, y
                    if ref.position:get() == 'Bottom-center' then
                        x = math.floor((sw - total_w) * 0.5)
                        y = sh - H - 20
                    elseif ref.position:get() == 'Top-center' then
                        x = math.floor((sw - total_w) * 0.5)
                        y = 10
                    else
                        x = sw - total_w - 10
                        y = 10
                    end
                    local wm_ox, wm_oy = drag_layout.offset('watermark')
                    drag_layout.begin_frame('watermark')
                    drag_layout.track('watermark', x + wm_ox, y + wm_oy, total_w, H)
                    x = x + wm_ox
                    y = y + wm_oy
                    draw_bg(x, y, total_w, H)
                    local ty = math.floor(y + (H - 12) / 2) - 1
                    local iy = math.floor(y + (H - ICON) / 2)
                    local function col_ok(bad)
                        if bad then
                            return 246, 178, 140
                        end
                        return 255, 255, 255
                    end
                    local function paint_text_block(id, bx, icon_name, value, bad)
                        local a = math.floor(alphas[id] * 255)
                        if a <= 0 then
                            return
                        end
                        local cx = bx
                        local ir, ig, ib = ar, ag, ab
                        if bad then
                            ir, ig, ib = 246, 178, 140
                        end
                        if icon_name and icos[icon_name] then
                            draw_ico(icon_name, cx, iy, a, ir, ig, ib)
                            cx = cx + ICON + 4
                        end
                        local vr, vg, vb = col_ok(bad)
                        renderer.text(cx, ty, vr, vg, vb, a, 'b', 0, value)
                    end
                    local cursor = x + total_w - PAD
                    if widths.avatar > 0.5 then
                        local w = widths.avatar
                        local bx = cursor - w
                        local a = math.floor(alphas.avatar * 255)
                        if cache.avatar and a > 0 then
                            pcall(function()
                                cache.avatar:draw(
                                    bx + 5, y + 5, AVATAR, AVATAR,
                                    255, 255, 255, a, 'f'
                                )
                            end)
                        end
                        cursor = bx
                    end
                    local order_seen = false
                    local function take(id)
                        if widths[id] <= 0.5 then
                            return
                        end
                        if order_seen then
                            cursor = cursor - GAP
                        end
                        order_seen = true
                        local w = widths[id]
                        local bx = cursor - w
                        local a = math.floor(alphas[id] * 255)
                        if id == 'branding' then
                            local nw = measure('b', brand_name)
                            renderer.text(bx, ty, ar, ag, ab, a, 'b', 0, brand_name)
                        elseif id == 'username' then
                            paint_text_block(id, bx, 'user', cache.name, false)
                        elseif id == 'clock' then
                            paint_text_block(id, bx, 'clock', cache.clock, false)
                        elseif id == 'fps' then
                            paint_text_block(id, bx, 'fps', fps_str, cache.fps < 60)
                        elseif id == 'ping' then
                            paint_text_block(id, bx, 'ping', ping_str, cache.ping > 80)
                        elseif id == 'var' then
                            paint_text_block(id, bx, 'sqrt', var_str, cache.var > 3)
                        elseif id == 'loss' then
                            paint_text_block(id, bx, 'loss', loss_str, cache.loss > 0)
                        elseif id == 'timeout' then
                            paint_text_block(id, bx, 'empty', 'timeout', true)
                        end
                        cursor = bx
                    end
                    for i = 1, #ORDER do
                        take(ORDER[i])
                    end
                end
                function new.paint_ui()
                    if active_style() ~= 'New' then
                        return
                    end
                    paint_inner()
                end
            end
            local glass = { } do
                local H = 30
                local PAD = 12
                local GAP = 9
                local RADIUS = 13
                local FLAGS = 'b'
                local cache = {
                    last = 0,
                    fps = 0,
                    ping = 0,
                    var = 0,
                    speed = 0,
                    kd = nil,
                    name = '',
                    clock = '00:00:00',
                    avatar = nil,
                    avatar_tried = false
                }
                local function round_rect(x, y, w, h, radius, r, g, b, a)
                    if w <= 0 or h <= 0 or a <= 0 then
                        return
                    end
                    radius = math.min(radius, w / 2, h / 2)
                    renderer.rectangle(x, y + radius, w, h - radius * 2, r, g, b, a)
                    renderer.rectangle(x + radius, y, w - radius * 2, radius, r, g, b, a)
                    renderer.rectangle(x + radius, y + h - radius, w - radius * 2, radius, r, g, b, a)
                    renderer.circle(x + radius, y + radius, r, g, b, a, radius, 180, 0.25)
                    renderer.circle(x + w - radius, y + radius, r, g, b, a, radius, 90, 0.25)
                    renderer.circle(x + w - radius, y + h - radius, r, g, b, a, radius, 0, 0.25)
                    renderer.circle(x + radius, y + h - radius, r, g, b, a, radius, -90, 0.25)
                end
                local function update_metrics()
                    local now = globals.realtime()
                    if now - cache.last < 0.25 then
                        return
                    end
                    cache.last = now
                    local ft = globals.absoluteframetime()
                    if not ft or ft <= 0 then
                        ft = globals.frametime()
                    end
                    if ft and ft > 0 then
                        cache.fps = math.floor(1 / ft + 0.5)
                        cache.var = math.floor(ft * 1000 + 0.5)
                    end
                    cache.ping = 0
                    pcall(function()
                        cache.ping = math.floor(client.latency() * 1000 + 0.5)
                    end)
                    pcall(function()
                        local lp = entity.get_local_player()
                        local pr = entity.get_player_resource()
                        if lp and pr then
                            cache.ping = entity.get_prop(pr, 'm_iPing', lp) or cache.ping
                            cache.kd = utils.get_player_kd(lp)
                        end
                        if lp then
                            local n = entity.get_player_name(lp)
                            if n and n ~= '' then
                                cache.name = n
                            end
                            cache.speed = math.floor(localplayer.velocity:length())
                        end
                    end)
                    pcall(function()
                        local h, m, s = client.system_time()
                        cache.clock = string.format('%02d:%02d:%02d', h or 0, m or 0, s or 0)
                    end)
                    if not cache.avatar_tried then
                        cache.avatar_tried = true
                        pcall(function()
                            local xuid = panorama.open().MyPersonaAPI.GetXuid()
                            cache.avatar = images.get_steam_avatar(xuid, 32)
                        end)
                    end
                end
                local function measure(text)
                    return renderer.measure_text(FLAGS, text) or 0
                end
                function glass.paint_ui()
                    if active_style() ~= 'Glass' then
                        return
                    end
                    update_metrics()
                    local ar, ag, ab = ref.accent_color:get()
                    local sections = { }
                    local function add(text, r, g, b, a)
                        if text == nil or text == '' then
                            return
                        end
                        sections[#sections + 1] = {
                            text = text,
                            w = measure(text),
                            r = r, g = g, b = b,
                            a = a or 255
                        }
                    end
                    if ref.display:get 'Logo' then
                        add(string.lower(script.name), ar, ag, ab, 255)
                    end
                    if ref.display:get 'Username' then
                        add(cache.name, 255, 255, 255, 255)
                    end
                    if ref.display:get 'FPS' then
                        local r, g, b
                        if cache.fps < 60 then
                            r, g, b = 246, 178, 140
                        elseif cache.fps < 120 then
                            r, g, b = 244, 220, 150
                        else
                            r, g, b = 235, 238, 245
                        end
                        add(tostring(cache.fps), r, g, b, 255)
                        add('fps', 150, 156, 168, 255)
                    end
                    if ref.display:get 'Frametime variance' then
                        local r, g, b
                        if cache.var < 2 then
                            r, g, b = 235, 238, 245
                        elseif cache.var < 3 then
                            r, g, b = 244, 220, 150
                        else
                            r, g, b = 246, 178, 140
                        end
                        add(tostring(cache.var), r, g, b, 255)
                        add('var', 150, 156, 168, 255)
                    end
                    if ref.display:get 'Ping' then
                        local r, g, b
                        if cache.ping < 40 then
                            r, g, b = 235, 238, 245
                        elseif cache.ping < 100 then
                            r, g, b = 244, 220, 150
                        else
                            r, g, b = 246, 178, 140
                        end
                        add(tostring(cache.ping), r, g, b, 255)
                        add('ping', 150, 156, 168, 255)
                    end
                    if ref.display:get 'Speed' then
                        add(tostring(cache.speed), 235, 238, 245, 255)
                        add('speed', 150, 156, 168, 255)
                    end
                    if ref.display:get 'K/D ratio' and cache.kd ~= nil then
                        add(string.format('%.1f', cache.kd), 235, 238, 245, 255)
                        add('k/d', 150, 156, 168, 255)
                    end
                    if ref.display:get 'Clock' then
                        add(cache.clock, 235, 238, 245, 255)
                    end
                    if #sections == 0 then
                        return
                    end
                    local show_avatar = ref.display:get 'Avatar' and cache.avatar ~= nil
                    local content_w = 0
                    for i = 1, #sections do
                        content_w = content_w + sections[i].w
                        if i > 1 then
                            content_w = content_w + GAP
                        end
                    end
                    local avatar_w = show_avatar and (H - 12 + GAP) or 0
                    local total_w = math.floor(PAD * 2 + content_w + avatar_w)
                    local sw, sh = client.screen_size()
                    local x, y
                    if ref.position:get() == 'Bottom-center' then
                        x = math.floor((sw - total_w) * 0.5)
                        y = sh - H - 20
                    elseif ref.position:get() == 'Top-center' then
                        x = math.floor((sw - total_w) * 0.5)
                        y = 10
                    else
                        x = sw - total_w - 10
                        y = 10
                    end
                    local wm_ox, wm_oy = drag_layout.offset('watermark')
                    drag_layout.begin_frame('watermark')
                    drag_layout.track('watermark', x + wm_ox, y + wm_oy, total_w, H)
                    x = x + wm_ox
                    y = y + wm_oy
                    if renderer.blur ~= nil then
                        pcall(renderer.blur, x, y, total_w, H, 255, RADIUS)
                    end
                    round_rect(x, y, total_w, H, RADIUS, 135, 135, 140, 36)
                    round_rect(x + 1, y + 1, total_w - 2, H - 2, RADIUS - 1, 14, 15, 18, 215)
                    renderer.rectangle(x + RADIUS, y, math.max(0, total_w - RADIUS * 2), 1, ar, ag, ab, 110)
                    local ty = math.floor(y + (H - 12) * 0.5)
                    local cursor = x + PAD
                    for i = 1, #sections do
                        local s = sections[i]
                        renderer.text(cursor, ty, s.r, s.g, s.b, s.a, FLAGS, 0, s.text)
                        cursor = cursor + s.w + GAP
                    end
                    if show_avatar then
                        local size = H - 12
                        local ax = x + total_w - PAD - size
                        local ay = y + 6
                        pcall(function()
                            cache.avatar:draw(ax, ay, size, size, 255, 255, 255, 255, 'f')
                        end)
                    end
                end
            end
        end
        local hud_lists do
            local ref = resource.render.user_interface.hud_lists
            local icons = { }
            local function load_icon(svg)
                if renderer.load_svg == nil then return nil end
                local ok, texture = pcall(renderer.load_svg, svg, 11, 11)
                return ok and texture or nil
            end
            icons.hotkeys = load_icon([=[<svg xmlns="http://www.w3.org/2000/svg" width="24" height="24" viewBox="0 0 24 24" fill="none">
                <path fill="none" d="M8 3H7C6.46957 3 5.96086 3.21071 5.58579 3.58579C5.21071 3.96086 5 4.46957 5 5V10C5 10.5304 4.78929 11.0391 4.41421 11.4142C4.03914 11.7893 3.53043 12 3 12C3.53043 12 4.03914 12.2107 4.41421 12.5858C4.78929 12.9609 5 13.4696 5 14V19C5 20.1 5.9 21 7 21H8" stroke="white" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/>
                <path fill="none" d="M16 21H17C17.5304 21 18.0391 20.7893 18.4142 20.4142C18.7893 20.0391 19 19.5304 19 19V14C19 12.9 19.9 12 21 12C20.4696 12 19.9609 11.7893 19.5858 11.4142C19.2107 11.0391 19 10.5304 19 10V5C19 4.46957 18.7893 3.96086 18.4142 3.58579C18.0391 3.21071 17.5304 3 17 3H16" stroke="white" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/>
            </svg>]=])
            icons.spectators = load_icon([=[<svg width="24" height="24" viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg">
                <path fill="none" d="M21 21L16.66 16.66" stroke="white" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/>
                <path fill="none" d="M11 19C15.4183 19 19 15.4183 19 11C19 6.58172 15.4183 3 11 3C6.58172 3 3 6.58172 3 11C3 15.4183 6.58172 19 11 19Z" stroke="white" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/>
            </svg>]=])
            local HEADER_H, ROW_H = 32, 16
            local MIN_W = 124
            local alpha = { hotkeys = 0, spectators = 0 }
            local history = { hotkeys = { }, spectators = { } }
            local drag = {
                hotkeys = { x = nil, y = nil, w = MIN_W, h = 40, dragging = false },
                spectators = { x = nil, y = nil, w = MIN_W, h = 40, dragging = false },
                active = nil
            }
            local function get_native(paths)
                for i = 1, #paths do
                    local path = paths[i]
                    local ok, first, second, third = pcall(ui.reference, path[1], path[2], path[3])
                    if ok and first ~= nil then
                        local entry = { }
                        local refs = { first, second, third }
                        for j = 1, 3 do
                            local item = refs[j]
                            if item ~= nil then
                                local typed, kind = pcall(ui.type, item)
                                kind = typed and kind or ''
                                if kind == 'hotkey' then entry.hotkey = item
                                elseif kind == 'slider' then entry.slider = item
                                elseif kind == 'checkbox' then entry.box = item end
                            end
                        end
                        if entry.box == nil and entry.hotkey == nil then
                            if entry.slider ~= nil then return nil end
                            entry.box = first
                        end
                        return entry
                    end
                end
                return nil
            end
            local bind_specs = {
                { name = 'Double tap', paths = {{'Rage', 'Aimbot', 'Double tap'}} },
                { name = 'On shot anti-aim', paths = {{'AA', 'Other', 'On shot anti-aim'}} },
                { name = 'Min. damage', paths = {
                    {'Rage', 'Aimbot', 'Minimum damage override'},
                    {'Rage', 'Other', 'Minimum damage override'}
                } },
                { name = 'Slow motion', paths = {{'AA', 'Other', 'Slow motion'}} },
                { name = 'Force body aim', paths = {
                    {'Rage', 'Aimbot', 'Force body aim'}, {'Rage', 'Other', 'Force body aim'}
                } },
                { name = 'Force safe points', paths = {
                    {'Rage', 'Aimbot', 'Force safe point'},
                    {'Rage', 'Aimbot', 'Force safe points'},
                    {'Rage', 'Other', 'Force safe point'}
                } },
                { name = 'Freestanding', custom = 'freestanding', paths = {
                    {'AA', 'Anti-aimbot angles', 'Freestanding'}
                } },
                { name = 'Manual', custom = 'manual' },
                { name = 'Quick peek assist', paths = {
                    {'Rage', 'Other', 'Quick peek assist'},
                    {'Rage', 'Aimbot', 'Quick peek assist'}
                } },
                { name = 'Duck peek assist', paths = {
                    {'Rage', 'Other', 'Duck peek assist'}
                } },
                { name = 'Ping spike', paths = {
                    {'Misc', 'Miscellaneous', 'Ping spike'},
                    {'Misc', 'Miscellaneous', 'Fake latency'}
                } },
                { name = 'Edge yaw', custom = 'edge_yaw' },
                { name = 'Roll AA', custom = 'roll_aa' }
            }
            for i = 1, #bind_specs do
                local spec = bind_specs[i]
                if spec.paths ~= nil then spec.control = get_native(spec.paths) end
            end
            local next_resolve = 0
            local function read_control(control)
                if control == nil then return false, nil end
                if control.box ~= nil then
                    local ok, enabled = pcall(ui.get, control.box)
                    if not ok or not enabled then return false, nil end
                end
                if control.hotkey ~= nil then
                    local ok, active = pcall(ui.get, control.hotkey)
                    if not ok or not active then return false, nil end
                end
                local value = 'active'
                if control.slider ~= nil then
                    local ok, amount = pcall(ui.get, control.slider)
                    if ok and amount ~= nil then value = tostring(amount) end
                end
                return true, value
            end
            local function read_custom(spec)
                if spec.custom == 'freestanding' then
                    local ok, active = pcall(software.is_freestanding)
                    if ok then return active == true, 'active' end
                    return read_control(spec.control)
                elseif spec.custom == 'manual' then
                    local ok, direction = pcall(function()
                        return antiaim.manual_yaw:get()
                    end)
                    return ok and direction ~= nil, direction ~= nil and tostring(direction) or nil
                elseif spec.custom == 'edge_yaw' or spec.custom == 'roll_aa' then
                    local hotkeys = resource.antiaim and resource.antiaim.hotkeys
                    local control = hotkeys and hotkeys[spec.custom]
                    if control == nil then return false, nil end
                    local ok, active = pcall(function()
                        return control.enabled:get() and control.hotkey:get()
                    end)
                    return ok and active == true, 'active'
                end
                return read_control(spec.control)
            end
            local function collect_binds()
                local rows = { }
                local now = globals.realtime()
                if now >= next_resolve then
                    next_resolve = now + 5
                    for i = 1, #bind_specs do
                        local spec = bind_specs[i]
                        if spec.paths ~= nil and spec.control == nil then
                            spec.control = get_native(spec.paths)
                        end
                    end
                end
                for i = 1, #bind_specs do
                    local spec = bind_specs[i]
                    local active, value
                    if spec.custom ~= nil then
                        active, value = read_custom(spec)
                    else
                        active, value = read_control(spec.control)
                    end
                    if active then
                        rows[#rows + 1] = {
                            id = spec.name, name = spec.name, value = value or 'active'
                        }
                    end
                end
                return rows
            end
            local function collect_spectators()
                local rows = { }
                local me = entity.get_local_player()
                if me == nil then return rows end
                local ok = pcall(function()
                    local target = me
                    local observer = entity.get_prop(me, 'm_hObserverTarget')
                    local mode = entity.get_prop(me, 'm_iObserverMode')
                    if observer ~= nil and (mode == 4 or mode == 5) then
                        target = observer
                    end
                    for ent = 1, 64 do
                        if ent ~= me and entity.get_classname(ent) == 'CCSPlayer' then
                            local watched = entity.get_prop(ent, 'm_hObserverTarget')
                            local spectating = entity.get_prop(ent, 'm_iObserverMode')
                            if watched == target and (spectating == 4 or spectating == 5) then
                                local name = entity.get_player_name(ent)
                                if type(name) == 'string' and name ~= '' then
                                    if #name > 36 then name = name:sub(1, 33) .. '...' end
                                    rows[#rows + 1] = { id = ent, name = name }
                                end
                            end
                        end
                    end
                end)
                if not ok then return { } end
                return rows
            end
            local function animate_rows(cache, visible)
                local seen, rows = { }, { }
                for i = 1, #visible do
                    local row = visible[i]
                    local key = tostring(row.id)
                    local item = cache[key]
                    if item == nil then
                        item = { alpha = 0 }
                        cache[key] = item
                    end
                    item.name, item.value, item.order = row.name, row.value, i
                    seen[key] = true
                end
                for key, item in pairs(cache) do
                    item.alpha = motion.interp(item.alpha, seen[key] and 1 or 0, 0.15)
                    if not seen[key] and item.alpha < 0.01 then
                        cache[key] = nil
                    else
                        rows[#rows + 1] = item
                    end
                end
                table.sort(rows, function(a, b)
                    if a.order ~= b.order then return a.order < b.order end
                    return a.name < b.name
                end)
                return rows
            end
            local function round_rect(x, y, w, h, radius, r, g, b, a)
                if w <= 0 or h <= 0 or a <= 0 then return end
                radius = math.min(radius, w / 2, h / 2)
                renderer.rectangle(x, y + radius, w, h - radius * 2, r, g, b, a)
                renderer.rectangle(x + radius, y, w - radius * 2, radius, r, g, b, a)
                renderer.rectangle(x + radius, y + h - radius, w - radius * 2, radius, r, g, b, a)
                renderer.circle(x + radius, y + radius, r, g, b, a, radius, 180, 0.25)
                renderer.circle(x + w - radius, y + radius, r, g, b, a, radius, 90, 0.25)
                renderer.circle(x + w - radius, y + h - radius, r, g, b, a, radius, 0, 0.25)
                renderer.circle(x + radius, y + h - radius, r, g, b, a, radius, -90, 0.25)
            end
            local function draw_glass(x, y, w, h, accent, a)
                if a <= 0.01 then return end
                if renderer.blur ~= nil then
                    pcall(renderer.blur, x, y, w, h, a, 12)
                end
                round_rect(x, y, w, h, 12, 135, 135, 140, math.floor(36 * a))
                round_rect(x + 1, y + 1, w - 2, h - 2, 11,
                    14, 15, 18, math.floor(210 * a))
                renderer.rectangle(x + 12, y, math.max(0, w - 24), 1,
                    accent[1], accent[2], accent[3], math.floor(110 * a))
            end
            local function text_width(text)
                return renderer.measure_text('', text or '') or 0
            end
            local function accent_color()
                local item = resource.general and resource.general.accent_from
                if item ~= nil then
                    local ok, r, g, b = pcall(item.get, item)
                    if ok and type(r) == 'number' and type(g) == 'number'
                        and type(b) == 'number' then return { r, g, b } end
                end
                return { 244, 220, 150 }
            end
            local function draw_panel(state, title, rows, icon, fade, accent)
                if fade <= 0.01 then return end
                local w, x, y = state.w, state.x, state.y
                local opacity = math.floor(255 * fade)
                local header_y, header_w = y + 4, w - 8
                local total = 0
                for i = 1, #rows do total = total + rows[i].alpha end
                if total > 0.01 then
                    local body_y = y + 32
                    local body_h = 10 + math.floor(ROW_H * total + 0.5)
                    draw_glass(x + 4, body_y, header_w, body_h, accent, fade)
                    local offset = 0
                    for i = 1, #rows do
                        local row = rows[i]
                        local row_alpha = math.floor(opacity * row.alpha + 0.5)
                        local ty = body_y + 5 + math.floor(offset)
                        renderer.text(x + 16, ty, 245, 245, 245, row_alpha, '', 0, row.name)
                        if row.value ~= nil then
                            local state_w = text_width(row.value)
                            renderer.text(x + w - 16 - state_w, ty,
                                180, 180, 185, math.floor(row_alpha * 0.78),
                                '', 0, row.value)
                        end
                        offset = offset + ROW_H * row.alpha
                    end
                end
                draw_glass(x + 4, header_y, header_w, HEADER_H, accent, fade)
                local title_w = text_width(title)
                local has_icon = icon ~= nil and renderer.texture ~= nil
                local content_w = title_w + (has_icon and 14 or 0)
                local left = math.floor(x + (w - content_w) / 2)
                if has_icon then
                    renderer.texture(icon, left, header_y + 10, 11, 11,
                        accent[1], accent[2], accent[3], opacity)
                    left = left + 14
                end
                renderer.text(left, header_y + 9, 255, 255, 255, opacity, '', 0, title)
            end
            local function apply_saved_pos(state, saved)
                if type(saved) ~= 'table' then return end
                if type(saved.x) ~= 'number' or type(saved.y) ~= 'number' then return end
                if saved.x ~= saved.x or saved.y ~= saved.y then return end
                state.x, state.y = saved.x, saved.y
            end
            pcall(function()
                local saved = database.read('radiant_hud_lists_pos')
                if type(saved) == 'table' then
                    apply_saved_pos(drag.hotkeys, saved.keybinds)
                    apply_saved_pos(drag.spectators, saved.spectators)
                end
            end)
            local function save_positions()
                if drag.hotkeys.x == nil or drag.spectators.x == nil then return end
                pcall(database.write, 'radiant_hud_lists_pos', {
                    keybinds = { x = drag.hotkeys.x, y = drag.hotkeys.y },
                    spectators = { x = drag.spectators.x, y = drag.spectators.y }
                })
            end
            local function clamp_panel(state, sw, sh)
                state.x = math.max(0, math.min(state.x, math.max(0, sw - state.w)))
                state.y = math.max(0, math.min(state.y, math.max(0, sh - state.h)))
            end
            local function handle_drag(state, key, mx, my, down, menu_open, sw, sh)
                clamp_panel(state, sw, sh)
                if not menu_open then
                    if state.dragging then
                        state.dragging = false
                        drag.active = nil
                        save_positions()
                    end
                    return
                end
                local inside = mx >= state.x + 4 and mx <= state.x + state.w - 4
                    and my >= state.y + 4 and my <= state.y + 4 + HEADER_H
                if down and (drag.active == key or (drag.active == nil and inside)) then
                    if not state.dragging then
                        state.dragging = true
                        drag.active = key
                        state.dx, state.dy = mx - state.x, my - state.y
                    end
                    state.x, state.y = mx - state.dx, my - state.dy
                    clamp_panel(state, sw, sh)
                elseif state.dragging then
                    state.dragging = false
                    drag.active = nil
                    save_positions()
                end
            end
            local last_spectator_scan = -1
            local cached_spectators = { }
            local function paint_impl()
                local sw, sh = client.screen_size()
                if type(sw) ~= 'number' or type(sh) ~= 'number'
                    or sw < 640 or sh < 480 then return end
                local menu_open = ui.is_menu_open()
                local playing = entity.get_local_player() ~= nil
                local hud=resource.hud
                local show_hotkeys = hud.enabled:get() and hud.parts:get('Keybinds') and hud.keybinds_style:get()=='Radiant' and (menu_open or playing)
                local show_spectators = hud.enabled:get() and hud.parts:get('Spectators') and hud.spectators_style:get()=='Radiant' and (menu_open or playing)
                alpha.hotkeys = motion.interp(alpha.hotkeys, show_hotkeys and 1 or 0, 0.15)
                alpha.spectators = motion.interp(alpha.spectators,
                    show_spectators and 1 or 0, 0.15)
                local binds = show_hotkeys and collect_binds() or { }
                if show_spectators and globals.realtime() - last_spectator_scan > 0.12 then
                    cached_spectators = collect_spectators()
                    last_spectator_scan = globals.realtime()
                end
                local spectators = show_spectators and cached_spectators or { }
                local bind_rows = animate_rows(history.hotkeys, binds)
                local spec_rows = animate_rows(history.spectators, spectators)
                if drag.hotkeys.x == nil then
                    drag.hotkeys.x, drag.hotkeys.y = 350, 300
                end
                if drag.spectators.x == nil then
                    drag.spectators.x, drag.spectators.y = 200, 300
                end
                local mx, my, down = 0, 0, false
                if menu_open then
                    local ok, px, py = pcall(ui.mouse_position)
                    if ok and type(px) == 'number' and type(py) == 'number' then
                        mx, my = px, py
                    end
                    local pressed, value = pcall(client.key_state, 0x01)
                    down = pressed and (value == true or value == 1)
                end
                local accent = accent_color()
                local function display(key, title, rows)
                    local state = drag[key]
                    local w = math.max(MIN_W, text_width(title) + (icons[key] and 14 or 0) + 32)
                    local total = 0
                    for i = 1, #rows do
                        local row = rows[i]
                        local value_w = row.value and text_width(row.value) + 10 or 0
                        w = math.max(w, text_width(row.name) + value_w + 36)
                        total = total + row.alpha
                    end
                    w = math.min(sw - 16, w)
                    state.w = math.max(w, math.floor(motion.interp(state.w, w, 0.15) + 0.5))
                    state.h = 40 + (total > 0.01 and 4 + math.floor(total * ROW_H + 0.5) or 0)
                    handle_drag(state, key, mx, my, down, menu_open, sw, sh)
                    draw_panel(state, title, rows, icons[key], alpha[key], accent)
                end
                if alpha.spectators > 0.01 then
                    display('spectators', 'Radiant Spectators', spec_rows)
                end
                if alpha.hotkeys > 0.01 then
                    display('hotkeys', 'Radiant Keybinds', bind_rows)
                end
            end
            local warned = false
            local function on_paint_ui()
                local ok, err = pcall(paint_impl)
                if not ok and not warned then
                    warned = true
                    client.error_log('radiant: HUD lists -> ' .. tostring(err))
                end
            end
            utils.event_callback('paint_ui', on_paint_ui, true)
        end
        local indicators do
            local ref = resource.render.user_interface.indicators
            local on_paint_ui do
                local TITLE_NAME = script.name:upper()
                local stars = {
                    { '-', 'вњЁ', 0, 0, 0.1 },
                    { '-', 'вњЁ', -3, 5, 1.3 },
                    { '+', 'в‹†', -9, -16, 0.4 },
                    { '-', 'вњЁ', -1, -1, 0.2 },
                    { '+', 'в‹†', -3, -10, 1.5 },
                    { '+', 'в‹†', -6, -15, 0.7 },
                }
                local alpha_value = 0.0
                local align_value = 0.0
                local baim_value = 0.0
                local dt_value = 0.0
                local osaa_value = 0.0
                local charge_value = 0.0
                local function is_grenade(weapon)
                    local weapon_info = csgo_weapons(weapon)
                    if weapon_info == nil then
                        return false
                    end
                    return weapon_info.type == 'grenade'
                end
                local function get_state()
                    local manual_yaw = antiaim.manual_yaw:get()
                    if manual_yaw ~= nil then
                        local str = manual_yaw:upper()
                        return string.format(
                            'MANUAL %s', str
                        )
                    end
                    if software.is_freestanding() then
                        return 'FREESTAND'
                    end
                    if not localplayer.is_onground then
                        if localplayer.is_crouched then
                            return 'AIR-CROUCH'
                        end
                        return 'AIR'
                    end
                    if localplayer.is_crouched then
                        if localplayer.is_moving then
                            return 'CROUCH-MOVE'
                        end
                        return 'CROUCH'
                    end
                    if localplayer.is_moving then
                        if software.is_slow_motion() then
                            return 'SLOWING'
                        end
                        return 'MOVING'
                    end
                    return 'STANDING'
                end
                local function draw_stars(position, r1, g1, b1, a1, r2, g2, b2, a2)
                    local time = -globals.realtime()
                    local x, y = position.x + 4, position.y
                    local sizes, len = { }, #stars
                    local width, height = 0, 0
                    for i = 1, len do
                        local data = stars[i]
                        local measure = vector(
                            renderer.measure_text(data[1], data[2])
                        )
                        width = width + (measure.x + data[3])
                        height = math.max(height, measure.y + data[4])
                        sizes[i] = measure
                    end
                    x = round(x - (width * 0.5) * (1 - align_value))
                    local pct = 0.0
                    local div = 1 / (len - 1)
                    local style = ref.style:get()
                    for i = 1, len do
                        local star = stars[i]
                        local size = sizes[i]
                        local flags = star[1]
                        local text = star[2]
                        local offset_x = star[3]
                        local offset_y = star[4]
                        local phase = star[5]
                        local phase_value = math.sin(time * phase) do
                            phase_value = phase_value * 0.5 + 0.5
                            phase_value = phase_value * 0.5 + 0.3
                        end
                        if style == 'Default' then
                            text = text_anims.gradient(
                                text, (time + pct) * 1.25,
                                r1, g1, b1, a1,
                                r2, g2, b2, a2
                            )
                        end
                        if style == 'Cosmic' then
                            text = text_anims.cosmic(
                                text, (time + pct) * 0.5,
                                0.5, 0.4, 1.0, 0.5
                            )
                        end
                        renderer.text(
                            x + offset_x, y + offset_y,
                            200, 200, 200, a1 * phase_value,
                            flags, nil, text
                        )
                        x = x + size.x + offset_x
                        pct = pct + div
                    end
                    position.y = position.y + height * 0.5
                end
                local function draw_state(position, r, g, b, a, alpha)
                    local text, flags = get_state(), '-'
                    local measure = vector(
                        renderer.measure_text(flags, text)
                    )
                    local x, y = position.x, position.y do
                        x = round(x - (measure.x * 0.5) * (1 - align_value))
                    end
                    renderer.text(x, y, r, g, b, a * alpha, flags, nil, text)
                    position.y = position.y + round(measure.y)
                end
                local function draw_title(position, r1, g1, b1, a1, r2, g2, b2, a2)
                    local text, flags = TITLE_NAME, '-'
                    local measure = vector(
                        renderer.measure_text(flags, text)
                    )
                    local time = -globals.realtime()
                    local style = ref.style:get()
                    if style == 'Default' then
                        text = text_anims.gradient(
                            text, time * 1.25,
                            r1, g1, b1, a1,
                            r2, g2, b2, a2
                        )
                    end
                    if style == 'Cosmic' then
                        text = text_anims.cosmic(
                            text, time * 0.5,
                            0.5, 0.4, 1.0, 0.5
                        )
                    end
                    local x, y = position.x, position.y do
                        x = round(x - (measure.x * 0.5) * (1 - align_value))
                    end
                    renderer.text(x, y, r1, g1, b1, a1, flags, nil, text)
                    position.y = position.y + measure.y
                end
                local function draw_double_tap(position, r, g, b, a, value, alpha)
                    local text, flags = 'DT', '-'
                    local measure = vector(
                        renderer.measure_text(flags, text)
                    )
                    local x, y = position.x, position.y do
                        x = round(x - (measure.x * 0.5) * (1 - align_value))
                    end
                    r = utils.lerp(255, r, charge_value)
                    g = utils.lerp(0, g, charge_value)
                    b = utils.lerp(50, b, charge_value)
                    a = a * value * alpha
                    renderer.text(x, y, r, g, b, a, flags, nil, text)
                    position.y = position.y + round(measure.y * value)
                end
                local function draw_onshot_antiaim(position, r, g, b, a, value, alpha)
                    local text, flags = 'OSAA', '-'
                    local measure = vector(
                        renderer.measure_text(flags, text)
                    )
                    local x, y = position.x, position.y do
                        x = round(x - (measure.x * 0.5) * (1 - align_value))
                    end
                    a = a * value * alpha
                    renderer.text(x, y, r, g, b, a, flags, nil, text)
                    position.y = position.y + round(measure.y * value)
                end
                local function draw_body_aim(position, r, g, b, a, value, alpha)
                    local text, flags = 'BODY', '-'
                    local measure = vector(
                        renderer.measure_text(flags, text)
                    )
                    local x, y = position.x, position.y do
                        x = round(x - (measure.x * 0.5) * (1 - align_value))
                    end
                    a = a * value * alpha
                    renderer.text(x, y, r, g, b, a, flags, nil, text)
                    position.y = position.y + round(measure.y * value)
                end
                local function update_values(me)
                    local is_alive = entity.is_alive(me)
                    local is_scoped = entity.get_prop(me, 'm_bIsScoped') == 1
                    local is_shifting = exploit.get().shift
                    local is_double_tap = software.is_double_tap_active()
                    local is_onshot_aa = software.is_on_shot_antiaim_active()
                    local is_force_baim_override = ui.get(
                        software.ragebot.aimbot.force_body_aim
                    )
                    local alpha_target = 0.0
                    if is_alive then
                        alpha_target = 1.0
                        local weapon = entity.get_player_weapon(me)
                        if is_scoped or (weapon ~= nil and is_grenade(weapon)) then
                            alpha_target = 0.5
                        end
                    end
                    alpha_value = motion.interp(alpha_value, alpha_target, 0.05)
                    align_value = motion.interp(align_value, is_scoped, 0.05)
                    baim_value = motion.interp(baim_value, is_force_baim_override, 0.05)
                    dt_value = motion.interp(dt_value, is_double_tap, 0.05)
                    osaa_value = motion.interp(osaa_value, is_onshot_aa, 0.05)
                    charge_value = motion.interp(charge_value, is_shifting, 0.05)
                end
                local function draw_indicators()
                    local screen = vector(
                        client.screen_size()
                    )
                    local position = screen * 0.5
                    local r1, g1, b1, a1 = ref.accent_color:get()
                    local r2, g2, b2, a2 = ref.secondary_color:get()
                    if r2==50 and g2==50 and b2==50 then r2,g2,b2=145,196,235 end
                    position.x = position.x - 1
                    position.x = position.x + math.floor(0.5 + 10 * align_value)
                    position.y = position.y + ref.offset:get()
                    a1 = a1 * alpha_value
                    a2 = a2 * alpha_value
                    draw_title(position, r1, g1, b1, a1, r2, g2, b2, a2)
                    if ref.select:get 'State' then
                        draw_state(position, 250, 250, 250, 125, alpha_value)
                    end
                    if ref.select:get 'Double tap' then
                        draw_double_tap(position, 250, 250, 250, 175, dt_value, alpha_value)
                    end
                    if ref.select:get 'Hide shots' then
                        draw_onshot_antiaim(position, 250, 250, 250, 175, osaa_value, alpha_value)
                    end
                    if ref.select:get 'Body aim' then
                        draw_body_aim(position, 250, 250, 250, 175, baim_value, alpha_value)
                    end
                end
                function on_paint_ui()
                    local me = entity.get_local_player()
                    if me == nil then
                        return
                    end
                    update_values(me)
                    if alpha_value > 0 then
                        draw_indicators()
                    end
                end
            end
            local callbacks do
                local function on_enabled(item)
                    local value = item:get()
                    utils.event_callback(
                        'paint_ui',
                        on_paint_ui,
                        value
                    )
                end
                ref.enabled:set_callback(
                    on_enabled, true
                )
            end
        end
        local manual_arrows do
            local ref = resource.antiaim.hotkeys.manual_yaw
            local COLOR_DISABLED = color(0, 0, 0, 127)
            local function on_draw_classic()
                local me = entity.get_local_player()
                if me == nil or not entity.is_alive(me) then
                    return
                end
                local screen_size = vector(
                    client.screen_size()
                )
                local center = screen_size * 0.5
                local col = color(ref.arrows_color:get())
                local manual = antiaim.manual_yaw:get()
                local padding = ref.arrows_offset:get()
                if manual == 'left' then
                    local text = ''
                    local text_size = vector(
                        renderer.measure_text('+', text)
                    )
                    local text_pos = vector(
                        center.x - text_size.x - padding + 1,
                        center.y - text_size.y * 0.5 - 4.5
                    )
                    renderer.text(text_pos.x, text_pos.y, col.r, col.g, col.b, col.a, '+', nil, text)
                end
                if manual == 'right' then
                    local text = ''
                    local text_size = vector(
                        renderer.measure_text('+', text)
                    )
                    local text_pos = vector(
                        center.x + padding,
                        center.y - text_size.y * 0.5 - 4.5
                    )
                    renderer.text(text_pos.x, text_pos.y, col.r, col.g, col.b, col.a, '+', nil, text)
                end
            end
            local function on_draw_modern()
                local me = entity.get_local_player()
                if me == nil or not entity.is_alive(me) then
                    return
                end
                local screen_size = vector(
                    client.screen_size()
                )
                local center = screen_size * 0.5
                local col = color(ref.arrows_color:get())
                local manual = antiaim.manual_yaw:get()
                local padding = ref.arrows_offset:get()
                if manual == 'left' then
                    local text = '⮜'
                    local text_size = vector(
                        renderer.measure_text('+', text)
                    )
                    local text_pos = vector(
                        center.x - text_size.x - padding + 1,
                        center.y - text_size.y * 0.5 - 1
                    )
                    renderer.text(text_pos.x, text_pos.y, col.r, col.g, col.b, col.a, '+', nil, text)
                end
                if manual == 'right' then
                    local text = '⮞'
                    local text_size = vector(
                        renderer.measure_text('+', text)
                    )
                    local text_pos = vector(
                        center.x + padding,
                        center.y - text_size.y * 0.5 - 1
                    )
                    renderer.text(text_pos.x, text_pos.y, col.r, col.g, col.b, col.a, '+', nil, text)
                end
            end
            local function on_draw_teamskeet()
                local me = entity.get_local_player()
                if me == nil or not entity.is_alive(me) then
                    return
                end
                local screen_size = vector(
                    client.screen_size()
                )
                local center = screen_size * 0.5
                local width = 2
                local height = 18
                local gap = 2
                local peak = math.floor(height * 0.75)
                local padding = ref.arrows_offset:get()
                local manual = antiaim.manual_yaw:get()
                local body_yaw = antiaim.buffer.body_yaw_offset or 0
                local is_left_desync = body_yaw < 0
                local is_right_desync = body_yaw > 0
                local color_arrows = color(ref.arrows_color:get())
                local color_desync = color(ref.desync_color:get())
                do
                    local position = center - vector(padding, 0)
                    local rect_size = vector(width, height)
                    local rect_pos = position - vector(rect_size.x, rect_size.y * 0.5)
                    local rect_color = is_left_desync and color_desync or COLOR_DISABLED
                    local poly_color = manual == 'left' and color_arrows or COLOR_DISABLED
                    renderer.rectangle(rect_pos.x, rect_pos.y, rect_size.x, rect_size.y, rect_color:unpack())
                    position.x = position.x - (rect_size.x + gap)
                    local point_0 = vector(position.x, position.y - height * 0.5)
                    local point_1 = vector(position.x, position.y + height * 0.5)
                    local point_2 = vector(position.x - peak, position.y)
                    renderer.triangle(
                        point_0.x, point_0.y,
                        point_1.x, point_1.y,
                        point_2.x, point_2.y,
                        poly_color:unpack()
                    )
                end
                do
                    local position = center + vector(padding + 1, 0)
                    local rect_size = vector(width, height)
                    local rect_pos = position - vector(0, rect_size.y * 0.5)
                    local rect_color = is_right_desync and color_desync or COLOR_DISABLED
                    local poly_color = manual == 'right' and color_arrows or COLOR_DISABLED
                    renderer.rectangle(rect_pos.x, rect_pos.y, rect_size.x, rect_size.y, rect_color:unpack())
                    position.x = position.x + (rect_size.x + gap)
                    local point_0 = vector(position.x, position.y - height * 0.5)
                    local point_1 = vector(position.x, position.y + height * 0.5)
                    local point_2 = vector(position.x + peak, position.y)
                    renderer.triangle(
                        point_0.x, point_0.y,
                        point_1.x, point_1.y,
                        point_2.x, point_2.y,
                        poly_color:unpack()
                    )
                end
            end
            local function update_event_callbacks(value)
                utils.event_callback(
                    'paint_ui',
                    on_draw_classic,
                    value == 'Classic'
                )
                utils.event_callback(
                    'paint_ui',
                    on_draw_modern,
                    value == 'Modern'
                )
                utils.event_callback(
                    'paint_ui',
                    on_draw_teamskeet,
                    value == 'Teamskeet'
                )
            end
            local callbacks do
                local function on_manual_arrows(item)
                    update_event_callbacks(item:get())
                end
                local function on_enabled(item)
                    local value = item:get()
                    if not value then
                        update_event_callbacks(nil)
                    end
                    if value then
                        ref.manual_arrows:set_callback(on_manual_arrows, true)
                    else
                        ref.manual_arrows:unset_callback(on_manual_arrows)
                    end
                end
                ref.enabled:set_callback(
                    on_enabled, true
                )
            end
        end
        local console_color do
            local ref = resource.render.user_interface.console_color
            local ConsoleIsVisible = vtable_bind(
                'engine.dll', 'VEngineClient014', 11, 'bool(__thiscall*)(void*)'
            )
            local materials do
                materials = { }
                local list = {
                    'vgui_white',
                    'vgui/hud/800corner1',
                    'vgui/hud/800corner2',
                    'vgui/hud/800corner3',
                    'vgui/hud/800corner4'
                }
                for i = 1, #list do
                    materials[i] = materialsystem.find_material(list[i])
                end
            end
            local function update(r, g, b, a)
                for i = 1, #materials do
                    local material = materials[i]
                    material:alpha_modulate(a)
                    material:color_modulate(r, g, b)
                end
            end
            local function on_shutdown()
                update(255, 255, 255, 255)
            end
            local function on_pre_render()
                if not ConsoleIsVisible() then
                    update(255, 255, 255, 255)
                else
                    update(ref.color:get())
                end
            end
            local function update_event_callbacks(value)
                if not value then
                    update(255, 255, 255, 255)
                end
                utils.event_callback(
                    'shutdown',
                    on_shutdown,
                    value
                )
                utils.event_callback(
                    'paint_ui',
                    on_pre_render,
                    value
                )
            end
            local callbacks do
                local function on_enabled(item)
                    update_event_callbacks(item:get())
                end
                ref.enabled:set_callback(
                    on_enabled, true
                )
            end
        end
        local damage_indicator do
            local ref = resource.render.user_interface.damage_indicator
            local ref_minimum_damage = ui.reference('Rage', 'Aimbot', 'Minimum damage')
            local ref_override_damage = { ui.reference('Rage', 'Aimbot', 'Minimum damage override') }
            local font_flags = {
                ['Default'] = '',
                ['Small'] = '-',
                ['Bold'] = 'b'
            }
            local function is_minimum_damage_override()
                return ui.get(ref_override_damage[1])
                    and ui.get(ref_override_damage[2])
            end
            local function get_flags()
                return font_flags[ref.font:get()] or ''
            end
            local function get_aimbot_damage(override)
                if override then
                    return ui.get(ref_override_damage[3])
                end
                return ui.get(ref_minimum_damage)
            end
            local function get_render_damage(override)
                local damage = get_aimbot_damage(override)
                if damage == 0 then
                    return 'AUTO'
                end
                if damage > 100 then
                    return string.format(
                        '+%d', damage - 100
                    )
                end
                return tostring(damage)
            end
            local function on_paint_ui()
                local me = entity.get_local_player()
                if me == nil or not entity.is_alive(me) then
                    return
                end
                local screen_size = vector(
                    client.screen_size()
                )
                local position = screen_size * 0.5
                local offset = ref.offset:get()
                position.x = position.x + offset
                position.y = position.y - offset
                local r, g, b, a = ref.inactive_color:get()
                local is_override = is_minimum_damage_override()
                local flags, text = get_flags(), get_render_damage(is_override)
                if ref.only_if_active:get() and not is_override then
                    return
                end
                if is_override then
                    r, g, b, a = ref.active_color:get()
                end
                if a <= 0 then
                    return
                end
                local text_size = vector(
                    renderer.measure_text(flags, text)
                )
                position.y = position.y - text_size.y
                renderer.text(
                    position.x,
                    position.y,
                    r, g, b, a,
                    flags, nil, text
                )
            end
            local function update_event_callbacks(value)
                utils.event_callback(
                    'paint_ui',
                    on_paint_ui,
                    value
                )
            end
            local callbacks do
                local function on_enabled(item)
                    update_event_callbacks(item:get())
                end
                ref.enabled:set_callback(
                    on_enabled, true
                )
            end
        end
    end
    local hit_markers do
        local damage_marker do
            local ref = resource.render.hit_markers.damage_marker
            local STATE_BODY = 0
            local STATE_HEAD = 1
            local STATE_MISMATCH = 2
            local list = { }
            local damages = { }
            local font_map = {
                ['Default'] = '',
                ['Bold'] = 'b'
            }
            local function get_id(id)
                return (id % 15) + 1
            end
            local function reset_data()
                for i = 1, #list do
                    list[i] = nil
                end
            end
            local function get_color(state)
                if state == STATE_BODY then
                    return color(ref.body_color:get())
                end
                if state == STATE_HEAD then
                    return color(ref.head_color:get())
                end
                if state == STATE_MISMATCH then
                    return color(ref.mismatch_color:get())
                end
                return color(255, 255, 255, 255)
            end
            local function on_aim_fire(e)
                damages[get_id(e.id)] = e.damage
            end
            local function on_aim_hit(e)
                local data = list[#list]
                if data == nil then
                    return
                end
                local aim_damage = damages[get_id(e.id)]
                if aim_damage == nil then
                    return
                end
                if data.damage < aim_damage then
                    data.state = STATE_MISMATCH
                end
            end
            local function on_player_hurt(e)
                local me = entity.get_local_player()
                local userid = client.userid_to_entindex(e.userid)
                local attacker = client.userid_to_entindex(e.attacker)
                if userid == me or attacker ~= me then
                    return
                end
                local pos = vector(utils.get_eye_position(userid))
                local state = e.hitgroup == 1
                    and STATE_HEAD or STATE_BODY
                local duration = ref.duration:get()
                local damage = e.dmg_health
                local remaining = globals.realtime() + duration
                table.insert(list, {
                    pos = pos,
                    state = state,
                    damage = damage,
                    remaining = remaining
                })
            end
            local function on_paint()
                local dt = globals.frametime()
                local time = globals.realtime()
                local font = ref.font:get()
                local speed = ref.speed:get()
                local flags = font_map[font]
                if flags == nil then
                    flags = ''
                end
                flags = flags .. 'c'
                for i = #list, 1, -1 do
                    local data = list[i]
                    if time > data.remaining then
                        table.remove(list, i)
                        goto continue
                    end
                    data.pos.z = data.pos.z + speed * dt
                    ::continue::
                end
                for i = 1, #list do
                    local data = list[i]
                    local alpha = 1.0
                    local text = data.damage
                    local state = data.state
                    local col = get_color(state)
                    local liferemaining = data.remaining - time
                    if liferemaining < 0.7 then
                        alpha = liferemaining / 0.7
                    end
                    local x, y = renderer.world_to_screen(data.pos:unpack())
                    if x == nil or y == nil then
                        goto continue
                    end
                    col = col:clone()
                    col.a = col.a * alpha
                    renderer.text(x, y, col.r, col.g, col.b, col.a, flags, nil, text)
                    ::continue::
                end
            end
            local function update_event_callbacks(value)
                if not value then
                    reset_data()
                end
                utils.event_callback(
                    'aim_fire',
                    on_aim_fire,
                    value
                )
                utils.event_callback(
                    'aim_hit',
                    on_aim_hit,
                    value
                )
                utils.event_callback(
                    'player_hurt',
                    on_player_hurt,
                    value
                )
                utils.event_callback(
                    'paint',
                    on_paint,
                    value
                )
            end
            local callbacks do
                local function on_enabled(item)
                    update_event_callbacks(item:get())
                end
                ref.enabled:set_callback(
                    on_enabled, true
                )
            end
        end
        local screen_marker do
            local ref = resource.render.hit_markers.screen_marker
            local hurt_time = 0.0
            local function reset_data()
                hurt_time = 0.0
            end
            local function on_player_hurt(e)
                local me = entity.get_local_player()
                local userid = client.userid_to_entindex(e.userid)
                local attacker = client.userid_to_entindex(e.attacker)
                if userid == me or attacker ~= me then
                    return
                end
                hurt_time = 0.5
            end
            local function on_paint()
                local alpha = 1.0
                if hurt_time < 0.25 then
                    alpha = hurt_time / 0.25
                end
                local center = 0.5 * vector(
                    client.screen_size()
                )
                local col = color(ref.color:get())
                col.a = col.a * alpha
                renderer.line(center.x - 10, center.y - 10, center.x - 5, center.y - 5, col:unpack())
                renderer.line(center.x + 10, center.y - 10, center.x + 5, center.y - 5, col:unpack())
                renderer.line(center.x + 10, center.y + 10, center.x + 5, center.y + 5, col:unpack())
                renderer.line(center.x - 10, center.y + 10, center.x - 5, center.y + 5, col:unpack())
                hurt_time = math.max(hurt_time - globals.frametime(), 0.0)
            end
            local function update_event_callbacks(value)
                if not value then
                    reset_data()
                end
                utils.event_callback(
                    'player_hurt',
                    on_player_hurt,
                    value
                )
                utils.event_callback(
                    'paint',
                    on_paint,
                    value
                )
            end
            local callbacks do
                local function on_enabled(item)
                    update_event_callbacks(item:get())
                end
                ref.enabled:set_callback(
                    on_enabled, true
                )
            end
        end
        local world_marker do
            local ref = resource.render.hit_markers.world_marker
            local list = { }
            local coords = { }
            local function get_id(id)
                return (id % 15) + 1
            end
            local function clear_list()
                for i = 1, #list do
                    list[i] = nil
                end
            end
            local function on_aim_fire(e)
                coords[get_id(e.id)] = vector(e.x, e.y, e.z)
            end
            local function on_aim_hit(e)
                local time = globals.realtime() + ref.duration:get()
                local point = coords[get_id(e.id)]
                if point == nil then
                    return
                end
                table.insert(list, {
                    time = time,
                    point = point
                })
            end
            local function on_paint()
                local time = globals.realtime()
                for i = #list, 1, -1 do
                    local data = list[i]
                    if time > data.time then
                        table.remove(list, i)
                    end
                end
                for i = 1, #list do
                    local data = list[i]
                    local alpha = 1.0
                    local liferemaining = data.time - time
                    if liferemaining < 0.7 then
                        alpha = liferemaining / 0.7
                    end
                    local x, y = renderer.world_to_screen(
                        data.point:unpack()
                    )
                    if x == nil or y == nil then
                        goto continue
                    end
                    local thickness = ref.thickness:get() * 0.5
                    local size = ref.size:get() + thickness
                    local color_h = color(ref.horizontal_color:get())
                    local color_v = color(ref.vertical_color:get())
                    color_h.a = color_h.a * alpha
                    color_v.a = color_v.a * alpha
                    renderer.rectangle(x - size, y - thickness, size * 2, thickness * 2, color_h:unpack())
                    renderer.rectangle(x - thickness, y - size, thickness * 2, size * 2, color_v:unpack())
                    ::continue::
                end
            end
            local function update_event_callbacks(value)
                if not value then
                    clear_list()
                end
                utils.event_callback(
                    'aim_fire',
                    on_aim_fire,
                    value
                )
                utils.event_callback(
                    'aim_hit',
                    on_aim_hit,
                    value
                )
                utils.event_callback(
                    'paint',
                    on_paint,
                    value
                )
            end
            local callbacks do
                local function on_enabled(item)
                    update_event_callbacks(item:get())
                end
                ref.enabled:set_callback(
                    on_enabled, true
                )
            end
        end
        local target_esp do
            local ref = resource.render.world.target_esp
            local ghost_frames = { }
            local last_target = nil
            local last_capture = 0
            local skeleton_links = {
                {0, 1}, {1, 6}, {6, 5}, {5, 4}, {4, 3}, {3, 2},
                {6, 15}, {15, 16}, {16, 13},
                {6, 17}, {17, 18}, {18, 14},
                {2, 7}, {7, 9}, {9, 11},
                {2, 8}, {8, 10}, {10, 12}
            }
            local function effect_enabled(name)
                return ref.effects ~= nil and ref.effects:get(name)
            end
            local function clear_ghosts()
                for i = #ghost_frames, 1, -1 do
                    ghost_frames[i] = nil
                end
            end
            local function capture_ghost(ent)
                local now = globals.realtime()
                if now - last_capture < 0.085 then
                    return
                end
                last_capture = now
                local points = { }
                for hitbox = 0, 18 do
                    local x, y, z = entity.hitbox_position(ent, hitbox)
                    if x ~= nil then
                        points[hitbox] = {x, y, z}
                    end
                end
                if points[0] == nil then
                    return
                end
                ghost_frames[#ghost_frames + 1] = {
                    born = now,
                    points = points
                }
                local limit = ref.ghost_count:get()
                while #ghost_frames > limit do
                    table.remove(ghost_frames, 1)
                end
            end
            local function world_line(a, b, r, g, bl, alpha)
                if a == nil or b == nil then
                    return
                end
                local ax, ay = renderer.world_to_screen(a[1], a[2], a[3])
                local bx, by = renderer.world_to_screen(b[1], b[2], b[3])
                if ax ~= nil and bx ~= nil then
                    renderer.line(ax, ay, bx, by, r, g, bl, alpha)
                end
            end
            local function draw_ghosts()
                local now = globals.realtime()
                local cr, cg, cb, ca = ref.color:get()
                local count = #ghost_frames
                local i = 1
                while i <= #ghost_frames do
                    local frame = ghost_frames[i]
                    local age = now - frame.born
                    local life = 0.72
                    if age >= life then
                        table.remove(ghost_frames, i)
                    else
                        local fade = (1 - age / life)
                        local order_alpha = count > 0 and (i / count) or 1
                        local alpha = math.floor(ca * fade * order_alpha * 0.68)
                        local dark_r = math.floor(cr * 0.55)
                        local dark_g = math.floor(cg * 0.40)
                        local dark_b = math.floor(cb * 0.40)
                        for n = 1, #skeleton_links do
                            local link = skeleton_links[n]
                            world_line(frame.points[link[1]], frame.points[link[2]], dark_r, dark_g, dark_b, math.floor(alpha * 0.45))
                            world_line(frame.points[link[1]], frame.points[link[2]], cr, cg, cb, alpha)
                        end
                        for _, hitbox in ipairs({0, 2, 6, 11, 12, 13, 14}) do
                            local point = frame.points[hitbox]
                            if point ~= nil then
                                local sx, sy = renderer.world_to_screen(point[1], point[2], point[3])
                                if sx ~= nil then
                                    renderer.circle(sx, sy, cr, cg, cb, math.floor(alpha * 0.18), 4, 0, 1)
                                    renderer.circle(sx, sy, cr, cg, cb, alpha, 1.4, 0, 1)
                                end
                            end
                        end
                        i = i + 1
                    end
                end
            end
            local function draw_glow_line(x1, y1, x2, y2, r, g, b, a)
                renderer.line(x1 - 1, y1, x2 - 1, y2, r, g, b, math.floor(a * 0.16))
                renderer.line(x1 + 1, y1, x2 + 1, y2, r, g, b, math.floor(a * 0.16))
                renderer.line(x1, y1 - 1, x2, y2 - 1, r, g, b, math.floor(a * 0.16))
                renderer.line(x1, y1 + 1, x2, y2 + 1, r, g, b, math.floor(a * 0.16))
                renderer.line(x1, y1, x2, y2, r, g, b, a)
            end
            local function draw_ring(ox, oy, oz, radius, zoff, phase, alpha_scale)
                local cr, cg, cb, ca = ref.color:get()
                local segments = 52
                local px, py = nil, nil
                for i = 0, segments do
                    local fraction = i / segments
                    local angle = fraction * math.pi * 2 + phase
                    local sx, sy = renderer.world_to_screen(
                        ox + math.cos(angle) * radius,
                        oy + math.sin(angle) * radius,
                        oz + zoff
                    )
                    if sx ~= nil and px ~= nil then
                        local wave = 0.5 + 0.5 * math.sin(angle * 2 - phase * 2)
                        local shade = 0.12 + wave * 0.88
                        local r = math.floor(cr * shade)
                        local g = math.floor(cg * shade)
                        local b = math.floor(cb * shade)
                        local a = math.floor(ca * alpha_scale * (0.45 + wave * 0.55))
                        if ((i + math.floor(phase * 7)) % 13) > 1 then
                            draw_glow_line(px, py, sx, sy, r, g, b, a)
                        end
                    end
                    px, py = sx, sy
                end
            end
            local function draw_circles(ent)
                local ox, oy, oz = entity.get_origin(ent)
                if ox == nil then
                    return
                end
                local duck = entity.get_prop(ent, 'm_flDuckAmount') or 0
                local height = 72 - duck * 18
                local time = globals.realtime()
                local pulse = math.sin(time * 3.2) * 1.8
                draw_ring(ox, oy, oz, 25 + pulse, 3, time * 1.8, 0.90)
                draw_ring(ox, oy, oz, 21 - pulse * 0.35, height * 0.52, -time * 2.15, 0.72)
                draw_ring(ox, oy, oz, 16 + pulse * 0.25, height, time * 2.65, 0.86)
                local cr, cg, cb, ca = ref.color:get()
                for n = 0, 3 do
                    local angle = time * 0.7 + n * math.pi * 0.5
                    local wx = ox + math.cos(angle) * 22
                    local wy = oy + math.sin(angle) * 22
                    local x1, y1 = renderer.world_to_screen(wx, wy, oz + 5)
                    local x2, y2 = renderer.world_to_screen(wx, wy, oz + height - 2)
                    if x1 ~= nil and x2 ~= nil then
                        draw_glow_line(x1, y1, x2, y2, math.floor(cr * 0.55), math.floor(cg * 0.45), math.floor(cb * 0.45), math.floor(ca * 0.32))
                    end
                end
            end
            local function on_paint()
                if ref == nil or ref.enabled == nil or not ref.enabled:get() then
                    return
                end
                local ent = client.current_threat()
                if ent == nil or not entity.is_alive(ent) or not entity.is_enemy(ent) then
                    last_target = nil
                    clear_ghosts()
                    return
                end
                if ent ~= last_target then
                    last_target = ent
                    last_capture = 0
                    clear_ghosts()
                end
                if effect_enabled('Ghosts') then
                    capture_ghost(ent)
                    draw_ghosts()
                else
                    clear_ghosts()
                end
            end
            local function update_callbacks()
                local on = ref ~= nil and ref.enabled ~= nil and ref.enabled:get()
                if not on then
                    last_target = nil
                    clear_ghosts()
                end
                utils.event_callback('paint_ui', on_paint, on)
            end
            if ref ~= nil and ref.enabled ~= nil then
                ref.enabled:set_callback(function() update_callbacks() end, true)
            end
        end
        local kill_particles do
            local ref = resource.render.hit_markers.kill_particles
            local queue = { }
            local function clear_queue()
                for i = 1, #queue do
                    queue[i] = nil
                end
            end
            local function on_round_start()
                clear_queue()
            end
            local function on_player_death(e)
                local attacker = client.userid_to_entindex(e.attacker)
                local victim = client.userid_to_entindex(e.userid)
                local local_player = entity.get_local_player()
                if not attacker or attacker ~= local_player or not victim or victim == local_player then return end
                local vx, vy, vz = entity.get_prop(victim, 'm_vecOrigin')
                if not vx then return end
                local now = globals.realtime()
                local amount = ref.amount:get()
                local duration = ref.duration:get()
                local model_points = { }
                for hitbox = 0, 18 do
                    local hx, hy, hz = entity.hitbox_position(victim, hitbox)
                    if hx then
                        model_points[#model_points + 1] = {hx, hy, hz}
                    end
                end
                if #model_points == 0 then
                    model_points[1] = {vx, vy, (vz or 0) + 42}
                end
                local lx, ly, lz = entity.get_prop(local_player, 'm_vecOrigin')
                local kill_distance = 0
                if lx then
                    local dx, dy, dz = vx - lx, vy - ly, (vz or 0) - (lz or 0)
                    kill_distance = math.sqrt(dx * dx + dy * dy + dz * dz)
                end
                local distance_lod = kill_distance > 0 and math.max(0.12, math.min(1, 280 / kill_distance)) or 1
                local effect_scale = distance_lod
                amount = math.min(60, math.max(10, math.floor(amount * 1.75 * (0.45 + 0.55 * distance_lod) + 0.5)))
                local max_particles = 96
                for i = 1, amount do
                    if #queue >= max_particles then break end
                    local point = model_points[((i - 1) % #model_points) + 1]
                    local angle = math.random() * math.pi * 2
                    local spread = 1.5 + math.random() * 4.0
                    queue[#queue + 1] = {
                        x = point[1] + math.cos(angle) * spread,
                        y = point[2] + math.sin(angle) * spread,
                        z = point[3] + (math.random() - 0.5) * 5,
                        vx = (math.random() - 0.5) * 3,
                        vy = (math.random() - 0.5) * 3,
                        vz = 3 + math.random() * 7,
                        size = math.random(3, 6),
                        scale = effect_scale,
                        born = now + math.random() * 0.14,
                        life = duration * (0.82 + math.random() * 0.18),
                        phase = math.random() * math.pi * 2
                    }
                end
            end
            local function on_paint()
                local now = globals.realtime()
                local cr, cg, cb, ca = ref.color:get()
                local i = 1
                while i <= #queue do
                    local p = queue[i]
                    local age = now - p.born
                    if age > p.life then
                        table.remove(queue, i)
                    elseif age < 0 then
                        i = i + 1
                    else
                        local progress = age / p.life
                        local drift = math.sin(age * 4 + p.phase) * 1.2
                        local wx = p.x + p.vx * age + drift
                        local wy = p.y + p.vy * age - drift * 0.5
                        local wz = p.z + p.vz * age + 2 * math.sin(progress * math.pi)
                        local sx, sy = renderer.world_to_screen(wx, wy, wz)
                        if sx and sy then
                            local appear = math.min(1, age / 0.12)
                            local fade = 1 - math.max(0, (progress - 0.55) / 0.45)
                            local alpha = math.floor(ca * appear * fade)
                            local pulse = 1 + math.sin(age * 7 + p.phase) * 0.12
                            local size_lod = p.scale or 1
                            local radius = math.max(1, math.floor(p.size * pulse * size_lod + 0.5))
                            local glow_large = math.max(1, math.floor(7 * size_lod + 0.5))
                            local glow_medium = math.max(1, math.floor(4 * size_lod + 0.5))
                            local glow_small = math.max(1, math.floor(2 * size_lod + 0.5))
                            renderer.circle(sx, sy, cr, cg, cb, math.floor(alpha * 0.10), radius + glow_large, 0, 1)
                            renderer.circle(sx, sy, cr, cg, cb, math.floor(alpha * 0.20), radius + glow_medium, 0, 1)
                            renderer.circle(sx, sy, cr, cg, cb, math.floor(alpha * 0.42), radius + glow_small, 0, 1)
                            renderer.circle(sx, sy, math.min(255, cr + 18), math.min(255, cg + 18), math.min(255, cb + 18), alpha, radius, 0, 1)
                            renderer.circle(sx - radius * 0.30, sy - radius * 0.3244, 220, 150, 255,
                                math.floor(alpha * 0.70), math.max(1, math.floor(radius * 0.30)), 0, 1)
                        end
                        i = i + 1
                    end
                end
            end
            local function update_event_callbacks(value)
                if not value then
                    clear_queue()
                end
                utils.event_callback(
                    'player_death',
                    on_player_death,
                    value
                )
                utils.event_callback(
                    'round_start',
                    on_round_start,
                    value
                )
                utils.event_callback(
                    'paint',
                    on_paint,
                    value
                )
            end
            local callbacks do
                local function on_enabled(item)
                    update_event_callbacks(item:get())
                end
                ref.enabled:set_callback(
                    on_enabled, true
                )
            end
        end
    end
end
do
local voice_data_t = ffi.typeof([[
	struct {
		char		 pad_0000[8]; // 0
		int32_t	client; // 8
		int32_t	audible_mask; // 12
		uint32_t xuid_low; // 16
		uint32_t xuid_high; // 20
		void*		voice_data; // 24
		bool		 proximity;
		bool		 caster;
		char		 pad_001E[2];
		int32_t	format;
		int32_t	sequence_bytes;
		uint32_t section_number;
		uint32_t uncompressed_sample_offset;
		char		 pad_0030[4];
		uint32_t has_bits;
	} *
]])
local function find_duplicate_element(array, divisor)
    local visited_elements = {}
    for current_index = 1, #array do
        local current_element = array[current_index]
        if not visited_elements[current_element] then
            visited_elements[current_element] = true
            for next_index = current_index + 4, #array do
                if current_index % divisor == 0 then
                    if array[next_index] == current_element then
                        return true
                    end
                elseif array[next_index] == current_element then
                    return false
                end
            end
        end
    end
    return false
end
local detection_storage_table = {
    nl = {
        sig_count = {},
        found = {}
    },
    nw = {},
    pd = {},
    ot = {},
    ft = {},
    pl = {},
    ev = {},
    r7 = {},
    af = {},
    gs = {}
}
local detector_table = {
    nl = function(packet, target)
        if packet.xuid_high == 0 then
            return
        end
        local sig = ("%.02X"):format(ffi.cast("uint16_t*", ffi.cast("uintptr_t", packet) + 22)[0])
        if sig == detection_storage_table.current_signature then
            detection_storage_table.nl.sig_count[target] = (detection_storage_table.nl.sig_count[target] or 0) + 1
            if detection_storage_table.nl.sig_count[target] > 24 then
                detection_storage_table.nl.found[target] = 1
                return true
            else
                detection_storage_table.nl.sig_count[target] = nil
            end
        end
        if #detection_storage_table.nl.found > 3 then
            return false
        end
        if not detection_storage_table.nl[target] then
            detection_storage_table.nl[target] = {}
        end
        detection_storage_table.nl[target][#detection_storage_table.nl[target] + 1] = packet.xuid_high
        if #detection_storage_table.nl[target] > 24 then
            if find_duplicate_element(detection_storage_table.nl[target], 4) and packet.xuid_high ~= 0 then
                detection_storage_table.current_signature = sig
                detection_storage_table.nl[target] = {}
                return true
            end
            table.remove(detection_storage_table.nl[target], 1)
        end
        return false
    end,
    nw = function(packet, target)
        if not detection_storage_table.nw[target] then
            detection_storage_table.nw[target] = 0
        end
        if detection_storage_table.nw[target] > 34 then
            detection_storage_table.nw[target] = nil
            return true
        elseif packet.xuid_high == 0 then
            detection_storage_table.nw[target] = detection_storage_table.nw[target] + 1
        else
            detection_storage_table.nw[target] = 0
        end
        return false
    end,
    pd = function(packet, target)
        if not detection_storage_table.pd[target] then
            detection_storage_table.pd[target] = 0
        end
        local sig = ("%.02X"):format(ffi.cast("uint16_t*", ffi.cast("uintptr_t", packet) + 16)[0])
        if detection_storage_table.pd[target] > 24 then
            return true
        elseif sig == "695B" or sig == "1B39" then
            detection_storage_table.pd[target] = detection_storage_table.pd[target] + 1
        else
            detection_storage_table.pd[target] = 0
        end
        return false
    end,
    ot = function(packet, target)
        if not detection_storage_table.ot[target] then
            detection_storage_table.ot[target] = {}
        end
        detection_storage_table.ot[target][#detection_storage_table.ot[target] + 1] = {
            sequence_bytes = packet.sequence_bytes,
            xuid_low = packet.xuid_low,
            section_number = packet.section_number,
            umcompressed_sample_offset = packet.uncompressed_sample_offset
        }
        if #detection_storage_table.ot[target] > 16 then
            local oldest_packet = detection_storage_table.ot[target][1]
            for i = 2, #detection_storage_table.ot[target] do
                local loop_packet = detection_storage_table.ot[target][i]
                if loop_packet.xuid_low ~= oldest_packet.xuid_low or loop_packet.section_number ~= oldest_packet.section_number or loop_packet.uncompressed_sample_offset ~= oldest_packet.uncompressed_sample_offset then
                    table.remove(detection_storage_table.ot[target], 1)
                    return false
                end
            end
            table.remove(detection_storage_table.ot[target], 1)
            return true
        end
        return false
    end,
    ft = function(packet, target)
        if not detection_storage_table.ft[target] then
            detection_storage_table.ft[target] = 0
        end
        local sig = ("%.02X"):format(ffi.cast("uint16_t*", ffi.cast("uintptr_t", packet) + 16)[0])
        if detection_storage_table.ft[target] > 36 then
            return true
        elseif sig == "7FFA" or sig == "7FFB" then
            detection_storage_table.ft[target] = detection_storage_table.ft[target] + 1
        end
        return false
    end,
    pl = function(packet, target)
        if not detection_storage_table.pl[target] then
            detection_storage_table.pl[target] = 0
        end
        if detection_storage_table.pl[target] > 24 then
            return true
        elseif ("%.02X"):format(ffi.cast("uint16_t*", ffi.cast("uintptr_t", packet) + 44)[0]) == "7275" then
            detection_storage_table.pl[target] = detection_storage_table.pl[target] + 1
        else
            detection_storage_table.pl[target] = 0
        end
        return false
    end,
    ev = function(packet, target)
        if not detection_storage_table.ev[target] then
            detection_storage_table.ev[target] = {}
        end
        detection_storage_table.ev[target][#detection_storage_table.ev[target] + 1] = packet.xuid_high
        if #detection_storage_table.ev[target] > 44 then
            for i = 1, #detection_storage_table.ev[target] - 4 do
                local loop_info = detection_storage_table.ev[target][i]
                if detection_storage_table.ev[target][i + 1] + detection_storage_table.ev[target][i + 2] == detection_storage_table.ev[target][i] * 2 and detection_storage_table.ev[target][i + 4] == loop_info + 1 then
                    detection_storage_table.ev[target] = {}
                    return true
                end
            end
            table.remove(detection_storage_table.ev[target], 1)
        end
        return false
    end,
    r7 = function(packet, target)
        if not detection_storage_table.r7[target] then
            detection_storage_table.r7[target] = 0
        end
        local sig = ("%.02X"):format(ffi.cast("uint16_t*", ffi.cast("uintptr_t", packet) + 16)[0])
        if detection_storage_table.r7[target] > 24 then
            return true
        elseif sig == "234" or sig == "134" then
            detection_storage_table.r7[target] = detection_storage_table.r7[target] + 1
        else
            detection_storage_table.r7[target] = 0
        end
        return false
    end,
    af = function(packet, target)
        if not detection_storage_table.af[target] then
            detection_storage_table.af[target] = 0
        end
        if detection_storage_table.af[target] > 24 then
            return true
        elseif ("%.02X"):format(ffi.cast("uint16_t*", ffi.cast("uintptr_t", packet) + 16)[0]) == "AFF1" then
            detection_storage_table.af[target] = detection_storage_table.af[target] + 1
        else
            detection_storage_table.af[target] = 0
        end
        return false
    end,
    gs = function(packet, target)
        local sig = ("%.02X"):format(ffi.cast("uint16_t*", ffi.cast("uintptr_t", packet) + 22)[0])
        local sequence_bytes = string.sub(packet.sequence_bytes, 1, 4)
        if not detection_storage_table.gs[target] then
            detection_storage_table.gs[target] = {
                repeated = 0,
                packet = sig,
                bytes = sequence_bytes
            }
        end
        if sequence_bytes ~= detection_storage_table.gs[target].bytes and sig ~= detection_storage_table.gs[target].packet then
            detection_storage_table.gs[target].packet = sig
            detection_storage_table.gs[target].bytes = sequence_bytes
            detection_storage_table.gs[target].repeated = detection_storage_table.gs[target].repeated + 1
        else
            detection_storage_table.gs[target].repeated = 0
        end
        if detection_storage_table.gs[target].repeated >= 36 then
            detection_storage_table.gs[target] = {
                repeated = 0,
                packet = sig,
                bytes = sequence_bytes
            }
            return true
        end
        return false
    end
}
    local users = {}
    local select = resource.main.miscellaneous.reveal.select
    local names = {nl='Neverlose', nw='Nixware', pd='Pandora', ot='Onetap', ft='Fatality', pl='Primordial', ev='Evolve', r7='Rifk7', af='Airflow', gs='Gamesense'}
    local function reset()
        users = {}
        for k, v in pairs(detection_storage_table) do
            if type(v) == 'table' then detection_storage_table[k] = k == 'nl' and {sig_count={}, found={}} or {} end
        end
        detection_storage_table.current_signature = nil
    end
    client.set_event_callback('level_init', reset)
    client.set_event_callback('player_disconnect', function(e)
        local id = client.userid_to_entindex(e.userid)
        users[id] = nil
        for _, v in pairs(detection_storage_table) do
            if type(v) == 'table' then v[id] = nil end
        end
        detection_storage_table.nl.sig_count[id] = nil
        detection_storage_table.nl.found[id] = nil
    end)
    local function on_voice(e)
        if not select:get('Cheat') or e.data == nil then return end
        local packet = ffi.cast(voice_data_t, e.data)
        local target = tonumber(packet.client) + 1
        if target < 1 or target > globals.maxplayers() then return end
        for id, detect in pairs(detector_table) do
            local ok, found = pcall(detect, packet, target)
            if ok and found then users[target] = id end
        end
    end
    local voice_ok = pcall(client.set_event_callback, 'voice', on_voice)
    client.register_esp_flag('CHEAT', 130, 185, 220, function(id)
        if not select:get('Cheat') or not entity.is_enemy(id) then return false end
        return true, names[users[id]] or 'Unknown'
    end)
    client.register_esp_flag('RES', 130, 185, 220, function(id)
        if not select:get('Resolver mode') or not entity.is_enemy(id) then return false end
        return true, 'Resolver: unknown'
    end)
end
do
    local h = resource.hud
    local binds = {}
    for _, spec in ipairs({{'Double tap','RAGE','Aimbot','Double tap'}, {'Hide shots','AA','Other','On shot anti-aim'}, {'Damage override','RAGE','Aimbot','Minimum damage override'}, {'Duck peek','RAGE','Other','Duck peek assist'}, {'Slow walk','AA','Other','Slow motion'}}) do
        local ok, a, b = pcall(ui.reference, spec[2], spec[3], spec[4])
        if ok then binds[#binds+1] = {name=spec[1], box=b and a or nil, key=b or a} end
    end
    local positions = {}
    do
        local ok, saved = pcall(database.read, 'radiant.hud.positions.v2')
        if ok and type(saved) == 'table' then positions = saved end
    end
    local boxes, dragging, was_down = {}, nil, false
    local function panel_position(id, x, y)
        local p = positions[id]
        if type(p) == 'table' and type(p.x) == 'number' and type(p.y) == 'number' then
            return p.x, p.y
        end
        return x, y
    end
    local function panel_begin(id, x, y)
        boxes[id] = {x=x, y=y, w=0, h=0}
    end
    local current_panel
    local function hud_clock()
        if type(client.system_time) ~= 'function' then return '--:--' end
        local ok,hours,minutes=pcall(client.system_time)
        if not ok or type(hours)~='number' or type(minutes)~='number' then return '--:--' end
        return string.format('%02d:%02d',hours,minutes)
    end
    local fps, avg, variance = 0, 0, 0
    local function rounded(x,y,w,h,r,red,green,blue,alpha)
        r=math.min(r,math.floor(h/2),math.floor(w/2))
        for row=0,h-1 do
            local inset=0
            if row<r then
                local dy=r-row-0.5
                inset=r-math.sqrt(math.max(0,r*r-dy*dy))
            elseif row>=h-r then
                local dy=row-(h-r)+0.5
                inset=r-math.sqrt(math.max(0,r*r-dy*dy))
            end
            inset=math.floor(inset+0.5)
            renderer.rectangle(x+inset,y+row,math.max(1,w-2*inset),1,red,green,blue,alpha)
        end
    end
    local glass_rows = {}
    local function glass_icon(x,y,kind)
        local r,g,b=147,192,220
        if kind=='keybinds' then
            renderer.rectangle(x,y+1,9,6,r,g,b,190)
            renderer.rectangle(x+1,y+2,7,4,24,29,34,210)
            renderer.line(x+2,y+4,x+7,y+4,r,g,b,200)
        elseif kind=='spectators' then
            renderer.circle_outline(x+4,y+4,r,g,b,210,4,0,1,1)
            renderer.circle(x+4,y+4,r,g,b,220,1,0,1)
        else
            for i=0,2 do renderer.rectangle(x+i*3,y+6-i*2,2,2+i*2,r,g,b,190) end
        end
    end
    local function glass_surface(x,y,w,height,radius)
        local theme=h.theme:get()
        local border={205,211,215,75}
        local fill={12,12,12,58}
        local shadow=10
        if theme=='Soft' then
            border={181,166,148,135}
            fill={89,80,71,225}
            shadow=26
        elseif theme=='Classic' then
            border={100,131,169,160}
            fill={29,32,42,240}
            shadow=26
        end
        rounded(x-1,y+1,w+2,height+2,radius+1,0,0,0,shadow)
        rounded(x+1,y+1,w-2,height-2,radius-1,unpack(fill))
        local function inset(row,h,r)
            local dy
            if row<r then dy=r-row-0.5
            elseif row>=h-r then dy=row-(h-r)+0.5
            else return 0 end
            return math.floor(r-math.sqrt(math.max(0,r*r-dy*dy))+0.5)
        end
        for row=0,height-1 do
            local outer=inset(row,height,radius)
            if row==0 or row==height-1 then
                renderer.rectangle(x+outer,y+row,w-2*outer,1,unpack(border))
            else
                local inner=1+inset(row-1,height-2,radius-1)
                local edge=math.max(0,inner-outer)
                if edge>0 then
                    renderer.rectangle(x+outer,y+row,edge,1,unpack(border))
                    renderer.rectangle(x+w-inner,y+row,edge,1,unpack(border))
                end
            end
        end
        renderer.gradient(x+radius,y+1,w-radius*2,1,235,235,235,25,235,235,235,0,true)
    end
    local function draw_glass_panels()
        for id,rows in pairs(glass_rows) do
            local box=boxes[id]
            local x,y=box.x,box.y
            local is_list=id=='keybinds' or id=='spectators'
            if is_list then
                local width=148
                for i,row in ipairs(rows) do
                    local name=row.text:gsub('  %[active%]$','')
                    width=math.max(width,(renderer.measure_text('',name) or 0)+55)
                end
                local height=22+math.max(0,#rows-1)*18
                glass_surface(x,y,width,height,7)
                glass_icon(x+9,y+7,id)
                renderer.text(x+24,y+5,224,233,239,255,'',0,rows[1].text)
                if #rows>1 then renderer.rectangle(x+8,y+21,width-16,1,175,201,220,30) end
                for i=2,#rows do
                    local text=rows[i].text:gsub('  %[active%]$','')
                    local ry=y+24+(i-2)*18
                    renderer.circle_outline(x+13,ry+5,147,192,220,200,3,0,1,1)
                    renderer.text(x+24,ry,225,231,236,255,'',0,text)
                    if id=='keybinds' then renderer.text(x+width-9,ry,147,192,220,245,'r',0,'on') end
                end
                box.w,box.h=width,height
            else
                local widths,maxw={},0
                for i,row in ipairs(rows) do
                    widths[i]=(renderer.measure_text('',row.text) or 0)+30
                    maxw=math.max(maxw,widths[i])
                end
                for i,row in ipairs(rows) do
                    local rx=x+maxw-widths[i]
                    local ry=y+(i-1)*25
                    glass_surface(rx,ry,widths[i],21,10)
                    glass_icon(rx+9,ry+6,id)
                    renderer.text(rx+23,ry+4,222,232,239,255,'',0,row.text)
                end
                box.w,box.h=maxw,#rows*25-4
            end
        end
    end
    local function card(x,y,text,style)
        if not current_panel then return 0 end
        glass_rows[current_panel]=glass_rows[current_panel] or {}
        local rows=glass_rows[current_panel]
        rows[#rows+1]={text=text}
        return 25
    end
    client.set_event_callback('paint', function()
        if not h.enabled:get() then return end
        local sw,sh=client.screen_size()
        local x,y=math.floor(sw*0.02), math.floor(sh*0.08)
        local style='Soft'
        local ft=globals.absoluteframetime()
        avg=avg==0 and ft or avg*0.95+ft*0.05
        variance=variance*0.95+math.abs(ft-avg)*0.05
        fps=avg>0 and math.floor(1/avg+0.5) or 0
        local ping=math.floor(client.latency()*1000+0.5)
        local base_x, base_y = x, y
        boxes = {}
        glass_rows = {}
        local wm_style = h.watermark_style:get()
        if h.parts:get('Watermark') and (wm_style=='Soft' or wm_style=='Glass' or wm_style=='Classic' or h.watermark_render_failed) then
            x,y = panel_position('watermark', base_x, base_y)
            current_panel = 'watermark'; panel_begin(current_panel,x,y)
            y=y+card(x,y,string.format('%s  |  %s  |  %d fps  |  %d ms  |  %s',script.name,script.user,fps,ping,hud_clock()),style)
        end
        if h.parts:get('Spectators') and h.spectators_style:get()~='Radiant' then
            x,y = panel_position('spectators', base_x, base_y+52)
            current_panel = 'spectators'; panel_begin(current_panel,x,y)
            y=y+card(x,y,'Spectators',style)
            local lp=entity.get_local_player()
            if lp then
                local watched=entity.is_alive(lp) and lp or entity.get_prop(lp,'m_hObserverTarget')
                for i=1,globals.maxplayers() do
                    if i~=lp and entity.get_classname(i)=='CCSPlayer' and not entity.is_alive(i) and entity.get_prop(i,'m_hObserverTarget')==watched and watched~=nil then
                        y=y+card(x,y,entity.get_player_name(i) or 'Unknown',style)
                    end
                end
            end
        end
        if h.parts:get('Keybinds') and h.keybinds_style:get()~='Radiant' then
            x,y = panel_position('keybinds', base_x+220, base_y+52)
            current_panel = 'keybinds'; panel_begin(current_panel,x,y)
            y=y+card(x,y,'Keybinds',style)
            for _,b in ipairs(binds) do
                local ok,active=pcall(ui.get,b.key)
                local enabled=true
                if b.box then local success,value=pcall(ui.get,b.box); enabled=success and value end
                if ok and active==true and enabled then y=y+card(x,y,b.name..'  [active]',style) end
            end
        end
        if h.parts:get('Netgraph') then
            local nx,ny=math.max(8,sw-470),math.floor(sh*0.08)
            nx,ny = panel_position('netgraph',nx,ny)
            current_panel = 'netgraph'; panel_begin(current_panel,nx,ny)
            if h.network:get('Net Graph') then ny=ny+card(nx,ny,string.format('Net Graph   %d fps   %d ms   %d tick',fps,ping,math.floor(1/globals.tickinterval()+0.5)),style) end
            if h.network:get('Network') then ny=ny+card(nx,ny,'Network   loss N/A   choke N/A   charge N/A',style) end
            if h.network:get('Timing') then card(nx,ny,string.format('Timing   var %.1fms   avg %.1fms   sv N/A',variance*1000,avg*1000),style) end
        end
        draw_glass_panels()
        current_panel = nil
        local down = client.key_state(0x01)
        local shift = client.key_state(0x10)
        local mx,my = ui.mouse_position()
        if shift and down and not was_down then
            for _,id in ipairs({'keybinds','spectators','watermark','netgraph'}) do
                local box=boxes[id]
                if box and mx>=box.x and mx<=box.x+box.w and my>=box.y and my<=box.y+box.h then
                    dragging={id=id, dx=mx-box.x, dy=my-box.y}
                    break
                end
            end
        end
        if dragging then
            if down and shift then
                local box=boxes[dragging.id]
                if box then
                    positions[dragging.id]={
                        x=math.floor(math.max(0,math.min(sw-box.w,mx-dragging.dx))),
                        y=math.floor(math.max(0,math.min(sh-box.h,my-dragging.dy)))}
                end
            else
                pcall(database.write, 'radiant.hud.positions.v2', positions)
                dragging=nil
            end
        end
        if shift and ui.is_menu_open() then
            for _,box in pairs(boxes) do
                if box.w>0 then
                    renderer.rectangle(box.x,box.y,box.w,1,130,185,220,180)
                end
            end
        end
        was_down=down
    end)
end
do
    local world = resource.render.world
    local trail, hat, wire, fog = world.trail, world.hat, world.wireframe, world.fog
    local points = {}
    local last_sample = 0
    local function clear_trail() points = {}; last_sample = 0 end
    local function chroma(t)
        return math.floor(math.sin(t) * 127 + 128),
            math.floor(math.sin(t + 2.094) * 127 + 128),
            math.floor(math.sin(t + 4.188) * 127 + 128)
    end
    client.set_event_callback('round_start', clear_trail)
    client.set_event_callback('level_init', clear_trail)
    client.set_event_callback('paint', function()
        if not trail.enabled:get() then
            if #points > 0 then clear_trail() end
            return
        end
        local me = entity.get_local_player()
        if not me or not entity.is_alive(me) then clear_trail(); return end
        local x, y, z = entity.get_origin(me)
        if not x then return end
        local now = globals.realtime()
        local last = points[#points]
        if not last then
            points[1] = {x=x, y=y, z=z+2, time=now}
            last_sample = now
        else
            local dx, dy, dz = x-last.x, y-last.y, z+2-last.z
            local d2 = dx*dx + dy*dy + dz*dz
            if d2 > 256*256 then
                clear_trail()
                points[1] = {x=x, y=y, z=z+2, time=now}
                last_sample = now
            elseif d2 >= 4*4 and now - last_sample >= 0.035 then
                points[#points+1] = {x=x, y=y, z=z+2, time=now}
                last_sample = now
                if #points > 240 then table.remove(points, 1) end
            end
        end
        local life = trail.duration:get() * 0.1
        while #points > 0 and now - points[1].time > life do table.remove(points, 1) end
        local r,g,b,a = trail.color:get()
        local style, width, speed = trail.style:get(), trail.width:get(), trail.speed:get() * 0.1
        for i=2,#points do
            local p,q=points[i-1],points[i]
            local x1,y1=renderer.world_to_screen(p.x,p.y,p.z)
            local x2,y2=renderer.world_to_screen(q.x,q.y,q.z)
            if x1 and x2 then
                local cr,cg,cb=r,g,b
                if style ~= 'Static' then
                    cr,cg,cb=chroma(now*speed+(style=='Gradient chroma' and i*0.12 or 0))
                end
                local alpha=math.floor(a*math.max(0,1-(now-p.time)/life))
                for offset=1,width do
                    local shift=offset-(width+1)*0.5
                    renderer.line(x1+shift,y1,x2+shift,y2,cr,cg,cb,alpha)
                end
            end
        end
    end)
    local third = { }
    do
        local ok, first, second = pcall(ui.reference, 'Visuals', 'Effects', 'Force third person (alive)')
        if ok then third = {first, second} end
    end
    client.set_event_callback('paint', function()
        if not hat.enabled:get() then return end
        local me = entity.get_local_player()
        if not me or not entity.is_alive(me) then return end
        if not third[1] or not ui.get(third[1]) or (third[2] and not ui.get(third[2])) then return end
        local x,y,z=entity.hitbox_position(me,0)
        if not x then return end
        local ax,ay=renderer.world_to_screen(x,y,z+11)
        if not ax then return end
        local r,g,b,a=hat.color:get()
        local radius=hat.size:get()
        local count=40
        local previous_x,previous_y
        for i=0,count do
            local angle=i*math.pi*2/count
            local px,py=renderer.world_to_screen(x+math.cos(angle)*radius,y+math.sin(angle)*radius,z+2)
            if px and previous_x then
                local cr,cg,cb=r,g,b
                if hat.gradient:get() then cr,cg,cb=chroma(globals.realtime()*hat.speed:get()*0.1+angle) end
                local cross=(previous_y-ay)*(px-previous_x)-(previous_x-ax)*(py-previous_y)
                if cross < 0 then
                    renderer.triangle(ax,ay,previous_x,previous_y,px,py,cr,cg,cb,math.floor(a*0.25))
                else
                    renderer.triangle(ax,ay,px,py,previous_x,previous_y,cr,cg,cb,math.floor(a*0.25))
                end
                renderer.line(previous_x,previous_y,px,py,cr,cg,cb,a)
            end
            previous_x,previous_y=px,py
        end
    end)
    local smoke_materials = {
        'particle/vistasmokev1/vistasmokev1',
        'particle/vistasmokev1/vistasmokev1_smokegrenade',
        'particle/vistasmokev1/vistasmokev1_emods',
        'particle/vistasmokev1/vistasmokev1_emods_impactdust',
        'particle/vistasmokev1/vistasmokev1_fire'
    }
    local molotov_fire = {
        'particle/fire_burning_character/fire_env_fire_depthblend_oriented',
        'particle/fire_burning_character/fire_burning_character',
        'particle/fire_explosion_1/fire_explosion_1_oriented',
        'particle/fire_explosion_1/fire_explosion_1_bright',
        'particle/fire_burning_character/fire_burning_character_depthblend',
        'particle/fire_burning_character/fire_env_fire_depthblend'
    }
    local molotov_smoke = {
        'particle/particle_flares/particle_flare_gray',
        'particle/smoke1/smoke1_nearcull2',
        'particle/vistasmokev1/vistasmokev1_nearcull',
        'particle/smoke1/smoke1_nearcull',
        'particle/vistasmokev1/vistasmokev1_nearcull_nodepth',
        'particle/vistasmokev1/vistasmokev1_nearcull_fog',
        'particle/vistasmokev1/vistasmokev4_nearcull',
        'particle/smoke1/smoke1_nearcull3'
    }
    local saved = {}
    local function restore_materials()
        for _,item in pairs(saved) do
            local ok,current = pcall(function() return item.material:get_material_var_flag(item.flag) end)
            if ok and current == item.written then
                pcall(function() item.material:set_material_var_flag(item.flag,item.original) end)
            end
        end
        saved = {}
    end
    local function set_flag(path, flag, value)
        local key=path..':'..flag
        local item=saved[key]
        if not item then
            local ok,material=pcall(materialsystem.find_material,path)
            if not ok or not material then return end
            local ok2,original=pcall(function() return material:get_material_var_flag(flag) end)
            if not ok2 or type(original)~='boolean' then return end
            item={material=material,flag=flag,original=original,written=value}
            saved[key]=item
        end
        local ok=pcall(function() item.material:set_material_var_flag(flag,value) end)
        if ok then item.written=value end
    end
    local wire_state, wire_tick = '', 0
    local function update_wire()
        local smoke = wire.enabled:get() and wire.types:get('Smoke')
        local molotov = wire.enabled:get() and wire.types:get('Molotov')
        local state = tostring(smoke)..':'..tostring(molotov)
        local now=globals.realtime()
        if state~=wire_state then restore_materials(); wire_state=state; wire_tick=0 end
        if not smoke and not molotov then return end
        if now < wire_tick then return end
        wire_tick=now+2
        if smoke then
            for _,name in ipairs(smoke_materials) do
                set_flag(name,28,true)
                set_flag(name,3,true)
            end
            set_flag('particle/vistasmokev1/vistasmokev1_fire',2,true)
        end
        if molotov then
            for _,name in ipairs(molotov_fire) do set_flag(name,28,true) end
            for _,name in ipairs(molotov_smoke) do set_flag(name,2,true) end
        end
    end
    client.set_event_callback('paint_ui', update_wire)
    client.set_event_callback('level_init', function() saved={}; wire_tick=0; wire_state='' end)
    client.set_event_callback('shutdown', restore_materials)
    local fog_names={'fog_override','fog_enable','fog_start','fog_end','fog_maxdensity','fog_color'}
    local fog_saved, fog_values, next_fog = nil, nil, 0
    local function get_cvar(name)
        local ok,cv=pcall(function() return cvar[name] end)
        return ok and cv or nil
    end
    local function fog_restore()
        if not fog_saved then return end
        for name,value in pairs(fog_saved) do
            local cv=get_cvar(name)
            if cv then
                local ok = false
                if type(client.set_cvar) == 'function' then ok = pcall(client.set_cvar, name, value) end
                if not ok then pcall(function() cv:set_string(value) end) end
            end
        end
        fog_saved=nil; fog_values=nil
    end
    local function fog_update()
        if not fog.enabled:get() or not globals.mapname() then fog_restore(); return end
        if not fog_saved then
            fog_saved={}
            for _,name in ipairs(fog_names) do
                local cv=get_cvar(name)
                if cv then
                    local ok,value=pcall(function() return cv:get_string() end)
                    if ok and value~=nil then fog_saved[name]=value end
                end
            end
        end
        local r,g,b=fog.color:get()
        local start=fog.start:get()
        local finish=math.max(start+1,fog.finish:get())
        local values={
            fog_override='1', fog_enable='1', fog_start=tostring(start),
            fog_end=tostring(finish), fog_maxdensity=tostring(fog.density:get()/100),
            fog_color=string.format('%d %d %d',r,g,b)
        }
        local signature=table.concat({values.fog_start,values.fog_end,values.fog_maxdensity,values.fog_color},':')
        if signature==fog_values and globals.realtime()<next_fog then return end
        fog_values=signature; next_fog=globals.realtime()+1
        for _,name in ipairs(fog_names) do
            local cv=get_cvar(name)
            if cv and fog_saved[name]~=nil then
                local ok = false
                if type(client.set_cvar) == 'function' then ok = pcall(client.set_cvar, name, values[name]) end
                if not ok then pcall(function() cv:set_string(values[name]) end) end
            end
        end
    end
    local controller_saved, controller_map = {}, nil
    local function controller_restore()
        if controller_map and controller_map == globals.mapname() then
            for id, fields in pairs(controller_saved) do
                local ok, class = pcall(entity.get_classname, id)
                if ok and class == 'CFogController' then
                    for prop, item in pairs(fields) do
                        local read_ok, current = pcall(entity.get_prop, id, prop)
                        if read_ok and current == item.written then
                            pcall(entity.set_prop, id, prop, item.original)
                        end
                    end
                end
            end
        end
        controller_saved = {}; controller_map = nil
    end
    local function controller_update()
        if not fog.enabled:get() or not globals.mapname() then controller_restore(); return end
        local map = globals.mapname()
        if controller_map ~= map then controller_saved = {}; controller_map = map end
        local ok, controllers = pcall(entity.get_all, 'CFogController')
        if not ok or type(controllers) ~= 'table' then return end
        local r,g,b = fog.color:get()
        local packed = bit.bor(r, bit.lshift(g,8), bit.lshift(b,16), bit.lshift(255,24))
        local start = fog.start:get()
        local desired = {
            ['m_fog.enable'] = 1,
            ['m_fog.blend'] = 0,
            ['m_fog.colorPrimary'] = packed,
            ['m_fog.colorSecondary'] = packed,
            ['m_fog.start'] = start,
            ['m_fog.end'] = math.max(start + 1, fog.finish:get()),
            ['m_fog.maxdensity'] = fog.density:get() / 100
        }
        for _,id in ipairs(controllers) do
            local fields = controller_saved[id] or {}
            controller_saved[id] = fields
            for prop,value in pairs(desired) do
                local read_ok, old = pcall(entity.get_prop, id, prop)
                if read_ok and old ~= nil then
                    local item = fields[prop]
                    if not item then item = {original=old}; fields[prop] = item end
                    local write_ok = pcall(entity.set_prop, id, prop, value)
                    if write_ok then
                        local check_ok, actual = pcall(entity.get_prop, id, prop)
                        item.written = check_ok and actual or value
                    end
                end
            end
        end
    end
    client.set_event_callback('net_update_end', controller_update)
    client.set_event_callback('paint_ui', function()
        fog_update()
        if not fog.enabled:get() then controller_restore() end
    end)
    client.set_event_callback('shutdown', function()
        controller_restore()
        fog_restore()
    end)
end
do
    local png = '\137\080\078\071\013\010\026\010\000\000\000\013\073\072\068\082\000\000\000\050\000\000\000\050\008\006\000\000\000\030\063\136\177\000\000\009\057\073\068\065\084\120\218\197\153\109\144\150\085\025\199\127\247\189\015\187\044\187\018\065' ..
        '\032\111\043\209\144\130\224\128\141\096\186\188\057\164\067\130\032\209\228\208\224\100\214\068\101\141\159\148\081\167\208\015\216\128\031\052\177\070\197\098\212\025\199\044\146\130\024\089\066\041\178\220\016\036\134\154\161\140\000\091' ..
        '\121\113\129\100\023\210\133\221\127\031\252\031\231\120\251\220\207\243\236\139\211\061\115\207\238\125\158\235\186\206\255\156\235\058\215\219\073\036\209\007\079\021\208\153\025\027\014\012\005\234\253\221\006\188\005\028\171\128\183\219' ..
        '\079\161\015\022\145\026\072\127\096\001\240\037\160\209\011\041\246\028\003\094\006\158\003\126\013\252\215\050\186\122\003\034\233\165\070\002\128\005\192\143\128\209\006\250\034\176\015\104\001\078\155\118\032\048\010\152\004\092\227\133' ..
        '\182\000\223\002\054\246\118\049\189\089\072\048\137\171\189\195\135\128\219\129\017\214\244\031\128\163\192\025\211\215\025\252\116\224\060\240\038\240\048\112\145\053\248\167\094\153\153\164\158\190\005\255\093\043\233\188\164\129\254\222' ..
        '\166\242\207\139\166\029\104\222\199\051\050\187\253\246\228\140\036\126\083\191\187\129\175\003\203\129\085\192\028\107\101\034\048\006\248\184\249\078\089\107\127\005\142\216\212\150\091\011\187\035\121\041\032\191\125\174\145\212\187\149' ..
        '\230\252\254\019\239\244\105\073\143\072\154\043\105\132\164\036\162\073\060\054\087\210\026\211\202\188\061\153\243\003\111\185\051\146\068\094\137\200\214\047\004\046\240\248\073\219\251\012\224\059\246\090\149\060\063\007\214\000\059\128' ..
        '\145\192\096\107\167\013\056\014\180\103\206\163\074\057\131\082\011\137\015\222\167\128\155\128\069\192\020\160\095\134\246\148\093\233\118\003\027\099\211\106\000\006\153\230\063\192\027\192\223\128\131\062\244\179\129\133\145\249\133\231' ..
        '\028\176\007\216\000\060\011\028\040\023\115\242\022\018\024\026\128\123\129\091\061\126\024\248\157\093\235\009\160\198\158\232\051\192\060\211\052\002\127\044\163\141\171\034\154\205\192\046\123\184\119\173\153\203\128\089\246\104\000\235' ..
        '\128\021\222\136\226\139\041\098\111\085\254\123\147\164\051\182\227\167\036\093\090\194\070\215\072\106\151\244\093\127\247\183\125\023\123\251\155\230\054\243\172\041\033\119\130\164\039\141\225\172\164\037\025\140\239\191\121\046\245\030' ..
        '\051\239\149\052\217\099\035\037\173\150\180\200\116\215\073\090\156\113\183\015\073\026\019\029\238\172\252\048\118\145\105\195\179\205\178\174\179\236\069\158\107\148\233\039\027\139\036\125\175\152\171\046\166\137\187\204\240\156\039\174' ..
        '\177\159\015\207\010\143\119\250\251\156\164\071\037\109\244\247\091\146\110\049\077\154\241\066\137\164\175\072\058\110\218\141\230\061\231\239\078\211\172\136\230\091\107\045\038\198\036\073\119\103\023\147\093\196\066\019\174\247\247\036' ..
        '\073\255\242\216\079\037\077\052\109\149\164\089\146\174\145\052\060\002\027\204\160\057\002\079\230\255\230\200\092\195\111\195\045\107\086\036\127\146\164\117\166\061\040\233\050\211\174\247\216\194\024\123\152\032\149\052\068\082\171\164' ..
        '\191\091\011\019\036\157\148\212\102\223\095\202\143\127\082\210\166\104\193\245\222\173\108\028\041\248\183\016\119\126\099\222\082\178\231\026\195\041\099\170\049\198\086\099\078\037\165\177\054\030\182\240\105\146\170\077\220\030\157\145' ..
        '\108\112\138\065\110\143\076\225\073\073\023\023\161\009\255\095\028\105\078\230\045\038\051\149\212\047\058\035\237\146\254\097\108\211\204\027\028\069\085\096\026\042\169\195\054\139\164\007\077\056\223\223\213\069\038\171\151\244\085\073' ..
        '\227\036\205\144\180\076\210\102\243\117\248\240\038\145\169\036\030\235\048\205\102\243\204\176\140\091\045\051\187\160\048\247\124\243\061\232\239\077\150\053\052\062\035\223\054\209\020\171\171\083\210\243\254\173\095\142\123\158\025\237' ..
        '\234\097\073\059\037\189\097\055\121\090\210\202\072\147\225\080\174\244\111\103\077\187\211\188\225\153\149\227\094\003\134\231\141\109\136\177\202\216\223\095\200\075\182\057\036\221\017\045\042\041\230\179\061\094\039\169\081\210\189\222' ..
        '\221\189\017\160\111\022\001\020\254\095\022\209\237\245\057\089\097\089\117\057\110\059\104\052\128\191\195\227\173\198\078\008\094\237\145\187\125\077\210\161\018\177\160\212\059\082\210\030\073\071\036\013\051\127\252\014\147\116\212\115' ..
        '\140\232\166\236\128\229\144\249\131\059\110\151\212\063\117\085\087\007\052\059\049\155\004\252\062\074\085\042\121\238\001\158\112\090\241\168\211\150\037\150\087\021\037\125\095\118\194\249\184\243\172\039\204\091\105\033\135\115\185\073' ..
        '\150\247\103\099\031\093\112\110\131\243\152\026\087\119\007\042\168\073\004\092\105\096\035\128\175\249\013\207\012\224\135\025\190\233\254\251\227\104\236\017\151\202\199\188\153\073\153\090\228\159\198\088\099\204\000\131\011\081\003\162' ..
        '\195\089\173\156\188\085\210\112\184\019\248\130\023\116\198\223\079\059\021\223\102\218\056\245\126\198\201\225\064\224\102\096\053\240\011\239\236\047\129\197\069\202\134\236\243\174\049\246\051\230\247\154\040\209\001\186\197\190\091\146' ..
        '\086\149\041\061\099\155\127\221\103\162\222\089\064\083\005\246\222\100\218\122\243\190\158\057\083\165\074\235\213\198\152\026\179\036\077\073\163\062\211\056\239\222\059\110\040\080\066\197\178\038\143\003\075\125\038\030\002\094\002\174' ..
        '\005\134\120\103\147\034\069\218\016\211\108\055\207\112\203\056\110\153\165\230\196\216\222\049\214\079\135\022\083\193\011\057\006\124\214\131\027\034\115\232\202\057\031\161\248\001\120\005\120\193\231\163\211\234\030\228\122\037\141\000' ..
        '\036\150\055\200\052\055\251\000\111\177\140\032\051\201\217\196\128\229\160\235\034\140\249\061\252\081\034\214\238\060\166\082\151\123\189\164\199\162\216\211\105\025\146\052\186\068\210\056\218\052\109\230\185\211\227\143\074\154\215\013' ..
        '\087\028\194\198\250\056\032\046\181\240\057\057\209\060\246\227\181\078\027\190\111\158\153\078\230\036\105\185\163\115\161\076\027\105\166\023\032\023\108\051\162\018\161\090\210\128\018\113\044\096\155\099\158\165\241\066\006\187\038\120' ..
        '\058\231\144\007\129\195\036\029\136\234\129\083\146\182\120\098\121\113\084\176\016\162\141\024\032\233\005\203\010\069\221\129\144\067\021\089\076\224\127\202\152\007\075\034\181\157\158\004\154\128\027\129\001\238\004\038\153\131\150\152' ..
        '\174\195\029\197\112\158\102\059\150\224\134\117\085\133\193\045\052\183\047\180\140\013\254\190\221\115\156\042\018\083\018\099\027\224\070\072\147\049\085\165\081\195\109\157\133\207\142\098\069\118\242\243\246\253\195\128\009\246\060\213' ..
        '\192\021\166\249\119\133\045\207\078\211\098\222\026\203\186\212\029\252\085\158\171\170\072\252\194\024\235\141\057\001\146\016\124\004\108\245\078\044\201\153\060\120\141\045\254\059\207\187\001\240\128\101\236\044\227\182\227\223\118\250' ..
        '\255\007\252\125\050\234\196\052\149\240\154\024\099\135\049\011\232\076\163\124\232\109\199\129\005\222\161\206\200\188\098\205\189\105\215\058\053\242\251\099\220\006\221\021\185\089\074\108\072\098\218\035\230\013\113\105\042\208\234\057' ..
        '\226\214\108\048\171\078\099\091\224\142\255\219\033\143\075\051\253\220\103\157\062\076\205\168\178\043\050\025\217\143\143\004\062\097\190\213\238\050\118\084\144\043\133\243\214\001\220\102\222\196\178\070\090\182\034\019\236\202\096\185' ..
        '\194\024\127\022\225\038\235\227\071\217\147\172\206\084\103\179\093\061\054\248\123\171\227\192\062\073\039\114\074\213\074\211\114\044\099\159\227\194\214\168\101\180\201\115\199\088\066\138\050\042\198\158\102\212\221\226\150\230\141\209' ..
        '\120\001\168\005\230\219\083\132\241\122\183\069\127\235\221\170\238\102\007\093\230\073\045\099\162\083\242\160\249\069\062\051\181\198\016\052\179\208\024\091\062\096\198\069\252\243\253\094\113\067\102\007\015\187\160\193\247\027\173\238' ..
        '\134\076\041\018\197\187\211\229\071\210\229\150\213\234\102\029\046\208\014\101\232\027\140\237\007\217\120\149\022\241\038\077\081\127\182\000\172\116\109\241\140\027\216\213\222\181\054\231\087\123\202\120\024\202\028\124\128\215\044\171' ..
        '\205\178\171\129\201\158\115\058\112\191\211\246\171\050\024\069\145\088\017\132\238\114\242\118\173\009\239\118\019\123\171\127\191\196\007\053\084\126\105\031\093\168\006\121\029\192\120\143\111\245\220\119\025\223\231\140\237\213\236\230' ..
        '\101\053\146\122\087\118\003\215\123\119\094\006\166\185\032\194\129\176\046\218\189\190\184\223\086\164\229\058\207\017\110\128\175\116\231\190\211\152\118\155\046\205\211\072\252\189\205\174\112\128\053\052\046\138\041\099\125\221\112\040' ..
        '\071\070\079\053\130\101\054\120\014\162\058\233\085\031\250\081\118\012\031\154\055\205\137\186\059\252\255\020\096\191\109\118\160\111\145\150\185\097\209\156\169\079\122\117\077\238\191\205\094\200\055\060\215\199\060\247\126\224\114\099' ..
        '\218\081\044\123\200\091\200\030\011\111\140\210\144\090\215\203\099\045\124\123\005\233\072\119\076\139\040\119\027\235\185\106\163\244\165\209\152\254\082\201\066\186\034\219\060\102\230\144\184\125\222\247\134\027\220\206\105\238\133\183' ..
        '\202\243\094\205\150\253\043\207\053\055\074\088\175\142\112\125\120\222\018\055\086\155\221\032\184\079\082\151\219\156\231\163\107\132\068\061\191\163\047\023\237\071\120\174\179\158\251\062\215\040\155\242\110\172\210\018\246\250\138\237' ..
        '\117\177\199\106\189\091\071\123\016\197\187\027\237\143\000\107\061\103\002\124\209\247\137\249\231\178\132\070\110\136\122\180\045\174\141\235\163\155\039\062\162\055\220\116\213\123\206\150\008\199\013\149\222\033\198\105\195\248\072\064' ..
        '\227\071\104\078\229\204\172\049\194\049\062\047\029\162\076\147\225\068\116\189\080\248\063\044\164\016\093\039\156\048\166\162\027\154\119\207\030\106\138\075\108\175\109\125\232\106\123\018\095\046\112\127\121\127\094\189\243\063\251\149' ..
        '\111\048\107\027\063\013\000\000\000\000\073\069\078\068\174\066\096\130'
    local texture, saved, warned = nil, nil, nil
    local active, conflict, next_check = false, false, 0
    local ok, lib = pcall(function()
        if ffi.os ~= 'Windows' then error('unsupported OS reported by LuaJIT: ' .. tostring(ffi.os)) end
        if ffi.abi('64bit') then error('64-bit process: Annesty pointer layout requires 32-bit process') end
        local cdef_ok, cdef_error = pcall(ffi.cdef, [[
            typedef struct { int x; int y; } radiant_native_icon_vec2;
            typedef struct { char pad[4]; int texture_id; int texture_offset; char pad2[4]; radiant_native_icon_vec2 size; } radiant_native_icon_tab;
            typedef struct { void *base; void *allocation_base; unsigned long allocation_protect; size_t region_size; unsigned long state; unsigned long protect; unsigned long type; } radiant_native_memory_info;
            size_t __stdcall VirtualQuery(const void*, radiant_native_memory_info*, size_t);
        ]])
        local types_ok, types_error = pcall(function()
            ffi.typeof('radiant_native_icon_tab')
            ffi.typeof('radiant_native_memory_info')
        end)
        if not types_ok then error('FFI declarations failed: ' .. tostring(cdef_error or types_error)) end
        if type(ffi.load) == 'function' then
            local dll_ok, kernel = pcall(ffi.load, 'kernel32')
            if dll_ok then
                local symbol_ok, symbol = pcall(function() return kernel.VirtualQuery end)
                if symbol_ok and symbol ~= nil then
                    return {VirtualQuery = function(address, info, size) return symbol(address, info, size) end}
                end
            end
        end
        if type(client.find_signature) ~= 'function' then error('engine WinAPI resolver unavailable') end
        local function find(pattern)
            local addr = client.find_signature('engine.dll', pattern)
            if not addr then return nil end
            return tonumber(ffi.cast('uintptr_t', addr))
        end
        local jump = find('\xFF\xE1')
        local proc_call = find('\xFF\x15\xCC\xCC\xCC\xCC\xA3\xCC\xCC\xCC\xCC\xEB\x05')
        local module_call = find('\xFF\x15\xCC\xCC\xCC\xCC\x85\xC0\x74\x0B')
        if not jump or not proc_call or not module_call then
            error('engine WinAPI resolver signatures not found')
        end
        local function import_target(site)
            return ffi.cast('uint32_t**', ffi.cast('uint32_t', site) + 2)[0][0]
        end
        local get_proc = import_target(proc_call)
        local get_module = import_target(module_call)
        if get_proc == 0 or get_module == 0 then error('engine WinAPI imports not found') end
        local call_proc = ffi.cast('uint32_t(__fastcall*)(unsigned int, unsigned int, uint32_t, const char*)', jump)
        local call_module = ffi.cast('uint32_t(__fastcall*)(unsigned int, unsigned int, const char*)', jump)
        local call_query = ffi.cast('uint32_t(__fastcall*)(unsigned int, unsigned int, const void*, void*, uint32_t)', jump)
        local module = call_module(get_module, 0, 'kernel32.dll')
        if module == 0 then error('kernel32 module not found') end
        local query = call_proc(get_proc, 0, module, 'VirtualQuery')
        if query == 0 then error('VirtualQuery export not found') end
        return {VirtualQuery = function(address, info, size) return call_query(query, 0, address, info, size) end}
    end)
    local init_error = not ok and tostring(lib) or nil
    if not ok then lib = nil end
    local function warn(message)
        if warned ~= message then
            warned = message
        end
    end
    local function valid_range(address, length, write)
        if not lib or not address or address < 65536 or address + length > 4294967295 then return false end
        local info = ffi.new('radiant_native_memory_info[1]')
        if lib.VirtualQuery(ffi.cast('const void*', address), info, ffi.sizeof(info[0])) == 0 then return false end
        local m = info[0]
        local base = tonumber(ffi.cast('uintptr_t', m.base))
        local protection = tonumber(m.protect)
        local base_protection = bit.band(protection, 0xff)
        if m.state ~= 0x1000 or bit.band(protection, 0x100) ~= 0 or base_protection == 1 then return false end
        if address < base or address + length > base + tonumber(m.region_size) then return false end
        if write then
            return base_protection == 4 or base_protection == 8 or base_protection == 0x40 or base_protection == 0x80
        end
        return base_protection == 2 or base_protection == 4 or base_protection == 8 or base_protection == 0x20 or base_protection == 0x40 or base_protection == 0x80
    end
    local function resolve_icon()
        if not lib then return nil, 'init failed: ' .. tostring(init_error) .. ' | OS=' .. tostring(ffi.os) .. ', arch=' .. tostring(ffi.arch) .. ', 64bit=' .. tostring(ffi.abi('64bit')) end
        local root = 0x43479a00
        if not valid_range(root, 4, false) then return nil, 'root address unavailable' end
        local parent = tonumber(ffi.cast('uint32_t*', root)[0])
        if not valid_range(parent + 4, 4, false) then return nil, 'tab pointer unavailable' end
        local obj = tonumber(ffi.cast('uint32_t*', parent)[1])
        local address = obj + 124
        if obj == 0 or not valid_range(address, ffi.sizeof('radiant_native_icon_tab'), true) then
            return nil, 'icon structure unavailable or not writable'
        end
        return ffi.cast('radiant_native_icon_tab*', address), nil, address
    end
    local function restore()
        if not saved then return end
        local icon, _, address = resolve_icon()
        if icon and address == saved.address and icon.texture_id == texture then
            icon.texture_id = saved.id
            icon.texture_offset = saved.offset
            icon.size.x = saved.x
            icon.size.y = saved.y
        end
        saved = nil
        active = false
    end
    client.set_event_callback('paint_ui', function()
        if conflict then return end
        local now = globals.realtime()
        if now < next_check then return end
        next_check = now + 0.5
        local icon, err, address = resolve_icon()
        if not icon then
            if saved then saved = nil; active = false end
            warn(err)
            return
        end
        local size = 50
        if not texture then
            local loaded, result = pcall(renderer.load_png, png, size, size)
            if not loaded or type(result) ~= 'number' or result < 0 then
                warn('PNG load failed: ' .. tostring(result)); return
            end
            texture = result
        end
        if saved and saved.address ~= address then saved = nil; active = false end
        if not saved then
            local x, y, id, offset = tonumber(icon.size.x), tonumber(icon.size.y), tonumber(icon.texture_id), tonumber(icon.texture_offset)
            if x < 1 or y < 1 or x > 512 or y > 512 or id < 0 or offset < 0 or offset > 16384 then
                warn(string.format('unexpected icon fields: texture=%d, offset=%d, size=%dx%d, menu=%s; no changes made',
                    id, offset, x, y, tostring(ui.is_menu_open()))); return
            end
            saved = {address=address, id=id, offset=offset, x=x, y=y}
        elseif icon.texture_id ~= texture then
            saved = nil; active = false; conflict = true
            warn('icon changed by another script; unload it and reload Radiant')
            return
        end
        icon.texture_id = texture
        icon.texture_offset = 0
        icon.size.x, icon.size.y = size, size
        if not active then
            active = true
            warned = nil
        end
    end)
    client.set_event_callback('shutdown', restore)
end

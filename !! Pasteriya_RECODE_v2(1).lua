do
    local steamname = panorama.open("CSGOHud").MyPersonaAPI.GetName()
    euphemia = (euphemia_data and euphemia_data()) or {
        username = "Pasteriya user",
        build = "recode"
    }

    local function lerp(a, b, t)
        return a + ((b - a) * t)
    end

    local screen_width, screen_height = client.screen_size()
    vector = require("vector")
    local y = 0
    local alpha = 255

    local boot_presets = {}
    local boot_features = {}
    local boot_last_hits = {}
    do
        local ok1, pdata = pcall(database.read, "pasteriya_presets_v3")
        if ok1 and type(pdata) == "table" then
            for i = 1, #pdata do
                boot_presets[#boot_presets + 1] = pdata[i].name or ("Preset " .. i)
            end
        end
        local ok2, old_log = pcall(database.read, "pasteriya_last_session")
        if ok2 and type(old_log) == "table" then
            boot_features = old_log.features or {}
            boot_last_hits = old_log.hits or {}
        end
    end

    client.set_event_callback("paint_ui", function()
        local screen = vector(client.screen_size())
        local size = vector(screen.x, screen.y)
        local sizing = lerp(0.1, 0.9, (math.sin(globals.realtime() * 0.9) * 0.5) + 0.5)
        local rotation = lerp(0, 360, globals.realtime() % 1)
        alpha = lerp(alpha, 0, globals.frametime() * 0.5)
        y = lerp(y, 20, globals.frametime() * 2)
        renderer.rectangle(0, 0, size.x, size.y, 13, 13, 13, alpha)
        renderer.circle_outline(screen.x / 2, screen.y / 2, 255, 255, 255, alpha, 20, rotation, sizing, 3)
        renderer.text(screen.x / 2, (screen.y / 2) + 40, 255, 255, 255, alpha, "c", 0, "Loading...")
        renderer.text(screen.x / 2, (screen.y / 2) + 60, 255, 255, 255, alpha, "c", 0, "Welcome - Pasteriya [recode]")
        renderer.text(screen.x / 2, (screen.y / 2) + 80, 255, 255, 255, alpha, "c", 0, "Owner - lordyuri")

        local left_x = 20
        local right_x = size.x - 20
        local info_y = 30

        if #boot_presets > 0 then
            renderer.text(left_x, info_y, 255, 255, 255, alpha, "", 0, "Saved presets:")
            info_y = info_y + 14
            for i = 1, math.min(#boot_presets, 8) do
                renderer.text(left_x + 10, info_y, 255, 255, 255, alpha, "", 0, "› " .. boot_presets[i])
                info_y = info_y + 12
            end
            if #boot_presets > 8 then
                renderer.text(left_x + 10, info_y, 255, 255, 255, alpha, "", 0, "... +" .. (#boot_presets - 8) .. " more")
                info_y = info_y + 12
            end
            info_y = info_y + 6
        end

        if #boot_features > 0 then
            renderer.text(left_x, info_y, 255, 255, 255, alpha, "", 0, "Active features:")
            info_y = info_y + 14
            for i = 1, math.min(#boot_features, 10) do
                renderer.text(left_x + 10, info_y, 255, 255, 255, alpha, "", 0, "› " .. boot_features[i])
                info_y = info_y + 12
            end
            info_y = info_y + 6
        end

        if #boot_last_hits > 0 then
            local hit_y = 30
            renderer.text(right_x, hit_y, 255, 255, 255, alpha, "r", 0, "Last session hits:")
            hit_y = hit_y + 14
            for i = 1, math.min(#boot_last_hits, 10) do
                renderer.text(right_x, hit_y, 255, 255, 255, alpha, "r", 0, boot_last_hits[i])
                hit_y = hit_y + 12
            end
        end
    end)

    local c_entity = require("gamesense/entity")
    images = require("gamesense/images")
    weapons = require("gamesense/csgo_weapons")
    base64 = require("gamesense/base64")
    clipboard = require("gamesense/clipboard")
    steamworks = require("gamesense/steamworks")
    color_r, color_g, color_b, color_a = 255, 255, 0, 255
    local client_set_event_callback, client_unset_event_callback = client.set_event_callback, client.unset_event_callback
    local entity_get_local_player, entity_get_player_weapon, entity_get_prop = entity.get_local_player, entity.get_player_weapon, entity.get_prop
    ui_get, ui_set, ui_set_callback, ui_set_visible, ui_reference, ui_new_checkbox, ui_new_slider = ui.get, ui.set, ui.set_callback, ui.set_visible, ui.reference, ui.new_checkbox, ui.new_slider
    X, Y = client.screen_size()
    notify_data = {}
    ref = {
        aa_enable = ui.reference("AA", "anti-aimbot angles", "Enabled"),
        pitch = ui.reference("AA", "anti-aimbot angles", "pitch"),
        pitch_value = select(2, ui.reference("AA", "anti-aimbot angles", "pitch")),
        yaw_base = ui.reference("AA", "anti-aimbot angles", "yaw base"),
        yaw = ui.reference("AA", "anti-aimbot angles", "yaw"),
        yaw_value = select(2, ui.reference("AA", "anti-aimbot angles", "yaw")),
        yaw_jitter = ui.reference("AA", "Anti-aimbot angles", "Yaw Jitter"),
        yaw_jitter_value = select(2, ui.reference("AA", "Anti-aimbot angles", "Yaw Jitter")),
        body_yaw = ui.reference("AA", "Anti-aimbot angles", "Body yaw"),
        body_yaw_value = select(2, ui.reference("AA", "Anti-aimbot angles", "Body yaw")),
        freestand_body_yaw = ui.reference("AA", "Anti-aimbot angles", "freestanding body yaw"),
        edgeyaw = ui.reference("AA", "anti-aimbot angles", "edge yaw"),
        freestand = {ui.reference("AA", "anti-aimbot angles", "freestanding")},
        roll = ui.reference("AA", "anti-aimbot angles", "roll"),
        slide = {ui.reference("AA", "other", "slow motion")},
        fakeduck = ui.reference("rage", "other", "duck peek assist"),
        quick_peek = {ui.reference("rage", "other", "quick peek assist")},
        doubletap = {ui.reference("RAGE", "Aimbot", "double tap")},
        aimbot_enabled = ui.reference("RAGE", "Aimbot", "Enabled")
    }

    reference = {
        double_tap = {ui.reference("RAGE", "Aimbot", "Double tap")},
        duck_peek_assist = ui.reference("RAGE", "Other", "Duck peek assist"),
        pitch = {ui.reference("AA", "Anti-aimbot angles", "Pitch")},
        yaw_base = ui.reference("AA", "Anti-aimbot angles", "Yaw base"),
        yaw = {ui.reference("AA", "Anti-aimbot angles", "Yaw")},
        yaw_jitter = {ui.reference("AA", "Anti-aimbot angles", "Yaw jitter")},
        body_yaw = {ui.reference("AA", "Anti-aimbot angles", "Body yaw")},
        freestanding_body_yaw = ui.reference("AA", "anti-aimbot angles", "Freestanding body yaw"),
        edge_yaw = ui.reference("AA", "Anti-aimbot angles", "Edge yaw"),
        freestanding = {ui.reference("AA", "Anti-aimbot angles", "Freestanding")},
        roll = ui.reference("AA", "Anti-aimbot angles", "Roll"),
        on_shot_anti_aim = {ui.reference("AA", "Other", "On shot anti-aim")},
        slow_motion = {ui.reference("AA", "Other", "Slow motion")},
        aa_enable = ui.reference("AA", "anti-aimbot angles", "Enabled")
    }

    prev_simulation_time = 0
    function time_to_ticks(t)
        return math.floor(0.5 + (t / globals.tickinterval()))
    end

    diff_sim = 0
    function sim_diff()
        current_simulation_time = time_to_ticks(entity.get_prop(entity.get_local_player(), "m_flSimulationTime"))
        diff = current_simulation_time - prev_simulation_time
        prev_simulation_time = current_simulation_time
        diff_sim = diff
        return diff_sim
    end

    function rgba_to_hex(b, c, d, e)
        return string.format("%02x%02x%02x%02x", b, c, d, e)
    end

    function text_fade_animation(speed, r, g, b, a, text)
        local final_text = ""
        local curtime = globals.curtime()
        for i = 0, #text do
            local color = rgba_to_hex(r, g, b, a * math.abs(1 * math.cos(((2 * speed * curtime) / 4) + ((i * 5) / 30))))
            final_text = final_text .. "\a" .. color .. text:sub(i, i)
        end
        return final_text
    end

    function text_fade_animation_guwno(speed, r, g, b, a, text)
        local final_text = ""
        local curtime = globals.curtime()
        for i = 0, #text do
            local color = rgba_to_hex(r, g, b, a * math.abs(1 * math.cos(((2 * speed * curtime) / 4) - ((i * 5) / 30))))
            final_text = final_text .. "\a" .. color .. text:sub(i, i)
        end
        return final_text
    end

    function gradient_text(text, speed, r, g, b, a)
        local final_text = ""
        local curtime = globals.curtime()
        local center = math.floor(#text / 2) + 1
        for i = 1, #text do
            local distance = math.abs(i - center)
            a = 255 - math.abs(255 * math.sin(((speed * curtime) / 4) - ((distance * 4) / 20)))
            local col = rgba_to_hex(r, g, b, a)
            final_text = final_text .. "\a" .. col .. text:sub(i, i)
        end
        return final_text
    end

        venture_active = false
        venture_timer = 0
        venture_restrict = 0
        venture_duration = 2.0

    globals_frametime = globals.frametime
    globals_tickinterval = globals.tickinterval
    entity_is_enemy = entity.is_enemy
    entity_is_dormant = entity.is_dormant
    entity_is_alive = entity.is_alive
    entity_get_origin = entity.get_origin
    entity_get_player_resource = entity.get_player_resource
    table_insert = table.insert
    math_floor = math.floor
    last_press = 0
    direction = 0
    anti_aim_on_use_direction = 0
    cheked_ticks = 0
    delayed_jitter_state = {} 
    local E_POSE_PARAMETERS = {
        STRAFE_YAW = 0,
        STAND = 1,
        LEAN_YAW = 2,
        SPEED = 3,
        LADDER_YAW = 4,
        LADDER_SPEED = 5,
        JUMP_FALL = 6,
        MOVE_YAW = 7,
        MOVE_BLEND_CROUCH = 8,
        MOVE_BLEND_WALK = 9,
        MOVE_BLEND_RUN = 10,
        BODY_YAW = 11,
        BODY_PITCH = 12,
        AIM_BLEND_STAND_IDLE = 13,
        AIM_BLEND_STAND_WALK = 14,
        AIM_BLEND_STAND_RUN = 14,
        AIM_BLEND_CROUCH_IDLE = 16,
        AIM_BLEND_CROUCH_WALK = 17,
        DEATH_YAW = 18
    }

    function contains(source, target)
        for id, name in pairs(ui.get(source)) do
            if name == target then return true end
        end
        return false
    end

    local function get_backtrack_value(e)
        if e.backtrack ~= nil then
            return math.max(math.floor(e.backtrack + 0.5), 0)
        end
        if e.tick ~= nil then
            return math.max(globals.tickcount() - e.tick, 0)
        end
        return 0
    end

    local function format_shot_context(pre_data)
        if pre_data == nil then
            return "hc: 0 | bt: 0"
        end
        return string.format("hc: %d | bt: %d", pre_data.hit_chance or 0, pre_data.backtrack or 0)
    end

    hit_data_store = {}

    way_timer = 0
    way_current_value = 2

    function render_rect_outline(x, y, w, h, r, g, b, a)
        renderer.line(x, y, x + w, y, r, g, b, a)
        renderer.line(x, y, x, y + h, r, g, b, a)
        renderer.line(x, y + h, x + w, y + h, r, g, b, a)
        renderer.line(x + w, y, x + w, y + h, r, g, b, a)
    end

    function intersect(x, y, width, height)
        local cx, cy = ui.mouse_position()
        return (cx >= x) and (cx <= (x + width)) and (cy >= y) and (cy <= (y + height))
    end

    local function is_defensive(index)
        cheked_ticks = math.max(entity.get_prop(index, "m_nTickBase"), cheked_ticks or 0)
        return (math.abs(entity.get_prop(index, "m_nTickBase") - cheked_ticks) > 2) and (math.abs(entity.get_prop(index, "m_nTickBase") - cheked_ticks) < 14)
    end

    settings = {}
    anti_aim_settings = {}
    anti_aim_states = {"Global", "Standing", "Moving", "Slow motion", "Crouching", "Crouching & moving", "In air", "In air & crouching", "No exploits", "On use"}
    anti_aim_different = {"", " ", "  ", "   ", "    ", "     ", "      ", "       ", "        ", "         "}
    text1 = ui.new_label("AA", "Anti-aimbot angles", ".")
    text2 = ui.new_label("AA", "Anti-aimbot angles", ".")
    text3 = ui.new_label("AA", "Anti-aimbot angles", " ")
    current_tab = ui.new_combobox("AA", "Anti-aimbot angles", "\n ", {"Info", "Anti-Aim", "Visuals", "Misc", "Config"})
    current_color = ui.new_color_picker("AA", "Anti-aimbot angles", "colormenu", 255, 255, 255)
    current_state_menu = ui.new_combobox("AA", "Anti-aimbot angles", "\n ", "builder", "keybinds", "other")
    settings.anti_aim_state = ui.new_combobox("AA", "Anti-aimbot angles", "condition", anti_aim_states)
    pusto2 = ui.new_label("AA", "Anti-aimbot angles", "\n")
    visual_ = ui.new_label("AA", "Anti-aimbot angles", "› Visuals")
    polosa = ui.new_label("AA", "Anti-aimbot angles", "━━━━━━━━━━━━━━━━━━━━━━━━━━━")
    master_switch = ui.new_checkbox("AA", "Anti-aimbot angles", "› Hitlogs")
    hitlog_hit_color = ui.new_color_picker("AA", "Anti-aimbot angles", "   Hit colour", 124, 252, 0, 255)
    hitlog_miss_color = ui.new_color_picker("AA", "Anti-aimbot angles", "   Miss colour", 219, 99, 96, 255)
    damage_ind = ui.new_checkbox("AA", "Anti-aimbot angles", "› 3D hitmarker")
    aspectratio = ui.new_checkbox("AA", "Anti-aimbot angles", "› Aspect ratio")
    aspect_ratio_slider = nil
    function apply_aspect_ratio()
        if not ui.get(aspectratio) then
            client.set_cvar("r_aspectratio", 0)
            return
        end

        if aspect_ratio_slider then
            local percent = ui.get(aspect_ratio_slider) / 100
            local multiplier = 2 - percent
            local w, h = client.screen_size()
            local value = (w * multiplier) / h
            if multiplier == 1 then value = 0 end
            client.set_cvar("r_aspectratio", value)
        end
    end

    aspect_ratio_slider = ui.new_slider("AA", "Anti-aimbot angles", "   › Ratio value", 0, 200, 100, true, "%")
    ui.set_callback(aspectratio, apply_aspect_ratio)
    ui.set_callback(aspect_ratio_slider, apply_aspect_ratio)
    local last_w, last_h = client.screen_size()
    client.set_event_callback("paint", function()
        local w, h = client.screen_size()
        if (w ~= last_w) or (h ~= last_h) then
            last_w, last_h = w, h
            apply_aspect_ratio()
        end
    end)

    thirdperson = ui.new_checkbox("AA", "Anti-aimbot angles", "› Third person")
    thirdperson_distance = ui.new_slider("AA", "Anti-aimbot angles", "   › Thirdperson distance", 30, 200, 150, true, "")
    function apply_thirdperson()
        if ui.get(thirdperson) then
            client.exec("cam_idealdist " .. ui.get(thirdperson_distance))
        else
            client.exec("cam_idealdist 0")
            client.exec("thirdperson")
        end
    end

    ui.set_callback(thirdperson, apply_thirdperson)
    ui.set_callback(thirdperson_distance, apply_thirdperson)
    mindamageind = ui.new_checkbox("AA", "Anti-aimbot angles", "› Damage Indicator")
    inds = ui.new_checkbox("AA", "Anti-aimbot angles", "› Crosshair Indicators")
    indcolors = ui.new_color_picker("AA", "Anti-aimbot angles", "Snap lines color", 255, 255, 255, 255)
    bullet_tracer_enable = ui.new_checkbox("AA", "Anti-aimbot angles", "› Bullet tracers")
    bullet_tracer_clr = ui.new_color_picker("AA", "Anti-aimbot angles", "   › Tracer color", 255, 255, 255, 255)
    viewmodel = ui.new_checkbox("AA", "Anti-aimbot angles", "› Viewmodel")
    viewmodel_fov = ui.new_slider("AA", "Anti-aimbot angles", "   › Viewmodel FOV", -180, 180, 68, true, "")
    viewmodel_offset_x = ui.new_slider("AA", "Anti-aimbot angles", "   › Offset X", -180, 180, 25, true, "")
    viewmodel_offset_y = ui.new_slider("AA", "Anti-aimbot angles", "   › Offset Y", -180, 180, 0, true, "")
    viewmodel_offset_z = ui.new_slider("AA", "Anti-aimbot angles", "   › Offset Z", -180, 180, -15, true, "")

    function apply_viewmodel()
        if ui.get(viewmodel) then
            client.set_cvar("viewmodel_fov", ui.get(viewmodel_fov) * 0.8)
            client.set_cvar("viewmodel_offset_x", ui.get(viewmodel_offset_x) * 0.1)
            client.set_cvar("viewmodel_offset_y", ui.get(viewmodel_offset_y) * 0.1)
            client.set_cvar("viewmodel_offset_z", ui.get(viewmodel_offset_z) * 0.1)
        else
            client.set_cvar("viewmodel_fov", 68 * 0.8)
            client.set_cvar("viewmodel_offset_x", 25 * 0.1)
            client.set_cvar("viewmodel_offset_y", 0 * 0.1)
            client.set_cvar("viewmodel_offset_z", -15 * 0.1)
        end
    end

    ui.set_callback(viewmodel, apply_viewmodel)
    ui.set_callback(viewmodel_fov, apply_viewmodel)
    ui.set_callback(viewmodel_offset_x, apply_viewmodel)
    ui.set_callback(viewmodel_offset_y, apply_viewmodel)
    ui.set_callback(viewmodel_offset_z, apply_viewmodel)

    client.set_event_callback("shutdown", function()
        client.set_cvar("viewmodel_fov", 68 * 0.8)
        client.set_cvar("viewmodel_offset_x", 25 * 0.1)
        client.set_cvar("viewmodel_offset_y", 0 * 0.1)
        client.set_cvar("viewmodel_offset_z", -15 * 0.1)
    end)
    scope_master_switch = ui.new_checkbox("AA", "Anti-aimbot angles", "› Custom scope")
    scope_color_picker = ui.new_color_picker("AA", "Anti-aimbot angles", "   › Scope lines color", 0, 0, 0, 255)
    scope_initial_pos = ui.new_slider("AA", "Anti-aimbot angles", "   › Initial position", 0, 500, 190)
    scope_offset = ui.new_slider("AA", "Anti-aimbot angles", "   › Offset", 0, 500, 15)
    scope_fade_speed = ui.new_slider("AA", "Anti-aimbot angles", "   › Fade speed", 3, 20, 12, true, 'fr', 1, { [3] = 'Off' })
    keybinds_enabled = ui.new_checkbox("AA", "Anti-aimbot angles", "› Keybinds list")
    keybinds_color = ui.new_color_picker("AA", "Anti-aimbot angles", "   › Keybinds color", 255, 255, 255, 255)
    keybinds_visible_binds = ui.new_multiselect("AA", "Anti-aimbot angles", "   › Visible binds", "Double tap", "Hide shots", "Fake duck", "Slow walk", "Min damage", "Safe point", "Body aim", "Quick peek", "Freestanding", "Ping spike")
    keybinds_rename_bind = ui.new_combobox("AA", "Anti-aimbot angles", "   › Rename bind", "Double tap", "Hide shots", "Fake duck", "Slow walk", "Min damage", "Safe point", "Body aim", "Quick peek", "Freestanding", "Ping spike")
    keybinds_new_name = ui.new_textbox("AA", "Anti-aimbot angles", "   › New bind name")
    keybinds_apply_rename = ui.new_button("AA", "Anti-aimbot angles", "   Apply rename", function()
        local selected = ui.get(keybinds_rename_bind)
        local new_name = ui.get(keybinds_new_name)
        if new_name == "" then
            keybinds_custom_names[selected] = nil
        else
            keybinds_custom_names[selected] = new_name
        end
        database.write("pasteriya_keybinds_custom_names", keybinds_custom_names)
    end)
    nile2 = ui.new_label("AA", "Anti-aimbot angles", "\n")
    other_ = ui.new_label("AA", "Anti-aimbot angles", "› Other")
    nile2 = ui.new_label("AA", "Anti-aimbot angles", "━━━━━━━━━━━━━━━━━━━━━━━━━━━")
    clanTag = ui.new_checkbox("AA", "Anti-aimbot angles", "› Clantag")
    trashTalk = ui.new_checkbox("AA", "Anti-aimbot angles", "› Trashtalk")
    trashTalk_vibor = ui.new_multiselect("AA", "Anti-aimbot angles", "Trashtalk", "Kill", "Death")
    watermarkEnable = ui.new_checkbox("AA", "Anti-aimbot angles", "› Watermark")
    watermark_mode = ui.new_combobox("AA", "Anti-aimbot angles", "Watermark", {"Default", "Phobic", "Cringe"})
    misc_ = ui.new_label("AA", "Anti-aimbot angles", "› Misc")
    line3 = ui.new_label("AA", "Anti-aimbot angles", "━━━━━━━━━━━━━━━━━━━━━━━━━━━")
    fastladder = ui.new_checkbox("AA", "Anti-aimbot angles", "› Fast Ladder")
    local force_safe_point = ui.reference("RAGE", "Aimbot", "Force safe point")
    recharge = ui.new_checkbox("AA", "Anti-aimbot angles", "› Unsafe Charge")
    animationsEnabled = ui.new_checkbox("AA", "Anti-aimbot angles", "› Anim Breakers")
    animations = ui.new_multiselect("AA", "Anti-aimbot angles", "selection:", "Kinguru", "Static legs", "Leg fucker", "Moonwalk")
    console_filter = ui.new_checkbox("AA", "Anti-aimbot angles", "› Console Filter")
    buy_bot_enabled = ui.new_checkbox("AA", "Anti-aimbot angles", "› Buy Bot")
    buy_bot_primary = ui.new_combobox("AA", "Anti-aimbot angles", "   › Primary", 
        "None", "Autosnipers", "Scout", "AWP", "AK-47 / M4", "AUG / SG553", "Famas", 
        "Negev", "M249", "MP7 / MP5", "MP9 / Mac-10", "UMP-45", "P90", "Bizon", 
        "Nova", "XM1014", "Mag7 / Sawed-Off"
    )
    buy_bot_secondary = ui.new_combobox("AA", "Anti-aimbot angles", "   › Secondary", 
        "None", "R8 / Deagle", "Tec-9 / Five-S / CZ-75", "P-250", "Duals"
    )
    buy_bot_utility = ui.new_multiselect("AA", "Anti-aimbot angles", "   › Utility", 
        "Kevlar", "Helmet", "Defuser", "Taser", "HE", "Molotov", "Smoke", "Flashbang", "Decoy"
    )

    primary_cmds = {
        ["Autosnipers"] = "scar20",
        ["Scout"] = "ssg08",
        ["AWP"] = "awp",
        ["AK-47 / M4"] = "ak47",
        ["AUG / SG553"] = "sg556",
        ["Famas"] = "famas",
        ["Negev"] = "negev",
        ["M249"] = "m249",
        ["MP7 / MP5"] = "mp7",
        ["MP9 / Mac-10"] = "mp9",
        ["UMP-45"] = "ump45",
        ["P90"] = "p90",
        ["Bizon"] = "bizon",
        ["Nova"] = "nova",
        ["XM1014"] = "xm1014",
        ["Mag7 / Sawed-Off"] = "mag7"
    }

    secondary_cmds = {
        ["R8 / Deagle"] = "deagle",
        ["Tec-9 / Five-S / CZ-75"] = "tec9",
        ["P-250"] = "p250",
        ["Duals"] = "elite"
    }

    utility_cmds = {
        ["Kevlar"] = "vest",
        ["Helmet"] = "vesthelm",
        ["Defuser"] = "defuser",
        ["Taser"] = "taser",
        ["HE"] = "hegrenade",
        ["Molotov"] = "molotov",
        ["Smoke"] = "smokegrenade",
        ["Flashbang"] = "flashbang",
        ["Decoy"] = "decoy"
    }
for i = 1, #anti_aim_states do
    anti_aim_settings[i] = {
        override_state = ui.new_checkbox("AA", "Anti-aimbot angles", "Enable " .. string.lower(anti_aim_states[i])),
        pitch1 = ui.new_combobox("AA", "Anti-aimbot angles", "pitch" .. anti_aim_different[i], "Off", "Default", "Up", "Down", "Minimal", "Random", "Custom"),
        pitch2 = ui.new_slider("AA", "Anti-aimbot angles", "\npitch" .. anti_aim_different[i], -89, 89, 0, true, "°"),
        yaw_base = ui.new_combobox("AA", "Anti-aimbot angles", "yaw base" .. anti_aim_different[i], "Local view", "At targets"),
        yaw1 = ui.new_combobox("AA", "Anti-aimbot angles", "yaw" .. anti_aim_different[i], "Off", "180", "Spin", "Static", "180 Z", "Crosshair"),
        yaw2_left = ui.new_slider("AA", "Anti-aimbot angles", "yaw left" .. anti_aim_different[i], -180, 180, 0, true, "°"),
        yaw2_right = ui.new_slider("AA", "Anti-aimbot angles", "yaw right" .. anti_aim_different[i], -180, 180, 0, true, "°"),
        yaw2_randomize = ui.new_slider("AA", "Anti-aimbot angles", "yaw randomize" .. anti_aim_different[i], 0, 180, 0, true, "°"),
        yaw_jitter1 = ui.new_combobox("AA", "Anti-aimbot angles", "yaw jitter" .. anti_aim_different[i], "Off", "Offset", "Center", "Random", "Skitter", "Delay"),
        yaw_jitter2_left = ui.new_slider("AA", "Anti-aimbot angles", "yaw jitter left" .. anti_aim_different[i], -180, 180, 0, true, "°"),
        yaw_jitter2_right = ui.new_slider("AA", "Anti-aimbot angles", "yaw jitter right" .. anti_aim_different[i], -180, 180, 0, true, "°"),
        yaw_jitter2_randomize = ui.new_slider("AA", "Anti-aimbot angles", "yaw jitter randomize" .. anti_aim_different[i], 0, 180, 0, true, "°"),
        yaw_jitter2_delay_mode = ui.new_combobox("AA", "Anti-aimbot angles", "delay mode" .. anti_aim_different[i], "Default", "Increas", "Ways"),
        yaw_jitter2_delay = ui.new_slider("AA", "Anti-aimbot angles", "delay ticks" .. anti_aim_different[i], 1, 15, 2, true, "t"),
        yaw_jitter2_delay_min = ui.new_slider("AA", "Anti-aimbot angles", "delay min" .. anti_aim_different[i], 1, 15, 2, true, "t"),
        yaw_jitter2_delay_max = ui.new_slider("AA", "Anti-aimbot angles", "delay max" .. anti_aim_different[i], 1, 15, 4, true, "t"),
        yaw_jitter2_delay_ways_count = ui.new_slider("AA", "Anti-aimbot angles", "delay ways count" .. anti_aim_different[i], 1, 6, 2, true, ""),
        yaw_jitter2_delay_ways_1 = ui.new_slider("AA", "Anti-aimbot angles", "[1] delay" .. anti_aim_different[i], 1, 15, 2, true, "t"),
        yaw_jitter2_delay_ways_2 = ui.new_slider("AA", "Anti-aimbot angles", "[2] delay" .. anti_aim_different[i], 1, 15, 3, true, "t"),
        yaw_jitter2_delay_ways_3 = ui.new_slider("AA", "Anti-aimbot angles", "[3] delay" .. anti_aim_different[i], 1, 15, 4, true, "t"),
        yaw_jitter2_delay_ways_4 = ui.new_slider("AA", "Anti-aimbot angles", "[4] delay" .. anti_aim_different[i], 1, 15, 5, true, "t"),
        yaw_jitter2_delay_ways_5 = ui.new_slider("AA", "Anti-aimbot angles", "[5] delay" .. anti_aim_different[i], 1, 15, 6, true, "t"),
        yaw_jitter2_delay_ways_6 = ui.new_slider("AA", "Anti-aimbot angles", "[6] delay" .. anti_aim_different[i], 1, 15, 7, true, "t"),
        body_yaw1 = ui.new_combobox("AA", "Anti-aimbot angles", "body yaw" .. anti_aim_different[i], "Off", "Opposite", "Jitter", "Static"),
        body_yaw2 = ui.new_slider("AA", "Anti-aimbot angles", "body Yaw" .. anti_aim_different[i], -180, 180, 0, true, "°"),
        freestanding_body_yaw = ui.new_checkbox("AA", "Anti-aimbot angles", "freestanding body yaw" .. anti_aim_different[i]),
        force_break_lc = ui.new_checkbox("AA", "Anti-aimbot angles", "Force break lc" .. anti_aim_different[i]),
        defensive_anti_aimbot = ui.new_checkbox("AA", "Fake lag", "Defensive Builder" .. anti_aim_different[i]),
        defensive_pitch1 = ui.new_combobox("AA", "Fake lag", "pitch" .. anti_aim_different[i], "Off", "Default", "Up", "Down", "Minimal", "Random", "Custom"),
        defensive_pitch2 = ui.new_slider("AA", "Fake lag", "\n " .. anti_aim_different[i], -89, 89, 0, true, "°"),
        defensive_pitch3 = ui.new_slider("AA", "Fake lag", "\n " .. anti_aim_different[i], -89, 89, 0, true, "°"),
        defensive_yaw1 = ui.new_combobox("AA", "Fake lag", "yaw" .. anti_aim_different[i], "180", "Spin", "180 Z", "Sideways", "Random"),
        defensive_yaw2 = ui.new_slider("AA", "Fake lag", "\n " .. anti_aim_different[i], -180, 180, 0, true, "°")
    }
end

    defensive1 = ui.new_checkbox("AA", "Anti-aimbot angles", "› Force Defensive")
    settings.warmup_disabler = ui.new_checkbox("AA", "Anti-aimbot angles", "› Warmup disabler")
    settings.avoid_backstab = ui.new_checkbox("AA", "Anti-aimbot angles", "› Avoid backstab")
    settings.anti_bruteforce = ui.new_checkbox("AA", "Anti-aimbot angles", "› Anti-bruteforce")
    settings.anti_bruteforce_type = ui.new_combobox("AA", "Anti-aimbot angles", "   › Type", "Increase", "Decrease")
    settings.safe_head_in_air = ui.new_checkbox("AA", "Anti-aimbot angles", "› Safe head in air")
    settings.manual_left = ui.new_hotkey("AA", "Anti-aimbot angles", "Manual left")
    settings.manual_right = ui.new_hotkey("AA", "Anti-aimbot angles", "Manual right")
    settings.manual_forward = ui.new_hotkey("AA", "Anti-aimbot angles", "Manual forward")
    settings.freestanding = ui.new_hotkey("AA", "Anti-aimbot angles", "Freestanding")
    settings.freestanding_conditions = ui.new_multiselect("AA", "Anti-aimbot angles", "Conditions for freestanding", "Standing", "Moving", "Slow motion", "Crouching", "In air")
    settings.tweaks = ui.new_multiselect("AA", "Anti-aimbot angles", "\nTweaks", "Static Freestandings", "Static Manuals")
data = {
    integers = {
        settings.anti_aim_state, 
        anti_aim_settings[1].override_state, anti_aim_settings[2].override_state, anti_aim_settings[3].override_state, anti_aim_settings[4].override_state, 
        anti_aim_settings[5].override_state, anti_aim_settings[6].override_state, anti_aim_settings[7].override_state, anti_aim_settings[8].override_state, 
        anti_aim_settings[9].override_state, anti_aim_settings[10].override_state,
        anti_aim_settings[1].pitch1, anti_aim_settings[2].pitch1, anti_aim_settings[3].pitch1, anti_aim_settings[4].pitch1, anti_aim_settings[5].pitch1,
        anti_aim_settings[6].pitch1, anti_aim_settings[7].pitch1, anti_aim_settings[8].pitch1, anti_aim_settings[9].pitch1, anti_aim_settings[10].pitch1,
        anti_aim_settings[1].pitch2, anti_aim_settings[2].pitch2, anti_aim_settings[3].pitch2, anti_aim_settings[4].pitch2, anti_aim_settings[5].pitch2,
        anti_aim_settings[6].pitch2, anti_aim_settings[7].pitch2, anti_aim_settings[8].pitch2, anti_aim_settings[9].pitch2, anti_aim_settings[10].pitch2,
        anti_aim_settings[1].yaw_base, anti_aim_settings[2].yaw_base, anti_aim_settings[3].yaw_base, anti_aim_settings[4].yaw_base, anti_aim_settings[5].yaw_base,
        anti_aim_settings[6].yaw_base, anti_aim_settings[7].yaw_base, anti_aim_settings[8].yaw_base, anti_aim_settings[9].yaw_base, anti_aim_settings[10].yaw_base,
        anti_aim_settings[1].yaw1, anti_aim_settings[2].yaw1, anti_aim_settings[3].yaw1, anti_aim_settings[4].yaw1, anti_aim_settings[5].yaw1,
        anti_aim_settings[6].yaw1, anti_aim_settings[7].yaw1, anti_aim_settings[8].yaw1, anti_aim_settings[9].yaw1, anti_aim_settings[10].yaw1,
        anti_aim_settings[1].yaw2_left, anti_aim_settings[2].yaw2_left, anti_aim_settings[3].yaw2_left, anti_aim_settings[4].yaw2_left, anti_aim_settings[5].yaw2_left,
        anti_aim_settings[6].yaw2_left, anti_aim_settings[7].yaw2_left, anti_aim_settings[8].yaw2_left, anti_aim_settings[9].yaw2_left, anti_aim_settings[10].yaw2_left,
        anti_aim_settings[1].yaw2_right, anti_aim_settings[2].yaw2_right, anti_aim_settings[3].yaw2_right, anti_aim_settings[4].yaw2_right, anti_aim_settings[5].yaw2_right,
        anti_aim_settings[6].yaw2_right, anti_aim_settings[7].yaw2_right, anti_aim_settings[8].yaw2_right, anti_aim_settings[9].yaw2_right, anti_aim_settings[10].yaw2_right,
        anti_aim_settings[1].yaw2_randomize, anti_aim_settings[2].yaw2_randomize, anti_aim_settings[3].yaw2_randomize, anti_aim_settings[4].yaw2_randomize, anti_aim_settings[5].yaw2_randomize,
        anti_aim_settings[6].yaw2_randomize, anti_aim_settings[7].yaw2_randomize, anti_aim_settings[8].yaw2_randomize, anti_aim_settings[9].yaw2_randomize, anti_aim_settings[10].yaw2_randomize,
        anti_aim_settings[1].yaw_jitter1, anti_aim_settings[2].yaw_jitter1, anti_aim_settings[3].yaw_jitter1, anti_aim_settings[4].yaw_jitter1, anti_aim_settings[5].yaw_jitter1,
        anti_aim_settings[6].yaw_jitter1, anti_aim_settings[7].yaw_jitter1, anti_aim_settings[8].yaw_jitter1, anti_aim_settings[9].yaw_jitter1, anti_aim_settings[10].yaw_jitter1,
        anti_aim_settings[1].yaw_jitter2_left, anti_aim_settings[2].yaw_jitter2_left, anti_aim_settings[3].yaw_jitter2_left, anti_aim_settings[4].yaw_jitter2_left, anti_aim_settings[5].yaw_jitter2_left,
        anti_aim_settings[6].yaw_jitter2_left, anti_aim_settings[7].yaw_jitter2_left, anti_aim_settings[8].yaw_jitter2_left, anti_aim_settings[9].yaw_jitter2_left, anti_aim_settings[10].yaw_jitter2_left,
        anti_aim_settings[1].yaw_jitter2_right, anti_aim_settings[2].yaw_jitter2_right, anti_aim_settings[3].yaw_jitter2_right, anti_aim_settings[4].yaw_jitter2_right, anti_aim_settings[5].yaw_jitter2_right,
        anti_aim_settings[6].yaw_jitter2_right, anti_aim_settings[7].yaw_jitter2_right, anti_aim_settings[8].yaw_jitter2_right, anti_aim_settings[9].yaw_jitter2_right, anti_aim_settings[10].yaw_jitter2_right,
        anti_aim_settings[1].yaw_jitter2_randomize, anti_aim_settings[2].yaw_jitter2_randomize, anti_aim_settings[3].yaw_jitter2_randomize, anti_aim_settings[4].yaw_jitter2_randomize, anti_aim_settings[5].yaw_jitter2_randomize,
        anti_aim_settings[6].yaw_jitter2_randomize, anti_aim_settings[7].yaw_jitter2_randomize, anti_aim_settings[8].yaw_jitter2_randomize, anti_aim_settings[9].yaw_jitter2_randomize, anti_aim_settings[10].yaw_jitter2_randomize,
        anti_aim_settings[1].body_yaw1, anti_aim_settings[2].body_yaw1, anti_aim_settings[3].body_yaw1, anti_aim_settings[4].body_yaw1, anti_aim_settings[5].body_yaw1,
        anti_aim_settings[6].body_yaw1, anti_aim_settings[7].body_yaw1, anti_aim_settings[8].body_yaw1, anti_aim_settings[9].body_yaw1, anti_aim_settings[10].body_yaw1,
        anti_aim_settings[1].body_yaw2, anti_aim_settings[2].body_yaw2, anti_aim_settings[3].body_yaw2, anti_aim_settings[4].body_yaw2, anti_aim_settings[5].body_yaw2,
        anti_aim_settings[6].body_yaw2, anti_aim_settings[7].body_yaw2, anti_aim_settings[8].body_yaw2, anti_aim_settings[9].body_yaw2, anti_aim_settings[10].body_yaw2,
        anti_aim_settings[1].freestanding_body_yaw, anti_aim_settings[2].freestanding_body_yaw, anti_aim_settings[3].freestanding_body_yaw, anti_aim_settings[4].freestanding_body_yaw, anti_aim_settings[5].freestanding_body_yaw,
        anti_aim_settings[6].freestanding_body_yaw, anti_aim_settings[7].freestanding_body_yaw, anti_aim_settings[8].freestanding_body_yaw, anti_aim_settings[9].freestanding_body_yaw, anti_aim_settings[10].freestanding_body_yaw,
        anti_aim_settings[1].force_break_lc, anti_aim_settings[2].force_break_lc, anti_aim_settings[3].force_break_lc, anti_aim_settings[4].force_break_lc, anti_aim_settings[5].force_break_lc,
        anti_aim_settings[6].force_break_lc, anti_aim_settings[7].force_break_lc, anti_aim_settings[8].force_break_lc, anti_aim_settings[9].force_break_lc, anti_aim_settings[10].force_break_lc,
        anti_aim_settings[1].defensive_anti_aimbot, anti_aim_settings[2].defensive_anti_aimbot, anti_aim_settings[3].defensive_anti_aimbot, anti_aim_settings[4].defensive_anti_aimbot, anti_aim_settings[5].defensive_anti_aimbot,
        anti_aim_settings[6].defensive_anti_aimbot, anti_aim_settings[7].defensive_anti_aimbot, anti_aim_settings[8].defensive_anti_aimbot, anti_aim_settings[9].defensive_anti_aimbot, anti_aim_settings[10].defensive_anti_aimbot,
        anti_aim_settings[1].defensive_pitch1, anti_aim_settings[2].defensive_pitch1, anti_aim_settings[3].defensive_pitch1, anti_aim_settings[4].defensive_pitch1, anti_aim_settings[5].defensive_pitch1,
        anti_aim_settings[6].defensive_pitch1, anti_aim_settings[7].defensive_pitch1, anti_aim_settings[8].defensive_pitch1, anti_aim_settings[9].defensive_pitch1, anti_aim_settings[10].defensive_pitch1,
        anti_aim_settings[1].defensive_pitch2, anti_aim_settings[2].defensive_pitch2, anti_aim_settings[3].defensive_pitch2, anti_aim_settings[4].defensive_pitch2, anti_aim_settings[5].defensive_pitch2,
        anti_aim_settings[6].defensive_pitch2, anti_aim_settings[7].defensive_pitch2, anti_aim_settings[8].defensive_pitch2, anti_aim_settings[9].defensive_pitch2, anti_aim_settings[10].defensive_pitch2,
        anti_aim_settings[1].defensive_pitch3, anti_aim_settings[2].defensive_pitch3, anti_aim_settings[3].defensive_pitch3, anti_aim_settings[4].defensive_pitch3, anti_aim_settings[5].defensive_pitch3,
        anti_aim_settings[6].defensive_pitch3, anti_aim_settings[7].defensive_pitch3, anti_aim_settings[8].defensive_pitch3, anti_aim_settings[9].defensive_pitch3, anti_aim_settings[10].defensive_pitch3,
        anti_aim_settings[1].defensive_yaw1, anti_aim_settings[2].defensive_yaw1, anti_aim_settings[3].defensive_yaw1, anti_aim_settings[4].defensive_yaw1, anti_aim_settings[5].defensive_yaw1,
        anti_aim_settings[6].defensive_yaw1, anti_aim_settings[7].defensive_yaw1, anti_aim_settings[8].defensive_yaw1, anti_aim_settings[9].defensive_yaw1, anti_aim_settings[10].defensive_yaw1,
        anti_aim_settings[1].defensive_yaw2, anti_aim_settings[2].defensive_yaw2, anti_aim_settings[3].defensive_yaw2, anti_aim_settings[4].defensive_yaw2, anti_aim_settings[5].defensive_yaw2,
        anti_aim_settings[6].defensive_yaw2, anti_aim_settings[7].defensive_yaw2, anti_aim_settings[8].defensive_yaw2, anti_aim_settings[9].defensive_yaw2, anti_aim_settings[10].defensive_yaw2,
        settings.avoid_backstab, settings.safe_head_in_air, defensive1, settings.freestanding_conditions, settings.tweaks, 
        master_switch, console_filter, bullet_tracer_enable, bullet_tracer_clr, recharge, 
        aspectratio, settings.anti_bruteforce, settings.anti_bruteforce_type, indcolors, 
        thirdperson, viewmodel, viewmodel_offset_x, viewmodel_offset_y, viewmodel_offset_z, viewmodel_fov, 
        trashTalk, damage_ind, fastladder, settings.warmup_disabler, watermark_mode, watermarkEnable,
        animationsEnabled
    }
}

end

do
    local last_sim_time = 0
    local defensive_until = 0
    local function is_defensive_active()
        local tickcount = globals.tickcount()
        local sim_time = time_to_ticks(entity.get_prop(entity.get_local_player(), "m_flSimulationTime"))
        local sim_diff = sim_time - last_sim_time
        if sim_diff < 0 then defensive_until = (tickcount + math.abs(sim_diff)) - time_to_ticks(client.latency()) end
        last_sim_time = sim_time
        return defensive_until > tickcount
    end

    to_draw = "no"
    to_up = "no"
    to_draw_ticks = 0
    watermark_x, watermark_y = X - 90, Y / 2
    local y = 0
    local scope_xdxd = 0
    local alpha = 255
    local timer_test = 0
    local ctx = (function()
        local ctx = {}
        ctx.m_render = {
            rec = function(self, x, y, w, h, radius, color)
                radius = math.min(x / 2, y / 2, radius)
                local r, g, b, a = unpack(color)
                renderer.rectangle(x, y + radius, w, h - (radius * 2), r, g, b, a)
                renderer.rectangle(x + radius, y, w - (radius * 2), radius, r, g, b, a)
                renderer.rectangle(x + radius, (y + h) - radius, w - (radius * 2), radius, r, g, b, a)
                renderer.circle(x + radius, y + radius, r, g, b, a, radius, 180, 0.25)
                renderer.circle((x - radius) + w, y + radius, r, g, b, a, radius, 90, 0.25)
                renderer.circle((x - radius) + w, (y - radius) + h, r, g, b, a, radius, 0, 0.25)
                renderer.circle(x + radius, (y - radius) + h, r, g, b, a, radius, -90, 0.25)
            end,
            rec_outline = function(self, x, y, w, h, radius, thickness, color)
                radius = math.min(w / 2, h / 2, radius)
                local r, g, b, a = unpack(color)
                if radius == 1 then
                    renderer.rectangle(x, y, w, thickness, r, g, b, a)
                    renderer.rectangle(x, (y + h) - thickness, w, thickness, r, g, b, a)
                else
                    renderer.rectangle(x + radius, y, w - (radius * 2), thickness, r, g, b, a)
                    renderer.rectangle(x + radius, (y + h) - thickness, w - (radius * 2), thickness, r, g, b, a)
                    renderer.rectangle(x, y + radius, thickness, h - (radius * 2), r, g, b, a)
                    renderer.rectangle((x + w) - thickness, y + radius, thickness, h - (radius * 2), r, g, b, a)
                    renderer.circle_outline(x + radius, y + radius, r, g, b, a, radius, 180, 0.25, thickness)
                    renderer.circle_outline(x + radius, (y + h) - radius, r, g, b, a, radius, 90, 0.25, thickness)
                    renderer.circle_outline((x + w) - radius, y + radius, r, g, b, a, radius, -90, 0.25, thickness)
                    renderer.circle_outline((x + w) - radius, (y + h) - radius, r, g, b, a, radius, 0, 0.25, thickness)
                end
            end,
            glow_module = function(self, x, y, w, h, width, rounding, accent, accent_inner)
                local thickness = 1
                local offset = 1
                local r, g, b, a = unpack(accent)
                if accent_inner then self:rec(x, y, w, h + 1, rounding, accent_inner) end
                for k = 0, width do
                    if (a * ((k / width) ^ 1)) > 5 then
                        local accent = {r, g, b, a * ((k / width) ^ 2)}
                        self:rec_outline(x + (((k - width) - offset) * thickness), y + (((k - width) - offset) * thickness), w - (((k - width) - offset) * thickness * 2), (h + 1) - (((k - width) - offset) * thickness * 2), rounding + (thickness * ((width - k) + offset)), thickness, accent)
                    end
                end
            end,
            pandora_og = function(self, x, y, w, h, r, g, b, a, text)
                self:rec(x, y, w, h, 3, {0, 0, 0, 255})
                self:rec_outline(x + 1, y + 1, w - 2, h - 2, 3, 1, {45, 45, 45, 255})
                self:rec(x + 3, y + 3, w - 6, h - 6, 2, {15, 15, 15, 255})
                renderer.text(x + 5, y + 6, r, g, b, a, "", nil, text)
            end
        }

ctx.notify = {
    easeInOut = function(t) return ((t > 0.5) and ((4 * ((t - 1) ^ 3)) + 1)) or (4 * (t ^ 3)) end,
    clamp = function(val, lower, upper)
        if lower > upper then lower, upper = upper, lower end
        return math.max(lower, math.min(upper, val))
    end,
    pos = database.read("pasteriya_notify_pos") or {x = nil, y = nil},
    dragging = false,
    drag_ox = 0,
    drag_oy = 0,
    render = function()
        local cr, cg, cb = color_r or 255, color_g or 255, color_b or 0
        local sw, sh = client.screen_size()
        local base_x = ctx.notify.pos.x or math.floor(sw / 2)
        local base_y = ctx.notify.pos.y or (sh - 220)
        local spacing = 28
        local pad_x = 16
        local box_h = 26
        local rounding = 10
        local glow_size = 25

        local active_count = 0
        for i = 1, #notify_data do
            if notify_data[i] and notify_data[i].fraction and notify_data[i].fraction > 0.01 then
                active_count = active_count + 1
            end
        end

        if ui.is_menu_open() and active_count > 0 then
            local mx, my = ui.mouse_position()
            local lmb = client.key_state(0x01)
            local first = notify_data[1]
            if first then
                local tw = renderer.measure_text("", first.text or "")
                local total_w = (tw or 100) + pad_x * 2
                local total_h = active_count * spacing + box_h
                local hx = base_x - total_w / 2
                local hy = base_y - total_h
                if ctx.notify.dragging then
                    if lmb then
                        ctx.notify.pos.x = mx - ctx.notify.drag_ox
                        ctx.notify.pos.y = my - ctx.notify.drag_oy
                        base_x = ctx.notify.pos.x
                        base_y = ctx.notify.pos.y
                    else
                        ctx.notify.dragging = false
                        database.write("pasteriya_notify_pos", ctx.notify.pos)
                    end
                elseif lmb then
                    if mx >= hx and mx <= hx + total_w and my >= hy and my <= hy + total_h + box_h then
                        ctx.notify.dragging = true
                        ctx.notify.drag_ox = mx - base_x
                        ctx.notify.drag_oy = my - base_y
                    end
                end
            end
        else
            ctx.notify.dragging = false
        end

        for i, info_noti in ipairs(notify_data) do
            if i > 6 then table.remove(notify_data, i) end
            if (info_noti.text ~= nil) and (info_noti.text ~= "") then
                if (info_noti.timer + 4.1) < globals.realtime() then
                    info_noti.fraction = ctx.notify.clamp(info_noti.fraction - (globals.frametime() / 0.3), 0, 1)
                else
                    info_noti.fraction = ctx.notify.clamp(info_noti.fraction + (globals.frametime() / 0.3), 0, 1)
                    info_noti.time_left = ctx.notify.clamp(info_noti.time_left + (globals.frametime() / 4.1), 0, 1)
                end
            end

            local fraction = ctx.notify.easeInOut(info_noti.fraction)
            if fraction < 0.01 then
                if (info_noti.timer + 4.5) < globals.realtime() then table.remove(notify_data, i) end
            else
                local a = math.floor(255 * fraction)
                local text_w = renderer.measure_text("", info_noti.text)
                local box_w = (text_w or 100) + pad_x * 2
                local bx = base_x - box_w / 2
                local by = base_y - (i - 1) * spacing * fraction

                for g = 1, glow_size do
                    local ga = math.floor(8 * fraction * (1 - g / glow_size))
                    if ga > 0 then
                        renderer.rectangle(bx - g, by - g, box_w + g * 2, box_h + g * 2, cr, cg, cb, ga)
                    end
                end

                renderer.rectangle(bx, by, box_w, box_h, 35, 35, 35, a)

                local ba = math.floor(70 * fraction)
                renderer.rectangle(bx, by, box_w, 1, cr, cg, cb, ba)
                renderer.rectangle(bx, by + box_h - 1, box_w, 1, cr, cg, cb, ba)
                renderer.rectangle(bx, by, 1, box_h, cr, cg, cb, ba)
                renderer.rectangle(bx + box_w - 1, by, 1, box_h, cr, cg, cb, ba)

                renderer.text(base_x, by + math.floor(box_h / 2) - 1, 190, 190, 190, a, "cb", 0, info_noti.text)
            end
        end
    end
}

        ctx.get_defensive = {
            get = function()
                local diff = sim_diff()
                if diff <= -1 then
                    to_draw = "yes"
                    to_up = "yes"
                end
            end
        }

        ctx.helps = {
            calculatePercentage = function(ticks, przez)
                local percentage = (ticks / przez) * 100
                return percentage
            end
        }

        ctx.defensive_ind = {
            render = function()
                local r, g, b, a = ui.get(current_color)
                if (to_draw == "yes") and ui.get(ref.doubletap[2]) then
                    draw_art = (to_draw_ticks * 100) / 27
                    ctx.m_render:glow_module((X / 2) - 50, (Y / 2) * 0.5, 100, 4, 10, 2, {r, g, 50}, {30, 30, 30, 100})
                    renderer.text(X / 2, ((Y / 2) * 0.5) - 10, 255, 255, 255, 255, "c", 0, "defensive")
                    ctx.m_render:rec((X / 2) - 65, (Y / 2) * 0.5, 130, 40, 20, {20, 20, 20, 255})
                    renderer.text((X / 2) - 20, (Y / 2) * 0.52, 255, 255, 255, 255, "b", 0, math.floor(ctx.helps.calculatePercentage(to_draw_ticks, 27)) .. "%")
                    ctx.m_render:rec((X / 2) - 59, (Y / 2) * 0.558, 5, 6, 2, {r, g, b, 255})
                    ctx.m_render:rec((X / 2) - 57, (Y / 2) * 0.558, 10, 8, 4, {r, g, b, 255})
                    ctx.m_render:rec((X / 2) - 50, (Y / 2) * 0.558, draw_art, 8, 2, {r, g, b, 255})
                    if logo ~= nil then
                        logo:draw((X / 2) + 20, (Y / 2) * 0.48, 60, 60, r, g, b, 255, true)
                    else
                        get_logo()
                    end

                    if to_draw_ticks == 27 then
                        to_draw_ticks = 0
                        to_draw = "no"
                    end

                    to_draw_ticks = to_draw_ticks + 1
                end
            end
        }

        ctx.arrows = {
            render = function()
                if direction == -90 then renderer.text((X / 2) - 60, (Y / 2) - 6, 255, 255, 255, 255, "", 0, "<") end
                if direction == 90 then renderer.text((X / 2) + 50, (Y / 2) - 6, 255, 255, 255, 255, "", 0, ">") end
            end
        }

        ctx.slowed_down = {
            paint = function()
                local slowed_down = entity.get_prop(entity.get_local_player(), "m_flVelocityModifier") * 100
                local r, g, b, a = 87, 235, 61
                local is_defensive = (to_draw == "yes") and ui.get(reference.double_tap[2])
                local is_dt = ui.get(reference.double_tap[2])
                scoped = ((entity.get_prop(entity.get_local_player(), "m_bIsScoped") == 1) and true) or false
                nextAttack = entity.get_prop(entity.get_local_player(), "m_flNextAttack")
                nextPrimaryAttack = entity.get_prop(entity.get_player_weapon(entity.get_local_player()), "m_flNextPrimaryAttack")
                local dtActive = false
                if nextPrimaryAttack ~= nil then dtActive = not (math.max(nextPrimaryAttack, nextAttack) > globals.curtime()) end
                if (slowed_down < 100) and (slowed_down == true) then
                    local size_bar = (slowed_down_value * 98) / 100
                    if _ui.visuals.style.value == "Default" then
                        renderer.text(X / 2, (is_defensive and (((Y / 2) * 0.55) - 10)) or (((Y / 2) * 0.5) - 10), 255, 255, 255, 255, "c", 0, "- slowed down -")
                        renderer.rectangle((X / 2) - 50, (is_defensive and ((Y / 2) * 0.55)) or ((Y / 2) * 0.5), 100, 3, 12, 12, 12, 255)
                        renderer.rectangle((X / 2) - 50, (is_defensive and ((Y / 2) * 0.55)) or ((Y / 2) * 0.5), size_bar, 2, r, g, b, 255)
                    end

                    if _ui.visuals.style.value == "Modern" then
                        renderer.text(X / 2, (is_defensive and (((Y / 2) * 0.55) - 10)) or (((Y / 2) * 0.5) - 10), 255, 255, 255, 255, "c", 0, string.format("\aFFFFFFFFslowed down \aFFFFFFFF(\a%s%s%%\aFFFFFFFF)", rgba_to_hex(r, g, b, 255), math.floor(ctx.math.calculatePercentage(size_bar, 100))))
                        ctx.m_render:glow_module((X / 2) - 50, (is_defensive and ((Y / 2) * 0.55)) or ((Y / 2) * 0.5), 100, 3, 14, 2, {r, g, b, 50}, {30, 30, 30, 255})
                        renderer.rectangle(X / 2, (is_defensive and (((Y / 2) * 0.55) + 1)) or (((Y / 2) * 0.5) + 1), size_bar / 2, 2, r, g, b, 255)
                        renderer.rectangle(X / 2, (is_defensive and (((Y / 2) * 0.55) + 1)) or (((Y / 2) * 0.5) + 1), -size_bar / 2, 2, r, g, b, 255)
                    end
                end
            end
        }

        ctx.watermark = {
    render = function()
        if not ui.get(watermarkEnable) then
            return
        end
        
        if ui.get(watermark_mode) == "Default" then
            local r, g, b, a = 255, 66, 169
            local text_size = vector(renderer.measure_text("cb", "P A S T E R I Y A [RECODE]"))
            if ui.is_menu_open() then
                renderer.text(watermark_x, watermark_y - 20, 255, 255, 255, 200, "c", nil, "Click mouse2 = center watermark")
                render_rect_outline((watermark_x - (text_size.x / 2)) - 23, watermark_y - 10, text_size.x + 47, text_size.y + 10, 255, 255, 255, 255)
            end

            if client.key_state(1) and ui.is_menu_open() then
                local mouse_pos = {ui.mouse_position()}
                if intersect((watermark_x - (text_size.x / 2)) - 3, watermark_y - 10, text_size.x + 7, text_size.y + 9) then
                    watermark_x = mouse_pos[1]
                    watermark_y = mouse_pos[2]
                end
            end

            if client.key_state(2) and ui.is_menu_open() then if intersect((watermark_x - (text_size.x / 2)) - 3, watermark_y - 10, text_size.x + 7, text_size.y + 9) then watermark_x = X / 2 end end
            renderer.text(watermark_x, watermark_y, r, g, b, 255, "bc", 0, text_fade_animation(3, color_r, color_g, color_b, 255, "P A S T E R I Y A") .. " [RECODE]")
        end

        if ui.get(watermark_mode) == "Phobic" then
            local width = vector(renderer.measure_text("", text))
            local r, g, b, a = 255, 255, 255
            renderer.text(X / 2, Y - 5, r, g, b, 132, "c-", 0, "Pasteriya.recode")
        end

        if ui.get(watermark_mode) == "Сringe" then
            local me = entity.get_local_player()
            if me == nil then return end
            local steam_id = entity.get_steam64(me)
            local steam_avatar = images.get_steam_avatar(steam_id)
            marginXdd, marginYyy = renderer.measure_text("c", steam_id)
            renderer.rectangle((X / 2) - 370, Y - 31, 55 + marginXdd, 32, 70, 66, 94, 255)
            renderer.rectangle((X / 2) - 370, Y - 25, 30 + marginXdd, 32, 0, 0, 0, 255)
            renderer.text(((((X / 2) - 340) + marginXdd) - marginXdd) - 15, Y - 18, 255, 255, 255, 255, "b", nil, string.upper(euphemia.username))
            renderer.gradient((X / 2) - 370, Y - 25, 30 + marginXdd, 26, 70, 66, 94, 0, 70, 66, 94, 210, false)
            steam_avatar:draw(((X / 2) - 340) + marginXdd, Y - 25, 25, 25, 255, 255, 255, 255)
        end
    end
}

        ctx.helps = {
            lerp = function(a, b, t) return a + ((b - a) * t) end
        }

        ctx.inds = {
            default = function(scope)
                local r, g, b, a = ui.get(indcolors)
                local binds = string.format("\a%sQP  \a%sFS  \a%sHS", (ui.get(ref.quick_peek[2]) and rgba_to_hex(r, g, b, 255)) or rgba_to_hex(130, 130, 130, 190), (ui.get(ref.freestand[1]) and rgba_to_hex(r, g, b, 255)) or rgba_to_hex(130, 130, 130, 190), (ui.get(reference.on_shot_anti_aim[2]) and rgba_to_hex(r, g, b, 255)) or rgba_to_hex(130, 130, 130, 190))
                local exploit = string.format("\a%sDT", (ui.get(ref.doubletap[2]) and rgba_to_hex(r, g, b, 255)) or rgba_to_hex(130, 130, 130, 190))
                if ui.get(ref.doubletap[2]) and ui.get(ref.quick_peek[2]) then exploit = "\a" .. rgba_to_hex(r, g, b, 255) .. "PEEK-ASSIST" end
                local width = vector(renderer.measure_text("c", exploit))
                renderer.text((X / 2) + (24 * scope), (Y / 2) + 15, r, g, b, 255, "c", 0, "Pasteriya")
                renderer.text((X / 2) + ((width.x / 2) * scope), ((Y / 2) + 15 + 25) - 8, 255, 255, 255, 255, "c-", 0, exploit)
                renderer.text((X / 2) + (17 * scope), (Y / 2) + 15 + 8, 255, 255, 255, 255, "c-", 0, binds)
            end,
            render = function()
                local me = entity.get_local_player()
                if not entity.is_alive(me) then return end
                if entity.get_prop(me, "m_bIsScoped") == 1 then
                    scope_xdxd = ctx.notify.clamp(scope_xdxd + (globals.frametime() / 0.3), 0, 1)
                else
                    scope_xdxd = ctx.notify.clamp(scope_xdxd - (globals.frametime() / 0.3), 0, 1)
                end

                local fraction = ctx.notify.easeInOut(scope_xdxd)
                if ui.get(inds) then ctx.inds.default(fraction) end
            end
        }
        return ctx
    end)()
    local references = {
        minimum_damage = ui.reference("RAGE", "Aimbot", "Minimum damage"),
        minimum_damage_override = {ui.reference("RAGE", "Aimbot", "Minimum damage override")}
    }

    local screen_size = {client.screen_size()}
    
    local function draw_min_damage()
        local localplayer = entity.get_local_player()
        if (localplayer == nil) or not entity.is_alive(localplayer) then 
            return 
        end
        
        local min_damage_value = 0
        local is_override_active = ui.get(references.minimum_damage_override[2])
        
        if is_override_active then
            min_damage_value = ui.get(references.minimum_damage_override[3])
            if min_damage_value == 0 then
                min_damage_value = ui.get(references.minimum_damage)
            end
        else
            min_damage_value = ui.get(references.minimum_damage)
        end
        
        if min_damage_value > 0 then
            renderer.text((screen_size[1] / 2) + 2, (screen_size[2] / 2) - 14, 255, 255, 255, 225, "d", 0, tostring(min_damage_value))
        end
    end

    local ui_callback = function(self)
        local enabled = ui.get(self)
        if enabled then
            client.set_event_callback("paint", draw_min_damage)
        else
            client.unset_event_callback("paint", draw_min_damage)
        end
    end

    ui.set_callback(mindamageind, ui_callback)
    ui_callback(mindamageind)
    client.set_event_callback("paint", function()
        ctx.watermark.render()
        ctx.slowed_down:paint()
        ctx.inds.render()
    end)

function new_notify(string, r, g, b, a)
    if type(notify_data) ~= "table" then
        notify_data = {}
    end
    local notification = {
        text = string,
        timer = globals.realtime(),
        color = {r, g, b, a},
        alpha = 0,
        fraction = 0,
        time_left = 0
    }

    if #notify_data == 0 then
        notification.y = Y + 20
    else
        local lastNotification = notify_data[#notify_data]
        notification.y = lastNotification.y + 20
    end

    table.insert(notify_data, notification)
end

local function import(text)
    local status, config = pcall(function() return json.parse(base64.decode(text)) end)
    if not status or (status == nil) then
        client.color_log(255, 0, 0, "Pasteriya~")
        client.color_log(200, 200, 200, " error while importing!")
        return
    end

    if config ~= nil then
        for k, v in pairs(config) do
            k = ({
                [1] = "integers"
            })[k]

            for k2, v2 in pairs(v) do
                if k == "integers" then
                    local ui_element = data[k] and data[k][k2]
                    if ui_element then
                        local element_type = ui.get(ui_element)
                        local converted_value = v2
                        
                        if type(v2) == "string" and type(element_type) == "number" then
                            local options = ui.get(ui_element, nil, true)
                            if options and type(options) == "table" then
    for i, option in ipairs(options) do
        if option == v2 then
            converted_value = i - 1
            break
        end
    end
end
                        elseif type(v2) == "string" and type(element_type) == "boolean" then
                            converted_value = (v2 == "true" or v2 == "True" or v2 == true)
                        end
                        
                        if ui_element and ui_element ~= 0 then
                            pcall(ui.set, ui_element, converted_value)
                        end
                    else
                        client.color_log(255, 255, 0, "Warning: UI element not found: " .. tostring(k2))
                    end
                end
            end
        end
    end

    client.color_log(124, 252, 0, "Pasteriya ~ \0")
    client.color_log(200, 200, 200, " config successfully imported!")
end

    client.set_event_callback("setup_command", function(cmd)
        local self = entity.get_local_player()
        if entity.get_player_weapon(self) == nil then return end
        local using = false
        local anti_aim_on_use = false
        local inverted = (entity.get_prop(self, "m_flPoseParameter", 11) * 120) - 60
        local is_planting = (entity.get_prop(self, "m_bInBombZone") == 1) and (entity.get_classname(entity.get_player_weapon(self)) == "CC4") and (entity.get_prop(self, "m_iTeamNum") == 2)
        local CPlantedC4 = entity.get_all("CPlantedC4")[1]
        local eye_x, eye_y, eye_z = client.eye_position()
        local pitch, yaw = client.camera_angles()
        local sin_pitch = math.sin(math.rad(pitch))
        local cos_pitch = math.cos(math.rad(pitch))
        local sin_yaw = math.sin(math.rad(yaw))
        local cos_yaw = math.cos(math.rad(yaw))
        local direction_vector = {cos_pitch * cos_yaw, cos_pitch * sin_yaw, -sin_pitch}
        local fraction, entity_index = client.trace_line(self, eye_x, eye_y, eye_z, eye_x + (direction_vector[1] * 8192), eye_y + (direction_vector[2] * 8192), eye_z + (direction_vector[3] * 8192))
        if CPlantedC4 ~= nil then
            dist_to_c4 = vector(entity.get_prop(self, "m_vecOrigin")):dist(vector(entity.get_prop(CPlantedC4, "m_vecOrigin")))
            if entity.get_prop(CPlantedC4, "m_bBombDefused") == 1 then dist_to_c4 = 56 end
            is_defusing = (dist_to_c4 < 56) and (entity.get_prop(self, "m_iTeamNum") == 3)
        end

        if entity_index ~= -1 then if vector(entity.get_prop(self, "m_vecOrigin")):dist(vector(entity.get_prop(entity_index, "m_vecOrigin"))) < 146 then using = (entity.get_classname(entity_index) ~= "CWorld") and (entity.get_classname(entity_index) ~= "CFuncBrush") and (entity.get_classname(entity_index) ~= "CCSPlayer") end end
        if (cmd.in_use == 1) and not using and not is_planting and not is_defusing and ui.get(anti_aim_settings[10].override_state) then
            cmd.buttons = bit.band(cmd.buttons, bit.bnot(bit.lshift(1, 5)))
            anti_aim_on_use = true
            state_id = 10
        elseif ((ui.get(reference.double_tap[1]) and ui.get(reference.double_tap[2])) == false) and ((ui.get(reference.on_shot_anti_aim[1]) and ui.get(reference.on_shot_anti_aim[2])) == false) and ui.get(anti_aim_settings[9].override_state) then
            anti_aim_on_use = false
            state_id = 9
        elseif ((cmd.in_jump == 1) or (bit.band(entity.get_prop(self, "m_fFlags"), 1) == 0)) and (entity.get_prop(self, "m_flDuckAmount") > 0.8) and ui.get(anti_aim_settings[8].override_state) then
            anti_aim_on_use = false
            state_id = 8
        elseif ((cmd.in_jump == 1) or (bit.band(entity.get_prop(self, "m_fFlags"), 1) == 0)) and (entity.get_prop(self, "m_flDuckAmount") < 0.8) and ui.get(anti_aim_settings[7].override_state) then
            anti_aim_on_use = false
            state_id = 7
        elseif (bit.band(entity.get_prop(self, "m_fFlags"), 1) ~= 0) and ((entity.get_prop(self, "m_flDuckAmount") > 0.8) or ui.get(reference.duck_peek_assist)) and (vector(entity.get_prop(self, "m_vecVelocity")):length() > 2) and ui.get(anti_aim_settings[6].override_state) then
            anti_aim_on_use = false
            state_id = 6
        elseif (bit.band(entity.get_prop(self, "m_fFlags"), 1) ~= 0) and (entity.get_prop(self, "m_flDuckAmount") > 0.8) and (vector(entity.get_prop(self, "m_vecVelocity")):length() < 2) and ui.get(anti_aim_settings[5].override_state) then
            anti_aim_on_use = false
            state_id = 5
        elseif (bit.band(entity.get_prop(self, "m_fFlags"), 1) ~= 0) and (vector(entity.get_prop(self, "m_vecVelocity")):length() > 2) and (entity.get_prop(self, "m_flDuckAmount") < 0.8) and ((ui.get(reference.slow_motion[1]) and ui.get(reference.slow_motion[2])) == true) and ui.get(anti_aim_settings[4].override_state) then
            anti_aim_on_use = false
            state_id = 4
        elseif (bit.band(entity.get_prop(self, "m_fFlags"), 1) ~= 0) and (vector(entity.get_prop(self, "m_vecVelocity")):length() > 2) and (entity.get_prop(self, "m_flDuckAmount") < 0.8) and ((ui.get(reference.slow_motion[1]) and ui.get(reference.slow_motion[2])) == false) and ui.get(anti_aim_settings[3].override_state) then
            anti_aim_on_use = false
            state_id = 3
        elseif (bit.band(entity.get_prop(self, "m_fFlags"), 1) ~= 0) and (vector(entity.get_prop(self, "m_vecVelocity")):length() < 2) and (entity.get_prop(self, "m_flDuckAmount") < 0.8) and ui.get(anti_aim_settings[2].override_state) then
            anti_aim_on_use = false
            state_id = 2
        else
            anti_aim_on_use = false
            state_id = 1
        end

        if (cmd.in_jump == 1) or (bit.band(entity.get_prop(self, "m_fFlags"), 1) == 0) then
            freestanding_state_id = 5
        elseif ((entity.get_prop(self, "m_flDuckAmount") > 0.8) or ui.get(reference.duck_peek_assist)) and (bit.band(entity.get_prop(self, "m_fFlags"), 1) ~= 0) then
            freestanding_state_id = 4
        elseif (bit.band(entity.get_prop(self, "m_fFlags"), 1) ~= 0) and (vector(entity.get_prop(self, "m_vecVelocity")):length() > 2) and ((ui.get(reference.slow_motion[1]) and ui.get(reference.slow_motion[2])) == true) then
            freestanding_state_id = 3
        elseif (bit.band(entity.get_prop(self, "m_fFlags"), 1) ~= 0) and (vector(entity.get_prop(self, "m_vecVelocity")):length() > 2) and ((ui.get(reference.slow_motion[1]) and ui.get(reference.slow_motion[2])) == false) then
            freestanding_state_id = 2
        elseif (bit.band(entity.get_prop(self, "m_fFlags"), 1) ~= 0) and (vector(entity.get_prop(self, "m_vecVelocity")):length() < 2) then
            freestanding_state_id = 1
        end

        ui.set(settings.manual_forward, "On hotkey")
        ui.set(settings.manual_right, "On hotkey")
        ui.set(settings.manual_left, "On hotkey")
        cmd.force_defensive = ui.get(anti_aim_settings[state_id].defensive_anti_aimbot)
        if ui.get(defensive1) then cmd.force_defensive = ui.get(defensive1) end
        ui.set(reference.pitch[1], ui.get(anti_aim_settings[state_id].pitch1))
        ui.set(reference.pitch[2], ui.get(anti_aim_settings[state_id].pitch2))
        ui.set(reference.yaw_base, (((direction == 180) or (direction == 90) or (direction == -90)) and (anti_aim_on_use == false) and "Local view") or ui.get(anti_aim_settings[state_id].yaw_base))
        ui.set(reference.yaw[1], (((direction == 180) or (direction == 90) or (direction == -90)) and (anti_aim_on_use == false) and "180") or ui.get(anti_aim_settings[state_id].yaw1))
        if (ui.get(anti_aim_settings[state_id].yaw1) ~= "Off") and (ui.get(anti_aim_settings[state_id].yaw_jitter1) == "Delay") then
            if inverted > 0 then
                if ui.get(settings.manual_left) and ((last_press + 0.2) < globals.realtime()) then
                    direction = ((direction == -90) and ui.get(anti_aim_settings[state_id].yaw_jitter2_left)) or -90
                    last_press = globals.realtime()
                elseif ui.get(settings.manual_right) and ((last_press + 0.2) < globals.realtime()) then
                    direction = ((direction == 90) and ui.get(anti_aim_settings[state_id].yaw_jitter2_left)) or 90
                    last_press = globals.realtime()
                elseif ui.get(settings.manual_forward) and ((last_press + 0.2) < globals.realtime()) then
                    direction = ((direction == 180) and ui.get(anti_aim_settings[state_id].yaw_jitter2_left)) or 180
                    last_press = globals.realtime()
                end
            elseif ui.get(settings.manual_left) and ((last_press + 0.2) < globals.realtime()) then
                direction = ((direction == -90) and ui.get(anti_aim_settings[state_id].yaw_jitter2_right)) or -90
                last_press = globals.realtime()
            elseif ui.get(settings.manual_right) and ((last_press + 0.2) < globals.realtime()) then
                direction = ((direction == 90) and ui.get(anti_aim_settings[state_id].yaw_jitter2_right)) or 90
                last_press = globals.realtime()
            elseif ui.get(settings.manual_forward) and ((last_press + 0.2) < globals.realtime()) then
                direction = ((direction == 180) and ui.get(anti_aim_settings[state_id].yaw_jitter2_right)) or 180
                last_press = globals.realtime()
            end
        elseif inverted > 0 then
            if ui.get(settings.manual_left) and ((last_press + 0.2) < globals.realtime()) then
                direction = ((direction == -90) and ui.get(anti_aim_settings[state_id].yaw2_left)) or -90
                last_press = globals.realtime()
            elseif ui.get(settings.manual_right) and ((last_press + 0.2) < globals.realtime()) then
                direction = ((direction == 90) and ui.get(anti_aim_settings[state_id].yaw2_left)) or 90
                last_press = globals.realtime()
            elseif ui.get(settings.manual_forward) and ((last_press + 0.2) < globals.realtime()) then
                direction = ((direction == 180) and ui.get(anti_aim_settings[state_id].yaw2_left)) or 180
                last_press = globals.realtime()
            end
        elseif ui.get(settings.manual_left) and ((last_press + 0.2) < globals.realtime()) then
            direction = ((direction == -90) and ui.get(anti_aim_settings[state_id].yaw2_right)) or -90
            last_press = globals.realtime()
        elseif ui.get(settings.manual_right) and ((last_press + 0.2) < globals.realtime()) then
            direction = ((direction == 90) and ui.get(anti_aim_settings[state_id].yaw2_right)) or 90
            last_press = globals.realtime()
        elseif ui.get(settings.manual_forward) and ((last_press + 0.2) < globals.realtime()) then
            direction = ((direction == 180) and ui.get(anti_aim_settings[state_id].yaw2_right)) or 180
            last_press = globals.realtime()
        end

        if (ui.get(anti_aim_settings[state_id].yaw1) ~= "Off") and (ui.get(anti_aim_settings[state_id].yaw_jitter1) == "Delay") then
            if math.random(0, 1) ~= 0 then
                yaw_jitter2_left = ui.get(anti_aim_settings[state_id].yaw_jitter2_left) - math.random(0, ui.get(anti_aim_settings[state_id].yaw_jitter2_randomize))
                yaw_jitter2_right = ui.get(anti_aim_settings[state_id].yaw_jitter2_right) - math.random(0, ui.get(anti_aim_settings[state_id].yaw_jitter2_randomize))
            else
                yaw_jitter2_left = ui.get(anti_aim_settings[state_id].yaw_jitter2_left) + math.random(0, ui.get(anti_aim_settings[state_id].yaw_jitter2_randomize))
                yaw_jitter2_right = ui.get(anti_aim_settings[state_id].yaw_jitter2_right) + math.random(0, ui.get(anti_aim_settings[state_id].yaw_jitter2_randomize))
            end

            if inverted > 0 then
                if yaw_jitter2_left == 180 then
                    yaw_jitter2_left = -180
                elseif yaw_jitter2_left == 90 then
                    yaw_jitter2_left = 89
                elseif yaw_jitter2_left == -90 then
                    yaw_jitter2_left = -89
                end

                if not ((direction == 180) or (direction == 90) or (direction == -90)) then direction = yaw_jitter2_left end
            else
                if yaw_jitter2_right == 180 then
                    yaw_jitter2_right = -180
                elseif yaw_jitter2_right == 90 then
                    yaw_jitter2_right = 89
                elseif yaw_jitter2_right == -90 then
                    yaw_jitter2_right = -89
                end

                if not ((direction == 180) or (direction == 90) or (direction == -90)) then direction = yaw_jitter2_right end
            end
        elseif inverted > 0 then
            if math.random(0, 1) ~= 0 then
                yaw2_left = ui.get(anti_aim_settings[state_id].yaw2_left) - math.random(0, ui.get(anti_aim_settings[state_id].yaw2_randomize))
            else
                yaw2_left = ui.get(anti_aim_settings[state_id].yaw2_left) + math.random(0, ui.get(anti_aim_settings[state_id].yaw2_randomize))
            end

            if yaw2_left == 180 then
                yaw2_left = -180
            elseif yaw2_left == 90 then
                yaw2_left = 89
            elseif yaw2_left == -90 then
                yaw2_left = -89
            end

if ui.get(settings.anti_bruteforce) and venture_active and globals.curtime() < venture_timer then
    local offset = venture_restrict * 3
    if ui.get(settings.anti_bruteforce_type) == "Increase" then
        yaw2_left = yaw2_left - offset
        yaw2_right = yaw2_right + offset
    else
        yaw2_left = yaw2_left + offset
        yaw2_right = yaw2_right - offset
    end
    if yaw2_left > 180 then yaw2_left = yaw2_left - 360 elseif yaw2_left < -180 then yaw2_left = yaw2_left + 360 end
    if yaw2_right > 180 then yaw2_right = yaw2_right - 360 elseif yaw2_right < -180 then yaw2_right = yaw2_right + 360 end
else
    venture_active = false
end

            if not ((direction == 90) or (direction == -90) or (direction == 180)) then direction = yaw2_left end
        else
            if math.random(0, 1) ~= 0 then
                yaw2_right = ui.get(anti_aim_settings[state_id].yaw2_right) - math.random(0, ui.get(anti_aim_settings[state_id].yaw2_randomize))
            else
                yaw2_right = ui.get(anti_aim_settings[state_id].yaw2_right) + math.random(0, ui.get(anti_aim_settings[state_id].yaw2_randomize))
            end

            if yaw2_right == 180 then
                yaw2_right = -180
            elseif yaw2_right == 90 then
                yaw2_right = 89
            elseif yaw2_right == -90 then
                yaw2_right = -89
            end

            if not ((direction == 90) or (direction == -90) or (direction == 180)) then direction = yaw2_right end
        end

        if anti_aim_on_use == true then
            if (ui.get(anti_aim_settings[state_id].yaw1) ~= "Off") and (ui.get(anti_aim_settings[state_id].yaw_jitter1) == "Delay") then
                if inverted > 0 then
                    if math.random(0, 1) ~= 0 then
                        anti_aim_on_use_direction = ui.get(anti_aim_settings[state_id].yaw_jitter2_left) - math.random(0, ui.get(anti_aim_settings[state_id].yaw_jitter2_randomize))
                    else
                        anti_aim_on_use_direction = ui.get(anti_aim_settings[state_id].yaw_jitter2_left) + math.random(0, ui.get(anti_aim_settings[state_id].yaw_jitter2_randomize))
                    end
                elseif math.random(0, 1) ~= 0 then
                    anti_aim_on_use_direction = ui.get(anti_aim_settings[state_id].yaw_jitter2_right) - math.random(0, ui.get(anti_aim_settings[state_id].yaw_jitter2_randomize))
                else
                    anti_aim_on_use_direction = ui.get(anti_aim_settings[state_id].yaw_jitter2_right) + math.random(0, ui.get(anti_aim_settings[state_id].yaw_jitter2_randomize))
                end
            elseif inverted > 0 then
                if math.random(0, 1) ~= 0 then
                    anti_aim_on_use_direction = ui.get(anti_aim_settings[state_id].yaw2_left) - math.random(0, ui.get(anti_aim_settings[state_id].yaw2_randomize))
                else
                    anti_aim_on_use_direction = ui.get(anti_aim_settings[state_id].yaw2_left) + math.random(0, ui.get(anti_aim_settings[state_id].yaw2_randomize))
                end
            elseif math.random(0, 1) ~= 0 then
                anti_aim_on_use_direction = ui.get(anti_aim_settings[state_id].yaw2_right) - math.random(0, ui.get(anti_aim_settings[state_id].yaw2_randomize))
            else
                anti_aim_on_use_direction = ui.get(anti_aim_settings[state_id].yaw2_right) + math.random(0, ui.get(anti_aim_settings[state_id].yaw2_randomize))
            end
        end

        if (direction > 180) or (direction < -180) then direction = -180 end
        if (anti_aim_on_use_direction > 180) or (anti_aim_on_use_direction < -180) then anti_aim_on_use_direction = -180 end
        ui.set(reference.yaw[2], ((anti_aim_on_use == false) and direction) or anti_aim_on_use_direction)
ui.set(reference.yaw_jitter[1], (((((direction == 180) or (direction == 90) or (direction == -90)) and contains(settings.tweaks, "Static Manuals") and (anti_aim_on_use == false)) or (ui.get(anti_aim_settings[state_id].yaw_jitter1) == "Delay") or (ui.get(anti_aim_settings[state_id].yaw1) == "Off")) and "Off") or ui.get(anti_aim_settings[state_id].yaw_jitter1))
        if inverted > 0 then
            if math.random(0, 1) ~= 0 then
                yaw_jitter2_left = ui.get(anti_aim_settings[state_id].yaw_jitter2_left) - math.random(0, ui.get(anti_aim_settings[state_id].yaw_jitter2_randomize))
            else
                yaw_jitter2_left = ui.get(anti_aim_settings[state_id].yaw_jitter2_left) + math.random(0, ui.get(anti_aim_settings[state_id].yaw_jitter2_randomize))
            end

            if (yaw_jitter2_left > 180) or (yaw_jitter2_left < -180) then yaw_jitter2_left = -180 end
            ui.set(reference.yaw_jitter[2], ((ui.get(anti_aim_settings[state_id].yaw1) ~= "Off") and yaw_jitter2_left) or 0)
        else
            if math.random(0, 1) ~= 0 then
                yaw_jitter2_right = ui.get(anti_aim_settings[state_id].yaw_jitter2_right) - math.random(0, ui.get(anti_aim_settings[state_id].yaw_jitter2_randomize))
            else
                yaw_jitter2_right = ui.get(anti_aim_settings[state_id].yaw_jitter2_right) + math.random(0, ui.get(anti_aim_settings[state_id].yaw_jitter2_randomize))
            end

            if (yaw_jitter2_right > 180) or (yaw_jitter2_right < -180) then yaw_jitter2_right = -180 end
            ui.set(reference.yaw_jitter[2], ((ui.get(anti_aim_settings[state_id].yaw1) ~= "Off") and yaw_jitter2_right) or 0)
        end

        if (ui.get(anti_aim_settings[state_id].yaw1) ~= "Off") and (ui.get(anti_aim_settings[state_id].yaw_jitter1) == "Delay") then
            if ((ui.get(reference.double_tap[1]) and ui.get(reference.double_tap[2])) == true) or ((ui.get(reference.on_shot_anti_aim[1]) and ui.get(reference.on_shot_anti_aim[2])) == true) then
                ui.set(reference.body_yaw[1], (((direction == 180) or (direction == 90) or (direction == -90)) and contains(settings.tweaks, "Static Manuals") and (anti_aim_on_use == false) and "Opposite") or "Static")
            else
                ui.set(reference.body_yaw[1], (((direction == 180) or (direction == 90) or (direction == -90)) and contains(settings.tweaks, "Static Manuals") and (anti_aim_on_use == false) and "Opposite") or "Jitter")
            end
        else
            ui.set(reference.body_yaw[1], (((direction == 180) or (direction == 90) or (direction == -90)) and contains(settings.tweaks, "Static Manuals") and (anti_aim_on_use == false) and "Opposite") or ui.get(anti_aim_settings[state_id].body_yaw1))
        end

local delay_ticks = 2
local delay_mode = ui.get(anti_aim_settings[state_id].yaw_jitter2_delay_mode)

if delay_mode == "Default" then
    delay_ticks = ui.get(anti_aim_settings[state_id].yaw_jitter2_delay)
    if delay_ticks < 1 then delay_ticks = 1 end
elseif delay_mode == "Increas" then
    local min_delay = ui.get(anti_aim_settings[state_id].yaw_jitter2_delay_min)
    local max_delay = ui.get(anti_aim_settings[state_id].yaw_jitter2_delay_max)
    if min_delay > max_delay then min_delay, max_delay = max_delay, min_delay end
    delay_ticks = math.random(min_delay, max_delay)
elseif delay_mode == "Ways" then
    local ways_count = ui.get(anti_aim_settings[state_id].yaw_jitter2_delay_ways_count)
    if ways_count and ways_count >= 1 then
        if globals.realtime() - way_timer > 0.3 then
            way_timer = globals.realtime()
            
            local idx = _G["way_idx"] or 1
            if idx > ways_count then idx = 1 end
            
            local val = ui.get(anti_aim_settings[state_id]["yaw_jitter2_delay_ways_" .. idx])
            if val then 
                way_current_value = val
            end
            
            local next_idx = idx + 1
            if next_idx > ways_count then next_idx = 1 end
            _G["way_idx"] = next_idx
        end
        
        delay_ticks = way_current_value
    end
end

if delayed_jitter_state[state_id] == nil then
    delayed_jitter_state[state_id] = false
end

if ((cmd.command_number % delay_ticks) + 1) > (delay_ticks - 1) then 
    delayed_jitter_state[state_id] = not delayed_jitter_state[state_id]
end

if (ui.get(anti_aim_settings[state_id].yaw1) ~= "Off") and (ui.get(anti_aim_settings[state_id].yaw_jitter1) == "Delay") then
    if ((ui.get(reference.double_tap[1]) and ui.get(reference.double_tap[2])) == true) or ((ui.get(reference.on_shot_anti_aim[1]) and ui.get(reference.on_shot_anti_aim[2])) == true) then
        ui.set(reference.body_yaw[2], (delayed_jitter_state[state_id] and -90) or 90)
    else
        ui.set(reference.body_yaw[2], -40)
    end
else
    ui.set(reference.body_yaw[2], ui.get(anti_aim_settings[state_id].body_yaw2))
end

ui.set(reference.freestanding_body_yaw, ((ui.get(anti_aim_settings[state_id].yaw1) ~= "Off") and (ui.get(anti_aim_settings[state_id].yaw_jitter1) == "Delay") and false) or ui.get(anti_aim_settings[state_id].freestanding_body_yaw))
        if ui.get(anti_aim_settings[state_id].defensive_anti_aimbot) and is_defensive_active() and ((ui.get(reference.double_tap[1]) and ui.get(reference.double_tap[2])) or (ui.get(reference.on_shot_anti_aim[1]) and ui.get(reference.on_shot_anti_aim[2]))) and not ((direction == 180) or (direction == 90) or (direction == -90)) then
            ui.set(reference.pitch[1], ui.get(anti_aim_settings[state_id].defensive_pitch1))
            if ui.get(anti_aim_settings[state_id].defensive_pitch1) == "Random" then
                ui.set(reference.pitch[1], "Custom")
                ui.set(reference.pitch[2], math.random(ui.get(anti_aim_settings[state_id].defensive_pitch2), ui.get(anti_aim_settings[state_id].defensive_pitch3)))
            else
                ui.set(reference.pitch[2], ui.get(anti_aim_settings[state_id].defensive_pitch2))
            end

            ui.set(reference.yaw_jitter[1], "Off")
            ui.set(reference.body_yaw[1], "Opposite")
            if ui.get(anti_aim_settings[state_id].defensive_yaw1) == "180" then
                ui.set(reference.yaw[1], "180")
                ui.set(reference.yaw[2], ui.get(anti_aim_settings[state_id].defensive_yaw2))
            elseif ui.get(anti_aim_settings[state_id].defensive_yaw1) == "Spin" then
                ui.set(reference.yaw[1], "Spin")
                ui.set(reference.yaw[2], ui.get(anti_aim_settings[state_id].defensive_yaw2))
            elseif ui.get(anti_aim_settings[state_id].defensive_yaw1) == "180 Z" then
                ui.set(reference.yaw[1], "180 Z")
                ui.set(reference.yaw[2], ui.get(anti_aim_settings[state_id].defensive_yaw2))
            elseif ui.get(anti_aim_settings[state_id].defensive_yaw1) == "Sideways" then
                ui.set(reference.yaw[1], "180")
                if (cmd.command_number % 4) >= 2 then
                    ui.set(reference.yaw[2], math.random(85, 100))
                else
                    ui.set(reference.yaw[2], math.random(-100, -85))
                end
            elseif ui.get(anti_aim_settings[state_id].defensive_yaw1) == "Random" then
                ui.set(reference.yaw[1], "180")
                ui.set(reference.yaw[2], math.random(-180, 180))
            end
        end

        if ui.get(settings.safe_head_in_air) and ((cmd.in_jump == 1) or (bit.band(entity.get_prop(self, "m_fFlags"), 1) == 0)) and (entity.get_prop(self, "m_flDuckAmount") > 0.8) and ((entity.get_classname(entity.get_player_weapon(self)) == "CKnife") or (entity.get_classname(entity.get_player_weapon(self)) == "CWeaponTaser")) and (anti_aim_on_use == false) and not ((direction == 180) or (direction == 90) or (direction == -90)) then
            ui.set(reference.pitch[1], "Down")
            ui.set(reference.yaw[1], "180")
            ui.set(reference.yaw[2], 0)
            ui.set(reference.yaw_jitter[1], "Off")
            ui.set(reference.body_yaw[1], "Off")
        end

if ui.get(settings.freestanding) and ((contains(settings.freestanding_conditions, "Standing") and (freestanding_state_id == 1)) or (contains(settings.freestanding_conditions, "Moving") and (freestanding_state_id == 2)) or (contains(settings.freestanding_conditions, "Slow motion") and (freestanding_state_id == 3)) or (contains(settings.freestanding_conditions, "Crouching") and (freestanding_state_id == 4)) or (contains(settings.freestanding_conditions, "In air") and (freestanding_state_id == 5))) and (anti_aim_on_use == false) and not ((direction == 180) or (direction == 90) or (direction == -90)) then
    ui.set(reference.freestanding[1], true)
    ui.set(reference.freestanding[2], "Always on")
    if contains(settings.tweaks, "Static Freestandings") then
        ui.set(reference.yaw[1], "180")
        ui.set(reference.yaw[2], 0)
        ui.set(reference.yaw_jitter[1], "Off")
        ui.set(reference.body_yaw[1], "Opposite")
        ui.set(reference.body_yaw[2], 0)
        ui.set(reference.freestanding_body_yaw, true)
    end
else
    ui.set(reference.freestanding[1], false)
    ui.set(reference.freestanding[2], "On hotkey")
end

        if ui.get(settings.avoid_backstab) and (anti_aim_on_use == false) and not ((direction == 180) or (direction == 90) or (direction == -90)) then
            local players = entity.get_players(true)
            if players ~= nil then
                for i, enemy in pairs(players) do
                    for h = 0, 18 do
                        local head_x, head_y, head_z = entity.hitbox_position(players[i], h)
                        local wx, wy = renderer.world_to_screen(head_x, head_y, head_z)
                        local fractions, entindex_hit = client.trace_line(self, eye_x, eye_y, eye_z, head_x, head_y, head_z)
                        if (250 >= vector(entity.get_prop(enemy, "m_vecOrigin")):dist(vector(entity.get_prop(self, "m_vecOrigin")))) and entity.is_alive(enemy) and (entity.get_player_weapon(enemy) ~= nil) and (entity.get_classname(entity.get_player_weapon(enemy)) == "CKnife") and ((entindex_hit == players[i]) or (fractions == 1)) and not entity.is_dormant(players[i]) then
                            ui.set(reference.yaw[1], "180")
                            ui.set(reference.yaw[2], -180)
                        end
                    end
                end
            end
        end

        if anti_aim_settings[state_id] and anti_aim_settings[state_id].force_break_lc then
            if ui.get(anti_aim_settings[state_id].force_break_lc) then
                cmd.force_defensive = true
            end
        end
    end)

    client.set_event_callback("paint_ui", function()
        if entity.get_local_player() == nil then cheked_ticks = 0 end
        if not ui.is_menu_open() then return end
        local tab = ui.get(current_tab)
        local is_aa = tab == "Anti-Aim"
        local is_vis = tab == "Visuals"
        local is_misc = tab == "Misc"
        local sub = is_aa and ui.get(current_state_menu) or ""
        local is_builder = is_aa and sub == "builder"
        local is_keys = is_aa and sub == "keybinds"
        local is_other = is_aa and sub == "other"
        ui.set_visible(reference.aa_enable, false)
        ui.set_visible(reference.pitch[1], false)
        ui.set_visible(reference.pitch[2], false)
        ui.set_visible(reference.yaw_base, false)
        ui.set_visible(reference.yaw[1], false)
        ui.set_visible(reference.yaw[2], false)
        ui.set_visible(reference.yaw_jitter[1], false)
        ui.set_visible(reference.yaw_jitter[2], false)
        ui.set_visible(reference.body_yaw[1], false)
        ui.set_visible(reference.body_yaw[2], false)
        ui.set_visible(reference.freestanding_body_yaw, false)
        ui.set_visible(reference.edge_yaw, false)
        ui.set_visible(reference.freestanding[1], false)
        ui.set_visible(reference.freestanding[2], false)
        ui.set_visible(reference.roll, false)
        ui.set_visible(current_state_menu, is_aa)
        ui.set_visible(settings.anti_aim_state, is_builder)
        ui.set_visible(settings.avoid_backstab, is_other)
        ui.set_visible(settings.safe_head_in_air, is_other)
        ui.set_visible(defensive1, is_other)
        ui.set_visible(settings.manual_forward, is_keys)
        ui.set_visible(settings.manual_right, is_keys)
        ui.set_visible(settings.manual_left, is_keys)
        ui.set_visible(settings.freestanding, is_keys)
        ui.set_visible(settings.warmup_disabler, is_other)
        ui.set_visible(settings.anti_bruteforce, is_other)
        ui.set_visible(settings.anti_bruteforce_type, is_other and ui.get(settings.anti_bruteforce))
        ui.set_visible(settings.freestanding_conditions, is_keys)
        ui.set_visible(settings.tweaks, is_keys)
        ui.set_visible(master_switch, is_vis)
        ui.set_visible(hitlog_hit_color, is_vis and ui.get(master_switch))
        ui.set_visible(hitlog_miss_color, is_vis and ui.get(master_switch))
        ui.set_visible(console_filter, is_misc)
        ui.set_visible(animationsEnabled, is_misc)
        ui.set_visible(animations, is_misc and ui.get(animationsEnabled))
        ui.set_visible(fastladder, is_misc)
        ui.set_visible(recharge, is_misc)
        ui.set_visible(inds, is_vis)
        ui.set_visible(bullet_tracer_clr, is_vis)
        ui.set_visible(bullet_tracer_enable, is_vis)
        ui.set_visible(aspectratio, is_vis)
        ui.set_visible(aspect_ratio_slider, is_vis and ui.get(aspectratio))
        ui.set_visible(thirdperson, is_vis)
        ui.set_visible(thirdperson_distance, is_vis and ui.get(thirdperson))
        ui.set_visible(pusto2, is_vis)
        ui.set_visible(clanTag, is_vis)
        ui.set_visible(viewmodel, is_vis)
        ui.set_visible(viewmodel_fov, is_vis and ui.get(viewmodel))
        ui.set_visible(viewmodel_offset_x, is_vis and ui.get(viewmodel))
        ui.set_visible(viewmodel_offset_y, is_vis and ui.get(viewmodel))
        ui.set_visible(viewmodel_offset_z, is_vis and ui.get(viewmodel))
        ui.set_visible(misc_, is_misc)
        ui.set_visible(line3, is_misc)
        ui.set_visible(damage_ind, is_vis)
        ui.set_visible(mindamageind, is_vis)
        ui.set_visible(indcolors, is_vis)
        ui.set_visible(trashTalk, is_vis)
        ui.set_visible(trashTalk_vibor, is_vis and ui.get(trashTalk))
        ui.set_visible(watermarkEnable, is_vis)
        ui.set_visible(watermark_mode, is_vis and ui.get(watermarkEnable))
        ui.set_visible(keybinds_enabled, is_vis)
        local is_keybinds_enabled = is_vis and ui.get(keybinds_enabled)
        ui.set_visible(keybinds_color, is_keybinds_enabled)
        ui.set_visible(keybinds_visible_binds, is_keybinds_enabled)
        ui.set_visible(keybinds_rename_bind, is_keybinds_enabled)
        ui.set_visible(keybinds_new_name, is_keybinds_enabled)
        ui.set_visible(keybinds_apply_rename, is_keybinds_enabled)
            ui.set_visible(nile2, is_vis)
            ui.set_visible(polosa, is_vis)
            ui.set_visible(other_, is_vis)
            ui.set_visible(visual_, is_vis)
            local cur_state = is_builder and ui.get(settings.anti_aim_state) or ""
            for i = 1, #anti_aim_states do
                local s = anti_aim_settings[i]
                local show = is_builder and cur_state == anti_aim_states[i]
                local yaw_on = show and ui.get(s.yaw1) ~= "Off"
                local jit = yaw_on and ui.get(s.yaw_jitter1)
                local jit_delay = jit == "Delay"
                local jit_not_off = jit ~= "Off"
                local def_on = show and ui.get(s.defensive_anti_aimbot)
                ui.set_visible(s.override_state, show and i > 1)
                ui.set_visible(s.pitch1, show)
                ui.set_visible(s.pitch2, show and ui.get(s.pitch1) == "Custom")
                ui.set_visible(s.yaw_base, show)
                ui.set_visible(s.yaw1, show)
                ui.set_visible(s.yaw2_left, yaw_on and not jit_delay)
                ui.set_visible(s.yaw2_right, yaw_on and not jit_delay)
                ui.set_visible(s.yaw2_randomize, yaw_on and not jit_delay)
                ui.set_visible(s.yaw_jitter1, yaw_on)
                ui.set_visible(s.yaw_jitter2_left, yaw_on and jit_not_off)
                ui.set_visible(s.yaw_jitter2_right, yaw_on and jit_not_off)
                ui.set_visible(s.yaw_jitter2_randomize, yaw_on and jit_not_off)
                local show_delay = yaw_on and jit_delay
                local dm = show_delay and ui.get(s.yaw_jitter2_delay_mode) or ""
                ui.set_visible(s.yaw_jitter2_delay_mode, show_delay)
                ui.set_visible(s.yaw_jitter2_delay, show_delay and dm == "Default")
                ui.set_visible(s.yaw_jitter2_delay_min, show_delay and dm == "Increas")
                ui.set_visible(s.yaw_jitter2_delay_max, show_delay and dm == "Increas")
                local wm = show_delay and dm == "Ways"
                local wc = wm and ui.get(s.yaw_jitter2_delay_ways_count) or 0
                ui.set_visible(s.yaw_jitter2_delay_ways_count, wm)
                ui.set_visible(s.yaw_jitter2_delay_ways_1, wm and wc >= 1)
                ui.set_visible(s.yaw_jitter2_delay_ways_2, wm and wc >= 2)
                ui.set_visible(s.yaw_jitter2_delay_ways_3, wm and wc >= 3)
                ui.set_visible(s.yaw_jitter2_delay_ways_4, wm and wc >= 4)
                ui.set_visible(s.yaw_jitter2_delay_ways_5, wm and wc >= 5)
                ui.set_visible(s.yaw_jitter2_delay_ways_6, wm and wc >= 6)
                local by_on = show and not jit_delay
                local by1 = by_on and ui.get(s.body_yaw1) or "Off"
                ui.set_visible(s.body_yaw1, by_on)
                ui.set_visible(s.body_yaw2, by_on and by1 ~= "Off" and by1 ~= "Opposite")
                ui.set_visible(s.freestanding_body_yaw, by_on and by1 ~= "Off")
                ui.set_visible(s.force_break_lc, show)
                ui.set_visible(s.defensive_anti_aimbot, show and i ~= 9)
                local dp1 = def_on and ui.get(s.defensive_pitch1) or "Off"
                ui.set_visible(s.defensive_pitch1, def_on and i ~= 9)
                ui.set_visible(s.defensive_pitch2, def_on and i ~= 9 and (dp1 == "Random" or dp1 == "Custom"))
                ui.set_visible(s.defensive_pitch3, def_on and i ~= 9 and dp1 == "Random")
                local dy1 = def_on and ui.get(s.defensive_yaw1) or ""
                ui.set_visible(s.defensive_yaw1, def_on and i ~= 9)
                ui.set_visible(s.defensive_yaw2, def_on and i ~= 9 and (dy1 == "180" or dy1 == "Spin" or dy1 == "180 Z"))
            end
            ui.set(anti_aim_settings[1].override_state, true)

            local is_cfg = tab == "Config"
            ui.set_visible(buy_bot_enabled, is_misc)
            ui.set_visible(buy_bot_primary, is_misc and ui.get(buy_bot_enabled))
            ui.set_visible(buy_bot_secondary, is_misc and ui.get(buy_bot_enabled))
            ui.set_visible(buy_bot_utility, is_misc and ui.get(buy_bot_enabled))
            ui.set_visible(scope_master_switch, is_vis)
            local scope_on = is_vis and ui.get(scope_master_switch)
            ui.set_visible(scope_color_picker, scope_on)
            ui.set_visible(scope_initial_pos, scope_on)
            ui.set_visible(scope_offset, scope_on)
            ui.set_visible(scope_fade_speed, scope_on)
            ui.set_visible(velocity_warning.enabled, is_vis)
            local vel_on = is_vis and ui.get(velocity_warning.enabled)
            ui.set_visible(velocity_warning.offset, vel_on)
            ui.set_visible(velocity_warning.color, vel_on)

    end)

    local refs = {
        slowmotion = ui.reference("AA", "Other", "Slow motion"),
        OSAAA = ui.reference("AA", "Other", "On shot anti-aim"),
        Legmoves = ui.reference("AA", "Other", "Leg movement"),
        legit = ui.reference("LEGIT", "Aimbot", "Enabled"),
        minimum_damage_override = {ui.reference("Rage", "Aimbot", "Minimum damage override")},
        fakeDuck = ui.reference("RAGE", "Other", "Duck peek assist"),
        minimum_damage = ui.reference("Rage", "Aimbot", "Minimum damage"),
        hitChance = ui.reference("RAGE", "Aimbot", "Minimum hit chance"),
        safePoint = ui.reference("RAGE", "Aimbot", "Force safe point"),
        forceBaim = ui.reference("RAGE", "Aimbot", "Force body aim"),
        dtLimit = ui.reference("RAGE", "Aimbot", "Double tap fake lag limit"),
        quickPeek = {ui.reference("RAGE", "Other", "Quick peek assist")},
        dt = {ui.reference("RAGE", "Aimbot", "Double tap")},
        enabled = ui.reference("AA", "Anti-aimbot angles", "Enabled"),
        pitch = {ui.reference("AA", "Anti-aimbot angles", "pitch")},
        roll = ui.reference("AA", "Anti-aimbot angles", "roll"),
        yawBase = ui.reference("AA", "Anti-aimbot angles", "Yaw base"),
        yaw = {ui.reference("AA", "Anti-aimbot angles", "Yaw")},
        flLimit = ui.reference("AA", "Fake lag", "Limit"),
        flamount = ui.reference("AA", "Fake lag", "Amount"),
        flenabled = ui.reference("AA", "Fake lag", "Enabled"),
        flVariance = ui.reference("AA", "Fake lag", "Variance"),
        AAfake = ui.reference("AA", "Other", "Fake peek"),
        fsBodyYaw = ui.reference("AA", "anti-aimbot angles", "Freestanding body yaw"),
        edgeYaw = ui.reference("AA", "Anti-aimbot angles", "Edge yaw"),
        yawJitter = {ui.reference("AA", "Anti-aimbot angles", "Yaw jitter")},
        bodyYaw = {ui.reference("AA", "Anti-aimbot angles", "Body yaw")},
        freeStand = {ui.reference("AA", "Anti-aimbot angles", "Freestanding")},
        os = {ui.reference("AA", "Other", "On shot anti-aim")},
        slow = {ui.reference("AA", "Other", "Slow motion")},
        fakeLag = {ui.reference("AA", "Fake lag", "Limit")},
        legMovement = ui.reference("AA", "Other", "Leg movement"),
        indicators = {ui.reference("VISUALS", "Other ESP", "Feature indicators")},
        ping = {ui.reference("MISC", "Miscellaneous", "Ping spike")}
    }

    local func = {
        render_text = function(x, y, ...)
            local x_Offset = 0
            local args = {...}
            for i, line in pairs(args) do
                local r, g, b, a, text = unpack(line)
                local size = vector(renderer.measure_text("-d", text))
                renderer.text(x + x_Offset, y, r, g, b, a, "-d", 0, text)
                x_Offset = x_Offset + size.x
            end
        end,
        easeInOut = function(t) return ((t > 0.5) and ((4 * ((t - 1) ^ 3)) + 1)) or (4 * (t ^ 3)) end,
        rec = function(x, y, w, h, radius, color)
            radius = math.min(x / 2, y / 2, radius)
            local r, g, b, a = unpack(color)
            renderer.rectangle(x, y + radius, w, h - (radius * 2), r, g, b, a)
            renderer.rectangle(x + radius, y, w - (radius * 2), radius, r, g, b, a)
            renderer.rectangle(x + radius, (y + h) - radius, w - (radius * 2), radius, r, g, b, a)
            renderer.circle(x + radius, y + radius, r, g, b, a, radius, 180, 0.25)
            renderer.circle((x - radius) + w, y + radius, r, g, b, a, radius, 90, 0.25)
            renderer.circle((x - radius) + w, (y - radius) + h, r, g, b, a, radius, 0, 0.25)
            renderer.circle(x + radius, (y - radius) + h, r, g, b, a, radius, -90, 0.25)
        end,
        rec_outline = function(x, y, w, h, radius, thickness, color)
            radius = math.min(w / 2, h / 2, radius)
            local r, g, b, a = unpack(color)
            if radius == 1 then
                renderer.rectangle(x, y, w, thickness, r, g, b, a)
                renderer.rectangle(x, (y + h) - thickness, w, thickness, r, g, b, a)
            else
                renderer.rectangle(x + radius, y, w - (radius * 2), thickness, r, g, b, a)
                renderer.rectangle(x + radius, (y + h) - thickness, w - (radius * 2), thickness, r, g, b, a)
                renderer.rectangle(x, y + radius, thickness, h - (radius * 2), r, g, b, a)
                renderer.rectangle((x + w) - thickness, y + radius, thickness, h - (radius * 2), r, g, b, a)
                renderer.circle_outline(x + radius, y + radius, r, g, b, a, radius, 180, 0.25, thickness)
                renderer.circle_outline(x + radius, (y + h) - radius, r, g, b, a, radius, 90, 0.25, thickness)
                renderer.circle_outline((x + w) - radius, y + radius, r, g, b, a, radius, -90, 0.25, thickness)
                renderer.circle_outline((x + w) - radius, (y + h) - radius, r, g, b, a, radius, 0, 0.25, thickness)
            end
        end,
        clamp = function(x, min, max) return ((x < min) and min) or ((x > max) and max) or x end,
        table_contains = function(tbl, value)
            for i = 1, #tbl do
                if tbl[i] == value then return true end
            end
            return false
        end,
        setAATab = function(ref)
            ui.set_visible(refs.enabled, ref)
            ui.set_visible(refs.pitch[1], ref)
            ui.set_visible(refs.pitch[2], ref)
            ui.set_visible(refs.roll, ref)
            ui.set_visible(refs.slowmotion, ref)
            ui.set_visible(refs.Legmoves, ref)
            ui.set_visible(refs.yawBase, ref)
            ui.set_visible(refs.yaw[1], ref)
            ui.set_visible(refs.yaw[2], ref)
            ui.set_visible(refs.yawJitter[1], ref)
            ui.set_visible(refs.yawJitter[2], ref)
            ui.set_visible(refs.bodyYaw[1], ref)
            ui.set_visible(refs.bodyYaw[2], ref)
            ui.set_visible(refs.freeStand[1], ref)
            ui.set_visible(refs.freeStand[2], ref)
            ui.set_visible(refs.fsBodyYaw, ref)
            ui.set_visible(refs.edgeYaw, ref)
            ui.set_visible(refs.flLimit, ref)
            ui.set_visible(refs.flamount, ref)
            ui.set_visible(refs.flVariance, ref)
            ui.set_visible(refs.flenabled, ref)
            ui.set_visible(refs.AAfake, ref)
            ui.set_visible(refs.OSAAA, ref)
        end,
        findDist = function(x1, y1, z1, x2, y2, z2) return math.sqrt(((x2 - x1) ^ 2) + ((y2 - y1) ^ 2) + ((z2 - z1) ^ 2)) end,
        resetAATab = function()
            ui.set(refs.OSAAa, false)
            ui.set(refs.enabled, false)
            ui.set(refs.pitch[1], "Off")
            ui.set(refs.pitch[2], 0)
            ui.set(refs.roll, 0)
            ui.set(refs.slowmotion, false)
            ui.set(refs.yawBase, "local view")
            ui.set(refs.yaw[1], "Off")
            ui.set(refs.yaw[2], 0)
            ui.set(refs.yawJitter[1], "Off")
            ui.set(refs.yawJitter[2], 0)
            ui.set(refs.bodyYaw[1], "Off")
            ui.set(refs.bodyYaw[2], 0)
            ui.set(refs.freeStand[1], false)
            ui.set(refs.freeStand[2], "On hotkey")
            ui.set(refs.fsBodyYaw, false)
            ui.set(refs.edgeYaw, false)
            ui.set(refs.flLimit, false)
            ui.set(refs.flamount, false)
            ui.set(refs.flenabled, false)
            ui.set(refs.flVariance, false)
            ui.set(refs.AAfake, false)
        end,
        type_from_string = function(input)
            if type(input) ~= "string" then return input end
            local value = input:lower()
            if value == "true" then
                return true
            elseif value == "false" then
                return false
            elseif tonumber(value) ~= nil then
                return tonumber(value)
            else
                return tostring(input)
            end
        end,
        lerp = function(start, vend, time) return start + ((vend - start) * time) end,
        vec_angles = function(angle_x, angle_y)
            local sy = math.sin(math.rad(angle_y))
            local cy = math.cos(math.rad(angle_y))
            local sp = math.sin(math.rad(angle_x))
            local cp = math.cos(math.rad(angle_x))
            return cp * cy, cp * sy, -sp
        end,
        hex = function(arg)
            local result = "\a"
            for key, value in next, arg do
                local output = ""
                while value > 0 do
                    local index = math.fmod(value, 16) + 1
                    value = math.floor(value / 16)
                    output = string.sub("0123456789ABCDEF", index, index) .. output
                end

                if #output == 0 then
                    output = "00"
                elseif #output == 1 then
                    output = "0" .. output
                end

                result = result .. output
            end
            return result .. "FF"
        end,
        split = function(inputstr, sep)
            if sep == nil then sep = "%s" end
            local t = {}
            for str in string.gmatch(inputstr, "([^" .. sep .. "]+)") do
                table.insert(t, str)
            end
            return t
        end,
        RGBAtoHEX = function(redArg, greenArg, blueArg, alphaArg) return string.format("%.2x%.2x%.2x%.2x", redArg, greenArg, blueArg, alphaArg) end,
        create_color_array = function(r, g, b, string)
            local colors = {}
            for i = 0, #string do
                local color = {r, g, b, 255 * math.abs(1 * math.cos(((2 * math.pi * globals.curtime()) / 4) + ((i * 5) / 30)))}
                table.insert(colors, color)
            end
            return colors
        end,
        textArray = function(string)
            local result = {}
            for i = 1, #string do
                result[i] = string.sub(string, i, i)
            end
            return result
        end,
        includes = function(tbl, value)
            for i = 1, #tbl do
                if tbl[i] == value then return true end
            end
            return false
        end,
        gradient_text = function(r1, g1, b1, a1, r2, g2, b2, a2, text)
            local output = ""
            local len = #text - 1
            local rinc = (r2 - r1) / len
            local ginc = (g2 - g1) / len
            local binc = (b2 - b1) / len
            local ainc = (a2 - a1) / len
            for i = 1, len + 1 do
                output = output .. ("\a%02x%02x%02x%02x%s"):format(r1, g1, b1, a1, text:sub(i, i))
                r1 = r1 + rinc
                g1 = g1 + ginc
                b1 = b1 + binc
                a1 = a1 + ainc
            end
            return output
        end,
        time_to_ticks = function(t) return math.floor(0.5 + (t / globals.tickinterval())) end,
        headVisible = function(enemy)
            local_player = entity.get_local_player()
            if local_player == nil then return end
            local ex, ey, ez = entity.hitbox_position(enemy, 1)
            local hx, hy, hz = entity.hitbox_position(local_player, 1)
            local head_fraction, head_entindex_hit = client.trace_line(enemy, ex, ey, ez, hx, hy, hz)
            if (head_entindex_hit == local_player) or (head_fraction == 1) then
                return true
            else
                return false
            end
        end
    }

    local legsSaved = false
    local legsTypes = {
        [1] = "Off",
        [2] = "Always slide",
        [3] = "Never slide"
    }

    local ground_ticks = 0
    client.set_event_callback("pre_render", function()
        if not ui.get(animationsEnabled) then return end
        if not entity.get_local_player() then return end
        local flags = entity.get_prop(entity.get_local_player(), "m_fFlags")
        ground_ticks = ((bit.band(flags, 1) == 0) and 0) or ((ground_ticks < 5) and (ground_ticks + 1)) or ground_ticks
        if func.table_contains(ui.get(animations), "Static legs") then entity.set_prop(entity.get_local_player(), "m_flPoseParameter", 1, 6) end
        if func.table_contains(ui.get(animations), "Kinguru") then
            entity.set_prop(entity.get_local_player(), "m_flPoseParameter", math.random(0, 10) / 10, 3)
            entity.set_prop(entity.get_local_player(), "m_flPoseParameter", math.random(0, 10) / 10, 7)
            entity.set_prop(entity.get_local_player(), "m_flPoseParameter", math.random(0, 10) / 10, 6)
        end

        if func.table_contains(ui.get(animations), "Leg fucker") then
            if not legsSaved then legsSaved = ui.get(refs.legMovement) end
            ui.set_visible(refs.legMovement, false)
            if func.table_contains(ui.get(animations), "Leg fucker") then
                ui.set(refs.legMovement, legsTypes[math.random(1, 3)])
                entity.set_prop(entity.get_local_player(), "m_flPoseParameter", 9, 0)
            end
        elseif (legsSaved == "Off") or (legsSaved == "Always slide") or (legsSaved == "Never slide") then
            ui.set_visible(refs.legMovement, true)
            ui.set(refs.legMovement, legsSaved)
            legsSaved = false
        end

        if func.table_contains(ui.get(animations), "0 pitch on landing") then
            ground_ticks = ((bit.band(flags, 1) == 1) and (ground_ticks + 1)) or 0
            if (ground_ticks > 20) and (ground_ticks < 150) then entity.set_prop(entity.get_local_player(), "m_flPoseParameter", 0.5, 12) end
        end

        if func.table_contains(ui.get(animations), "Moonwalk") then
            if not legsSaved then legsSaved = ui.get(refs.legMovement) end
            ui.set_visible(refs.legMovement, false)
            entity.set_prop(entity.get_local_player(), "m_flPoseParameter", 0, 7)
            local me = entity.get_local_player()
            local onground = bit.band(flags, 1) ~= 0
            ui.set(refs.legMovement, "Off")
        elseif (legsSaved == "Off") or (legsSaved == "Always slide") or (legsSaved == "Never slide") then
            ui.set_visible(refs.legMovement, true)
            ui.set(refs.legMovement, legsSaved)
            legsSaved = false
        end
    end)

function apply_console_filter()
    if ui.get(console_filter) then
        cvar.con_filter_text:set_string("cool text")
        cvar.con_filter_enable:set_int(1)
    else
        cvar.con_filter_enable:set_int(0)
    end
end

ui.set_callback(console_filter, apply_console_filter)

if ui.get(console_filter) then
    apply_console_filter()
end

client.set_event_callback("shutdown", function()
    cvar.con_filter_enable:set_int(0)
end)
   
    local console_command = client.exec
    local client_userid_to_entindex = client.userid_to_entindex
    local client_draw_debug_text = client.draw_debug_text
    local client_draw_hitboxes = client.draw_hitboxes
    local client_random_int = client.random_int
    local client_random_float = client.random_float
    local client_draw_text = client.draw_text
    local client_draw_rectangle = client.draw_rectangle
    local client_draw_line = client.draw_line
    client_world_to_screen = client.world_to_screen
    local client_is_local_player = client.is_local_player
    local client_delay_call = client.delay_call
    local clatency = client.latency
    indicator = client.draw_indicator
    client_visible = client.visible
    cvar_is = client.get_cvar
    local entity_get_local_player, entity_is_enemy, entity_hitbox_position, entity_get_player_name, entity_get_steam64, entity_get_bounding_box, entity_get_all, entity_set_prop = entity.get_local_player, entity.is_enemy, entity.hitbox_position, entity.get_player_name, entity.get_steam64, entity.get_bounding_box, entity.get_all, entity.set_prop
    local chat_spammer = {}
chat_spammer.phrases = {
    kill = {
        {"12"}, 
        {"1]"}, 
        {"1"}, 
        {"1e"}, 
        {"1e", "гремлин ебаный"}, 
        {"1", "толстый уебок"}, 
        {"вот так выглядит доминация"}, 
        {"12"}, 
        {"скачать пастерия луа бесплатно"}, 
        {"пропагандирую дипсик"}, 
        {"ez", "owned"}, 
        {"1"}, 
        {"1e"}, 
        {"@everyone", "вы видели как я его выебал?"}, 
        {"опять ты упал", "ливни уже нахуй с сервера"}, 
        {"помиссай", "сын шлюхи"}, 
        {"ё1"}, 
        {"опять в моих ногах", "аашки в пастерии бустят"}, 
        {"с дефолт пресетом ебу тебя клопа ебаного"}, 
        {"с чем ебу тебя?", "пастерия луа называется"}, 
        {"1ь"}, 
        {" :3 Pasteriya <3"}, 
        {"скачай и не позорься шакал ебаный - dsc.gg/Pasteriya.lua"}, 
        {"иди задонь мне хач ебаный", "а то луашку не скачал, а я то пастер"}, 
        {"членяку пососал", "опять", "ебанат когда уже играть научишься"}, 
        {" WORLD FUCK HAHA PASTERIYA.LUA"}, 
        {"ебать изи убил", "спросишь как?", "а пидор"}, 
        {"я с PASTERIYA.LUA сучки"}, 
        {"ё1"}, 
        {"был нубом, стал хохлом"}, 
        {"W I N N E R WITH P A S T E R I Y A"}
    },
    death = {
        {"gbljh t,fysq", "пидор ебаный"}, 
        {"говно ебаное", "фу"}, 
        {"ненене", "везучий долбаеб"}, 
        {"да ебаная терпила", "фу блять"}, 
        {"iq iq", "сын шлюхи"}, 
        {"понадейся на чит", "хуевый"}, 
        {"ДА ФУ", "СЫН ШЛЮХИ", "ЕБАНОЙ"}, 
        {"говно ебаное", "без пастерии"}, 
        {"шлюха"}, 
        {"бомж с статиками"}, 
        {",JV;", "ЗАРЫГАННАЯ ШЛЮХА"}, 
        {"фу нахуй", "я тебя забаню ща", "идиот"}, 
        {"фу бля", "уебище", "закрой ебало"}, 
        {"эх эх", "пастерия не спасла"}, 
        {"педик хуевый", "мать ебал твою", "моча"}, 
        {"да гоблин ебаный", "что ты делаешь"}, 
        {"ЫЗВЗХПХЫЗ", "НУ ЧТО ЗА БОТ"}, 
        {"ну бот", "везучий", "я те глотку вырву"}
    }
}

chat_spammer.phrase_count = {
    death = 0,
    kill = 0
}

    chat_spammer.handle = function(e)
        if not ui.get(trashTalk) then return end
        local player = entity.get_local_player()
        if player == nil then return end
        local victim = client.userid_to_entindex(e.userid)
        if victim == nil then return end
        local attacker = client.userid_to_entindex(e.attacker)
        if attacker == nil then return end
        chat_spammer.phrase_count.death = chat_spammer.phrase_count.death + 1
        if chat_spammer.phrase_count.death > #chat_spammer.phrases.death then chat_spammer.phrase_count.death = 1 end
        chat_spammer.phrase_count.kill = chat_spammer.phrase_count.kill + 1
        if chat_spammer.phrase_count.kill > #chat_spammer.phrases.kill then chat_spammer.phrase_count.kill = 1 end
        local phrase = {
            death = chat_spammer.phrases.death[chat_spammer.phrase_count.death],
            kill = chat_spammer.phrases.kill[chat_spammer.phrase_count.kill]
        }

        if func.includes(ui.get(trashTalk_vibor), "Kill") then
            if (attacker == player) and (victim ~= player) then
                for i = 1, #phrase.kill do
                    client.delay_call(i * 2, function() client.exec(("say %s"):format(phrase.kill[i])) end)
                end
            end
        end

        if func.includes(ui.get(trashTalk_vibor), "Death") then
            if (attacker ~= player) and (victim == player) then
                for i = 1, #phrase.death do
                    client.delay_call(i * 2, function() client.exec(("say %s"):format(phrase.death[i])) end)
                end
            end
        end
    end

    client.set_event_callback("player_death", chat_spammer.handle)
    client.set_event_callback("setup_command", function()
        if entity.get_local_player() == nil then return end
        gamerulesproxy = entity.get_all("CCSGameRulesProxy")[1]
        warmup = entity.get_prop(gamerulesproxy, "m_bWarmupPeriod")
        if ui.get(settings.warmup_disabler) and (warmup == 1) then
            ui.set(reference.body_yaw[1], "Off")
            ui.set(reference.yaw[2], math.random(-180, 180))
            ui.set(reference.yaw_jitter[1], "Random")
            ui.set(reference.pitch[1], "Random")
        end
    end)

    local clantag_anim = function(text, indices)
        local text_anim = "               " .. text .. ""
        local tickinterval = globals.tickinterval()
        local tickcount = globals.tickcount() + func.time_to_ticks(client.latency())
        local i = tickcount / func.time_to_ticks(0.2)
        i = math.floor(i % #indices)
        i = indices[i + 1] + 1
        return string.sub(text_anim, i, i + 15)
    end

    local clantag = {
        steam = steamworks.ISteamFriends,
        prev_ct = "",
        orig_ct = "",
        enb = false
    }

    local function get_original_clantag()
        local clan_count = clantag.steam.GetClanCount()
        for i = 0, clan_count do
            local group_id = clantag.steam.GetClanByIndex(i)
            if group_id == clan_id then return clantag.steam.GetClanTag(group_id) end
        end
    end

    local function clantag_set()
        local lua_name = "Pasteriya recode"
        if ui.get(clanTag) then
            if ui.get(ui.reference("Misc", "Miscellaneous", "Clan tag spammer")) then return end
            local clan_tag = clantag_anim(lua_name, {0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 11, 11, 11, 12, 13, 14, 15, 16, 17, 18, 19, 20, 21, 22, 23, 24, 25})
            if entity.get_prop(entity.get_game_rules(), "m_gamePhase") == 5 then
                clan_tag = clantag_anim("Pasteriya", {10})
                client.set_clan_tag(clan_tag)
            elseif entity.get_prop(entity.get_game_rules(), "m_timeUntilNextPhaseStarts") ~= 0 then
                clan_tag = clantag_anim("Pasteriya", {10})
                client.set_clan_tag(clan_tag)
            elseif clan_tag ~= clantag.prev_ct then
                client.set_clan_tag(clan_tag)
            end

            clantag.prev_ct = clan_tag
            clantag.enb = true
        elseif clantag.enb == true then
            client.set_clan_tag(get_original_clantag())
            clantag.enb = false
        end
    end

    clantag.paint = function() if entity.get_local_player() ~= nil then if (globals.tickcount() % 2) == 0 then clantag_set() end end end
    clantag.run_command = function(e) if entity.get_local_player() ~= nil then if e.chokedcommands == 0 then clantag_set() end end end
    clantag.player_connect_full = function(e) if client.userid_to_entindex(e.userid) == entity.get_local_player() then clantag.orig_ct = get_original_clantag() end end
    clantag.shutdown = function() client.set_clan_tag(get_original_clantag()) end
    client.set_event_callback("paint", clantag.paint)
    client.set_event_callback("run_command", clantag.run_command)
    client.set_event_callback("player_connect_full", clantag.player_connect_full)
    client.set_event_callback("shutdown", clantag.shutdown)




if hit_data_store == nil then
    hit_data_store = {}
end

if hitgroup_names == nil then
    hitgroup_names = {"generic", "head", "chest", "stomach", "left arm", "right arm", "left leg", "right leg", "neck", "?", "gear"}
end

client.set_event_callback("aim_fire", function(e)
    if not ui.get(master_switch) then return end
    
    hit_data_store[e.id] = {
        handle_time = globals.realtime(),
        hit_chance = math.max(math.floor((e.hit_chance or 0) + 0.5), 0),
        fire_tick = globals.tickcount(), 
        target_tick = e.tick,
        damage = e.damage,
        target = e.target
    }
end)


client.set_event_callback("aim_hit", function(e)
    if not ui.get(master_switch) or (e.id == nil) then return end
    
    local group = hitgroup_names[e.hitgroup + 1] or "?"
    local pre_data = hit_data_store[e.id]
    
    if not pre_data then return end
    
    local hit_chance = pre_data.hit_chance or 0
    local backtrack = 0
    
    if pre_data.fire_tick and pre_data.target_tick then
        backtrack = pre_data.fire_tick - pre_data.target_tick
        if backtrack < 0 then backtrack = 0 end
    end
    
    local target_name = entity.get_player_name(e.target)
    local remaining_hp = entity.get_prop(e.target, "m_iHealth")
    
    local hit_r, hit_g, hit_b, hit_a = ui.get(hitlog_hit_color)
    
    local console_msg = string.format("Pasteriya ~ Hit %s in %s for %d dmg (%d hp)", 
        target_name, group, e.damage, remaining_hp)
    
    if hit_chance > 0 then
        console_msg = console_msg .. string.format(" (hs=%d%%)", hit_chance)
    end
    if backtrack > 0 then
        console_msg = console_msg .. string.format(" (bt=%d)", backtrack)
    end
    
    client.color_log(hit_r, hit_g, hit_b, console_msg)
    
    local screen_text = string.format("Hit %s in %s for %d dmg (%d hp)", target_name, group, e.damage, remaining_hp)
    if hit_chance > 0 then
        screen_text = screen_text .. string.format(" (hs=%d%%)", hit_chance)
    end
    if backtrack > 0 then
        screen_text = screen_text .. string.format(" (bt=%d)", backtrack)
    end
    new_notify(screen_text, hit_r, hit_g, hit_b, 255)
    
    hit_data_store[e.id] = nil
end)

client.set_event_callback("aim_miss", function(e)
    if not ui.get(master_switch) then return end
    
    local group = hitgroup_names[e.hitgroup + 1] or "?"
    local pre_data = hit_data_store[e.id]
    
    if not pre_data then return end
    
    local hit_chance = pre_data.hit_chance or 0
    local backtrack = 0
    
    if pre_data.fire_tick and pre_data.target_tick then
        backtrack = pre_data.fire_tick - pre_data.target_tick
        if backtrack < 0 then backtrack = 0 end
    end
    
    local target_name = entity.get_player_name(e.target)
    local miss_reason_raw = e.reason or "unknown"
    
    local local_player = entity.get_local_player()
    local is_local_dead = false
    local is_target_dead = false
    
    if local_player then
        is_local_dead = not entity.is_alive(local_player)
    end
    
    if e.target and entity.is_alive(e.target) == false then
        is_target_dead = true
    end
    
    local display_reason
    if miss_reason_raw == "spread" then
        display_reason = "spread"
    elseif miss_reason_raw == "prediction error" then
        display_reason = "prediction error"
    elseif miss_reason_raw == "unregistered shot" then
        display_reason = "unregistered"
    elseif miss_reason_raw == "death" or miss_reason_raw == "dead" then
        if is_local_dead and not is_target_dead then
            display_reason = "death"
        elseif is_target_dead and not is_local_dead then
            display_reason = "player death"
        else
            display_reason = "?"
        end
    else
        display_reason = "?"
    end
    
    local miss_r, miss_g, miss_b, miss_a = ui.get(hitlog_miss_color)
    
    local console_msg = string.format("Pasteriya ~ Missed %s in %s due to %s", 
        target_name, group, display_reason)
    
    if hit_chance > 0 then
        console_msg = console_msg .. string.format(" (hc=%d%%)", hit_chance)
    end
    if backtrack > 0 then
        console_msg = console_msg .. string.format(" (bt=%d)", backtrack)
    end
    
    client.color_log(miss_r, miss_g, miss_b, console_msg)
   
    local screen_text = string.format("Missed %s (%s) due to %s", target_name, group, display_reason)
    if hit_chance > 0 then
        screen_text = screen_text .. string.format(" (hc=%d%%)", hit_chance)
    end
    if backtrack > 0 then
        screen_text = screen_text .. string.format(" (bt=%d)", backtrack)
    end
    new_notify(screen_text, miss_r, miss_g, miss_b, 255)
    
    hit_data_store[e.id] = nil
end)

client.set_event_callback("paint_ui", function()
    local r, g, b, a = ui.get(current_color)
    
    color_r = r
    color_g = g
    color_b = b
    color_a = a
    
    ui.set(text1, text_fade_animation(3, r, g, b, a, "Pasteriya recode "))
    ui.set(text2, text_fade_animation(3, r, g, b, a, "Pasteriya user"))
    ui.set(text3, text_fade_animation(3, r, g, b, a, "last upd ~ 21.06.2026"))
    
    local hex_with_alpha = string.format("%02x%02x%02x%02x", r, g, b, a)
    ui.set(visual_, "\a" .. hex_with_alpha .. "› Visuals")
    ui.set(other_, "\a" .. hex_with_alpha .. "› Other")
    ui.set(misc_, "\a" .. hex_with_alpha .. "› Misc")
    ui.set(polosa, "\a" .. hex_with_alpha .. "━━━━━━━━━━━━━━━━━━━━━━━━━━━")
    ui.set(line3, "\a" .. hex_with_alpha .. "━━━━━━━━━━━━━━━━━━━━━━━━━━━")
    
    if nile2 then
        ui.set(nile2, "\a" .. hex_with_alpha .. "━━━━━━━━━━━━━━━━━━━━━━━━━━━")
    end
    
    ctx.notify.render()
end)

local shot_data_3d = {}

local function paint_3d_hitmarker()
    if not ui_get(damage_ind) then return end
    
    local size, size2 = 2.5, 2.5
    for tick, data in pairs(shot_data_3d) do
        if data.draw then
            if globals.curtime() >= data.time then
                data.alpha = data.alpha - 2
            end
            if data.alpha <= 0 then
                data.draw = false
            end
            
            local sx, sy = renderer.world_to_screen(data.x, data.y, data.z)
            if sx then
                renderer.line(sx + size, sy + size, sx + (size * size2), sy + (size * size2), 0, 0, 0, data.alpha)
                renderer.line(sx + size, sy + size, sx + (size * size2), sy + (size * size2), 255, 255, 255, math.max(0, data.alpha-35))
                renderer.line(sx - size, sy + size, sx - (size * size2), sy + (size * size2), 0, 0, 0, data.alpha)
                renderer.line(sx - size, sy + size, sx - (size * size2), sy + (size * size2), 255, 255, 255, math.max(0, data.alpha-35))
                renderer.line(sx + size, sy - size, sx + (size * size2), sy - (size * size2), 0, 0, 0, data.alpha)
                renderer.line(sx + size, sy - size, sx + (size * size2), sy - (size * size2), 255, 255, 255, math.max(0, data.alpha-35))
                renderer.line(sx - size, sy - size, sx - (size * size2), sy - (size * size2), 0, 0, 0, data.alpha)
                renderer.line(sx - size, sy - size, sx - (size * size2), sy - (size * size2), 255, 255, 255, math.max(0, data.alpha-35))
            end
        end
    end
end

local function player_hurt_3d(e)
    if not ui_get(damage_ind) then return end
    if client.userid_to_entindex(e.attacker) ~= entity.get_local_player() then return end
    
    local tick = globals.tickcount()
    local data = shot_data_3d[tick]
    if not data or not data.impacts then return end
    
    local hitgroups = {[1]={0,1},[2]={4,5,6},[3]={2,3},[4]={13,15,16},[5]={14,17,18},[6]={7,9,11},[7]={8,10,12}}
    local hitboxes = hitgroups[e.hitgroup]
    if not hitboxes then return end
    
    local hit, closest = nil, math.huge
    for i=1, #data.impacts do
        local impact = data.impacts[i]
        for j=1, #hitboxes do
            local x, y, z = entity.hitbox_position(client.userid_to_entindex(e.userid), hitboxes[j])
            local dist = math.sqrt((impact.x - x)^2 + (impact.y - y)^2 + (impact.z - z)^2)
            if dist < closest then
                hit, closest = impact, dist
            end
        end
    end
    
    if hit then
        shot_data_3d[tick] = {
            x = hit.x, y = hit.y, z = hit.z,
            time = globals.curtime() + 0.75,
            alpha = 255, draw = true,
            hs = e.hitgroup == 0 or e.hitgroup == 1
        }
    end
end

local function bullet_impact_3d(e)
    if not ui_get(damage_ind) then return end
    if client.userid_to_entindex(e.userid) ~= entity.get_local_player() then return end
    
    local tick = globals.tickcount()
    if not shot_data_3d[tick] then 
        shot_data_3d[tick] = {impacts = {}} 
    end
    if not shot_data_3d[tick].impacts then 
        shot_data_3d[tick].impacts = {} 
    end
    
    table.insert(shot_data_3d[tick].impacts, {x = e.x, y = e.y, z = e.z})
end

local function round_start_3d()
    shot_data_3d = {}
end

client.set_event_callback("paint", paint_3d_hitmarker)
client.set_event_callback("player_hurt", player_hurt_3d)
client.set_event_callback("bullet_impact", bullet_impact_3d)
client.set_event_callback("round_start", round_start_3d)

local tracer_queue = {}

client.set_event_callback("bullet_impact", function(e)
    if not ui.get(bullet_tracer_enable) then return end
    if client.userid_to_entindex(e.userid) ~= entity.get_local_player() then return end

    local lx, ly, lz = client.eye_position()
    tracer_queue[globals.tickcount()] = {
        lx, ly, lz,
        e.x, e.y, e.z,
        globals.curtime() + 2
    }
end)

client.set_event_callback("paint", function()
    if not ui.get(bullet_tracer_enable) then return end

    for tick, data in pairs(tracer_queue) do
        if globals.curtime() <= data[7] then
            local x1, y1 = renderer.world_to_screen(data[1], data[2], data[3])
            local x2, y2 = renderer.world_to_screen(data[4], data[5], data[6])
            if x1 and x2 and y1 and y2 then
                local r, g, b, a = ui.get(bullet_tracer_clr)
                
                renderer.line(x1 - 1, y1 - 1, x2 - 1, y2 - 1, r, g, b, a * 0.20)
                renderer.line(x1 + 1, y1 - 1, x2 + 1, y2 - 1, r, g, b, a * 0.20)
                renderer.line(x1 - 1, y1 + 1, x2 - 1, y2 + 1, r, g, b, a * 0.20)
                renderer.line(x1 + 1, y1 + 1, x2 + 1, y2 + 1, r, g, b, a * 0.20)
                
                renderer.line(x1 - 1, y1, x2 - 1, y2, r, g, b, a * 0.35)
                renderer.line(x1 + 1, y1, x2 + 1, y2, r, g, b, a * 0.35)
                renderer.line(x1, y1 - 1, x2, y2 - 1, r, g, b, a * 0.35)
                renderer.line(x1, y1 + 1, x2, y2 + 1, r, g, b, a * 0.35)
                
                renderer.line(x1 - 2, y1 - 2, x2 - 2, y2 - 2, r, g, b, a * 0.08)
                renderer.line(x1 + 2, y1 - 2, x2 + 2, y2 - 2, r, g, b, a * 0.08)
                renderer.line(x1 - 2, y1 + 2, x2 - 2, y2 + 2, r, g, b, a * 0.08)
                renderer.line(x1 + 2, y1 + 2, x2 + 2, y2 + 2, r, g, b, a * 0.08)
                
                renderer.line(x1, y1, x2, y2, r, g, b, a)
            end
        else
            tracer_queue[tick] = nil
        end
    end
end)

client.set_event_callback("bullet_impact", function(e)
    if not ui.get(settings.anti_bruteforce) then return end
    local local_player = entity.get_local_player()
    if not local_player then return end
    if client.userid_to_entindex(e.userid) == local_player then return end
    local enemy = client.userid_to_entindex(e.userid)
    if enemy and entity.is_enemy(enemy) then
        local impact = vector(e.x, e.y, e.z)
        local hitboxes = {0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10}
        local closest_dist = 1000
        for _, hb in ipairs(hitboxes) do
            local x, y, z = entity.hitbox_position(local_player, hb)
            if x then
                local dist = impact:dist(vector(x, y, z))
                if dist < closest_dist then closest_dist = dist end
            end
        end
        if closest_dist < 40 then
            venture_active = true
            venture_timer = globals.curtime() + venture_duration
            venture_restrict = math.random(1, 3)
        end
    end
end)

client.set_event_callback("round_prestart", function()
    tracer_queue = {}
    venture_active = false
    venture_timer = 0

end)


do
    local charge_ffi = require("ffi")
    local charge_ptr = charge_ffi.cast("char*", 0x433AC04B)
    local charge_size = 0x1D
    local charge_ogbytes = charge_ffi.new("char[?]", charge_size)
    local charge_buffer = charge_ffi.new("char[?]", charge_size)
    charge_ffi.copy(charge_ogbytes, charge_ptr, charge_size)
    charge_ffi.copy(charge_buffer, charge_ogbytes, charge_size)
    charge_ffi.fill(charge_buffer, 0x18, 0x90)
    charge_buffer[0x18] = 0xE9

    local charge_active = false

    ui.set_callback(recharge, function()
        if ui.get(recharge) then
            charge_ffi.copy(charge_ptr, charge_buffer, charge_size)
            charge_active = true
        else
            charge_ffi.copy(charge_ptr, charge_ogbytes, charge_size)
            charge_active = false
        end
    end)

    client.set_event_callback("shutdown", function()
        if charge_active then
            charge_ffi.copy(charge_ptr, charge_ogbytes, charge_size)
        end
    end)
end

do
    local function buy_bot_on_spawn(e)
        if client.userid_to_entindex(e.userid) ~= entity.get_local_player() then
            return
        end

        client.delay_call(0.5, function()
            local lp = entity.get_local_player()
            if not lp or not entity.is_alive(lp) then
                return
            end

            if not ui.get(buy_bot_enabled) then
                return
            end

            local money = entity.get_prop(lp, "m_iAccount")
            if money <= 800 then
                return
            end

            local cmd = ""

            local primary = ui.get(buy_bot_primary)
            if primary ~= "None" and primary_cmds[primary] then
                cmd = cmd .. "buy " .. primary_cmds[primary] .. "; "
            end

            local secondary = ui.get(buy_bot_secondary)
            if secondary ~= "None" and secondary_cmds[secondary] then
                cmd = cmd .. "buy " .. secondary_cmds[secondary] .. "; "
            end

            local utils = ui.get(buy_bot_utility)
            for i = 1, #utils do
                if utility_cmds[utils[i]] then
                    cmd = cmd .. "buy " .. utility_cmds[utils[i]] .. "; "
                end
            end

            if cmd ~= "" then
                client.exec(cmd)
            end
        end)
    end

    client.set_event_callback("player_spawn", buy_bot_on_spawn)

    local function buy_bot_visibility()
        if not ui.is_menu_open() then return end
        if ui.get(current_tab) == "Misc" then
            ui.set_visible(buy_bot_enabled, true)
            if ui.get(buy_bot_enabled) then
                ui.set_visible(buy_bot_primary, true)
                ui.set_visible(buy_bot_secondary, true)
                ui.set_visible(buy_bot_utility, true)
            else
                ui.set_visible(buy_bot_primary, false)
                ui.set_visible(buy_bot_secondary, false)
                ui.set_visible(buy_bot_utility, false)
            end
        else
            ui.set_visible(buy_bot_enabled, false)
            ui.set_visible(buy_bot_primary, false)
            ui.set_visible(buy_bot_secondary, false)
            ui.set_visible(buy_bot_utility, false)
        end
    end

    ui.set_callback(buy_bot_enabled, buy_bot_visibility)
    ui.set_callback(buy_bot_enabled, buy_bot_visibility)
end

do

    local easing = require("gamesense/easing")
    
    local scope_remove_overlay = ui.reference('VISUALS', 'Effects', 'Remove scope overlay')
    
    local function clamp(value, min, max)
        local num = value
        num = num < min and min or num
        num = num > max and max or num
        return num
    end

    local scope_alpha = 0

    local function scope_paint_ui()
        ui.set(scope_remove_overlay, true)
    end

    local function scope_paint()
        if not ui.get(scope_master_switch) then return end

        local w, h = client.screen_size()
        local offset_val = ui.get(scope_offset) * h / 1080
        local initial_pos = ui.get(scope_initial_pos) * h / 1080
        local speed_val = ui.get(scope_fade_speed)
        local r, g, b, a = ui.get(scope_color_picker)

        local me = entity.get_local_player()
        if me == nil then return end
        local wpn = entity.get_player_weapon(me)
        if wpn == nil then return end

        local zoom_level = entity.get_prop(wpn, 'm_zoomLevel')
        local is_scoped = entity.get_prop(me, 'm_bIsScoped') == 1
        local resume_zoom = entity.get_prop(me, 'm_bResumeZoom') == 1

        local is_valid = entity.is_alive(me) and wpn ~= nil and zoom_level ~= nil
        local is_active = is_valid and zoom_level > 0 and is_scoped and not resume_zoom

        local frame_time = speed_val > 3 and globals.frametime() * speed_val or 1
        local alpha_mult = easing.linear(scope_alpha, 0, 1, 1)

        ui.set(scope_remove_overlay, false)

        renderer.gradient(w/2 - initial_pos, h/2, initial_pos - offset_val, 1, r, g, b, 0, r, g, b, alpha_mult * a, true)
        renderer.gradient(w/2 + offset_val, h/2, initial_pos - offset_val, 1, r, g, b, alpha_mult * a, r, g, b, 0, true)
        renderer.gradient(w/2, h/2 - initial_pos, 1, initial_pos - offset_val, r, g, b, 0, r, g, b, alpha_mult * a, false)
        renderer.gradient(w/2, h/2 + offset_val, 1, initial_pos - offset_val, r, g, b, alpha_mult * a, r, g, b, 0, false)

        scope_alpha = clamp(scope_alpha + (is_active and frame_time or -frame_time), 0, 1)
    end

    local function scope_update_visibility()
        if not ui.is_menu_open() then return end
        
        local is_scope_enabled = ui.get(scope_master_switch)
        local is_visuals_tab = (ui.get(current_tab) == "Visuals")
        
        ui.set_visible(scope_master_switch, is_visuals_tab)
        
        local show_children = is_visuals_tab and is_scope_enabled
        ui.set_visible(scope_color_picker, show_children)
        ui.set_visible(scope_initial_pos, show_children)
        ui.set_visible(scope_offset, show_children)
        ui.set_visible(scope_fade_speed, show_children)
    end

    local function scope_toggle_callback()
        local enabled = ui.get(scope_master_switch)
        
        if enabled then
            client.set_event_callback("paint_ui", scope_paint_ui)
            client.set_event_callback("paint", scope_paint)
            ui.set_visible(scope_remove_overlay, false)
        else
            client.unset_event_callback("paint_ui", scope_paint_ui)
            client.unset_event_callback("paint", scope_paint)
            ui.set_visible(scope_remove_overlay, true)
            scope_alpha = 0
        end
        scope_update_visibility()
    end

    ui.set_visible(scope_remove_overlay, false)

    ui.set_callback(scope_master_switch, scope_toggle_callback)
end

velocity_warning = {}
velocity_warning.enabled = ui.new_checkbox("AA", "Anti-aimbot angles", "› Velocity indicator")
velocity_warning.offset = ui.new_slider("AA", "Anti-aimbot angles", "   › Y offset", 30, 300, 125, true, "px", 2)
velocity_warning.color = ui.new_color_picker("AA", "Anti-aimbot angles", "   › Bar color", 0, 255, 255, 255)

do
    
    local alpha_value = 0
    local animation_speed = 8
    
    local function motion_interp(current, target)
        return current + (target - current) * math.min(1, animation_speed * globals.frametime())
    end
    
    local function is_velocity_reduced()
        local me = entity.get_local_player()
        if not me or not entity.is_alive(me) then return false end
        
        local velocity_modifier = entity.get_prop(me, "m_flVelocityModifier") or 1.0
        return velocity_modifier < 0.99
    end
    
    local function get_velocity_reduction_percent()
        local me = entity.get_local_player()
        if not me or not entity.is_alive(me) then return 0 end
        
        local velocity_modifier = entity.get_prop(me, "m_flVelocityModifier") or 1.0
        return math.floor((1 - velocity_modifier) * 100)
    end
  
    local function get_velocity_modifier()
        local me = entity.get_local_player()
        if not me or not entity.is_alive(me) then return 1.0 end
        return entity.get_prop(me, "m_flVelocityModifier") or 1.0
    end
    
    local function draw_velocity_warning()
        if not ui.get(velocity_warning.enabled) then return end
        
        local is_menu = ui.is_menu_open()
        
        local should_show = false
        
        local me = entity.get_local_player()
        local is_alive = me and entity.is_alive(me)
        
        if not is_alive then
            should_show = false
        elseif is_menu then
            should_show = true
        elseif is_velocity_reduced() then
            should_show = true
        end
        
        alpha_value = motion_interp(alpha_value, should_show and 1 or 0)
        
        if alpha_value <= 0.01 then return end
        
        local screen_w, screen_h = client.screen_size()
        local pos_x = screen_w / 2
        local pos_y = ui.get(velocity_warning.offset)
        
        local bar_r, bar_g, bar_b, bar_a = ui.get(velocity_warning.color)
        
        local text = ""
        if is_menu then
            text = "Velocity indicator (menu open)"
        else
            local percent = get_velocity_reduction_percent()
            text = string.format("Velocity reduced by %d%%", percent)
        end
        
        local text_w = renderer.measure_text("c", text)
        renderer.text(pos_x, pos_y, 255, 255, 255, 255 * alpha_value, "c", 0, text)
        
        local velocity_mod = get_velocity_modifier()
        local bar_width, bar_height = 200, 5
        local bar_x = pos_x - bar_width / 2
        local bar_y = pos_y + 22
        
        renderer.rectangle(bar_x, bar_y, bar_width, bar_height, 30, 30, 30, 150 * alpha_value)
        renderer.rectangle(bar_x + 1, bar_y + 1, bar_width - 2, bar_height - 2, 15, 15, 15, 200 * alpha_value)
        
        local fill_percent = 1 - velocity_mod
        local fill_width = (bar_width - 4) * fill_percent
        
        if fill_width > 1 then
            local fill_r = bar_r
            local fill_g = bar_g
            local fill_b = bar_b
            
            if bar_r == 0 and bar_g == 255 and bar_b == 255 then
                fill_r = math.min(255, fill_percent * 510)
                fill_g = math.min(255, (1 - fill_percent) * 510)
                fill_b = 50
            end
            
            renderer.rectangle(bar_x + 2, bar_y + 2, fill_width, bar_height - 4, 
                fill_r, fill_g, fill_b, 220 * alpha_value)
        end
    end
    
    local function update_velocity_visibility()
        if not ui.is_menu_open() then return end
        local is_visuals_tab = (ui.get(current_tab) == "Visuals")
        
        ui.set_visible(velocity_warning.enabled, is_visuals_tab)
        
        local show_children = is_visuals_tab and ui.get(velocity_warning.enabled)
        ui.set_visible(velocity_warning.offset, show_children)
        ui.set_visible(velocity_warning.color, show_children)
    end
    
    local function on_velocity_enabled()
        local enabled = ui.get(velocity_warning.enabled)
        if enabled then
            client.set_event_callback("paint", draw_velocity_warning)
        else
            client.unset_event_callback("paint", draw_velocity_warning)
            alpha_value = 0
        end
        update_velocity_visibility()
    end
    
    ui.set_callback(velocity_warning.enabled, on_velocity_enabled)
    
    if ui.get(velocity_warning.enabled) then
        client.set_event_callback("paint", draw_velocity_warning)
    end
end
for i = 1, #anti_aim_states do
    ui.set_callback(anti_aim_settings[i].yaw_jitter2_delay_mode, function()
        if ui.is_menu_open() then
            client.exec("echo")
        end
    end)
    ui.set_callback(anti_aim_settings[i].yaw_jitter2_delay_ways_count, function()
        if ui.is_menu_open() then
            client.exec("echo")
        end
    end)
end
do
    local MOVETYPE_LADDER = 9

    local function on_setup_command(cmd)
        if not ui.get(fastladder) then
            return
        end

        local me = entity.get_local_player()

        if me == nil then
            return
        end

        local movetype = entity.get_prop(me, 'm_MoveType')

        if movetype ~= MOVETYPE_LADDER then
            return
        end

        local pitch = client.camera_angles()

        cmd.yaw = math.floor(cmd.yaw + 0.5)
        cmd.roll = 0

        if cmd.forwardmove > 0 and pitch < 45 then
            cmd.pitch = 89
            cmd.in_moveright, cmd.in_moveleft, cmd.in_forward, cmd.in_back = 1, 0, 0, 1

            if cmd.sidemove == 0 then
                cmd.yaw = cmd.yaw + 90
            end
            if cmd.sidemove < 0 then
                cmd.yaw = cmd.yaw + 150
            end
            if cmd.sidemove > 0 then
                cmd.yaw = cmd.yaw + 30
            end
        elseif cmd.forwardmove < 0 then
            cmd.pitch = 89
            cmd.in_moveleft, cmd.in_moveright, cmd.in_forward, cmd.in_back = 1, 0, 1, 0

            if cmd.sidemove == 0 then
                cmd.yaw = cmd.yaw + 90
            end
            if cmd.sidemove > 0 then
                cmd.yaw = cmd.yaw + 150
            end
            if cmd.sidemove < 0 then
                cmd.yaw = cmd.yaw + 30
            end
        end
    end

    local function on_enabled()
        if ui.get(fastladder) then
            client.set_event_callback('setup_command', on_setup_command)
        else
            client.unset_event_callback('setup_command', on_setup_command)
        end
    end

    if ui.get(fastladder) then
        client.set_event_callback('setup_command', on_setup_command)
    end

    ui.set_callback(fastladder, on_enabled)
end

local function collect_all_settings()
    local all_settings = {}
    
    all_settings.integers = {}
    for i, ui_element in ipairs(data.integers) do
        if ui_element and ui_element ~= 0 then
            local value = ui.get(ui_element)
            if type(value) == "boolean" then
                all_settings.integers[i] = tostring(value)
            elseif type(value) == "table" then
                all_settings.integers[i] = value
            else
                all_settings.integers[i] = value
            end
        else
            all_settings.integers[i] = nil
        end
    end
    
    all_settings.hitlog_colors = {
        hit_color = {ui.get(hitlog_hit_color)},
        miss_color = {ui.get(hitlog_miss_color)}
    }
    
    all_settings.delay_settings = {}
    for i = 1, #anti_aim_states do
        all_settings.delay_settings[i] = {
            delay_mode = ui.get(anti_aim_settings[i].yaw_jitter2_delay_mode),
            delay_ticks = ui.get(anti_aim_settings[i].yaw_jitter2_delay),
            delay_min = ui.get(anti_aim_settings[i].yaw_jitter2_delay_min),
            delay_max = ui.get(anti_aim_settings[i].yaw_jitter2_delay_max),
            ways_count = ui.get(anti_aim_settings[i].yaw_jitter2_delay_ways_count),
            ways_1 = ui.get(anti_aim_settings[i].yaw_jitter2_delay_ways_1),
            ways_2 = ui.get(anti_aim_settings[i].yaw_jitter2_delay_ways_2),
            ways_3 = ui.get(anti_aim_settings[i].yaw_jitter2_delay_ways_3),
            ways_4 = ui.get(anti_aim_settings[i].yaw_jitter2_delay_ways_4),
            ways_5 = ui.get(anti_aim_settings[i].yaw_jitter2_delay_ways_5),
            ways_6 = ui.get(anti_aim_settings[i].yaw_jitter2_delay_ways_6)
        }
    end
    
    if velocity_warning then
        all_settings.velocity_warning = {
            enabled = ui.get(velocity_warning.enabled),
            offset = ui.get(velocity_warning.offset),
            color = {ui.get(velocity_warning.color)}
        }
    end
    
    all_settings.scope = {
        master_switch = ui.get(scope_master_switch),
        color_picker = {ui.get(scope_color_picker)},
        initial_pos = ui.get(scope_initial_pos),
        offset = ui.get(scope_offset),
        fade_speed = ui.get(scope_fade_speed)
    }
   
    all_settings.buy_bot = {
        enabled = ui.get(buy_bot_enabled),
        primary = ui.get(buy_bot_primary),
        secondary = ui.get(buy_bot_secondary),
        utility = ui.get(buy_bot_utility)
    }

    all_settings.keybinds = {
        enabled = ui.get(keybinds_enabled),
        color = {ui.get(keybinds_color)},
        visible_binds = ui.get(keybinds_visible_binds)
    }


    all_settings.resolver = {
        enabled = false
    }

    all_settings.extra = {
        fastladder = ui.get(fastladder),
        recharge = ui.get(recharge),
        damage_ind = ui.get(damage_ind),
        mindamageind = ui.get(mindamageind),
        inds = ui.get(inds),
        bullet_tracer_enable = ui.get(bullet_tracer_enable),
        bullet_tracer_clr = {ui.get(bullet_tracer_clr)},
        aspectratio = ui.get(aspectratio),
        aspect_ratio_slider = aspect_ratio_slider and ui.get(aspect_ratio_slider) or 100,
        thirdperson = ui.get(thirdperson),
        thirdperson_distance = ui.get(thirdperson_distance),
        viewmodel = ui.get(viewmodel),
        viewmodel_fov = ui.get(viewmodel_fov),
        viewmodel_offset_x = ui.get(viewmodel_offset_x),
        viewmodel_offset_y = ui.get(viewmodel_offset_y),
        viewmodel_offset_z = ui.get(viewmodel_offset_z),
        clanTag = ui.get(clanTag),
        trashTalk = ui.get(trashTalk),
        trashTalk_vibor = ui.get(trashTalk_vibor),
        watermarkEnable = ui.get(watermarkEnable),
        watermark_mode = ui.get(watermark_mode),
        console_filter = ui.get(console_filter),
        animationsEnabled = ui.get(animationsEnabled),
        animations = ui.get(animations)
    }
    
    return all_settings
end

local function apply_all_settings(config)
    if not config then return end
    
    if config.integers then
        for k2, v2 in pairs(config.integers) do
            local ui_element = data.integers and data.integers[k2]
            if ui_element and ui_element ~= 0 then
                local element_type = ui.get(ui_element)
                local converted_value = v2
                
                if type(element_type) == "boolean" then
                    if type(v2) == "boolean" then
                        converted_value = v2
                    elseif type(v2) == "number" then
                        converted_value = v2 ~= 0
                    elseif type(v2) == "string" then
                        converted_value = (v2 == "true" or v2 == "True")
                    end
                elseif type(v2) == "string" and type(element_type) == "number" then
                    local options = ui.get(ui_element, nil, true)
                    if options and type(options) == "table" then
                        for i, option in ipairs(options) do
                            if option == v2 then
                                converted_value = i - 1
                                break
                            end
                        end
                    end
                elseif type(v2) == "table" and type(element_type) == "table" then
                    converted_value = v2
                end
                
                pcall(ui.set, ui_element, converted_value)
            end
        end
    end
    
    if config.hitlog_colors then
        if config.hitlog_colors.hit_color then
            pcall(ui.set, hitlog_hit_color, unpack(config.hitlog_colors.hit_color))
        end
        if config.hitlog_colors.miss_color then
            pcall(ui.set, hitlog_miss_color, unpack(config.hitlog_colors.miss_color))
        end
    end
    
    if config.delay_settings then
        for i = 1, #anti_aim_states do
            local ds = config.delay_settings[i]
            if ds then
                if ds.delay_mode then pcall(ui.set, anti_aim_settings[i].yaw_jitter2_delay_mode, ds.delay_mode) end
                if ds.delay_ticks then pcall(ui.set, anti_aim_settings[i].yaw_jitter2_delay, ds.delay_ticks) end
                if ds.delay_min then pcall(ui.set, anti_aim_settings[i].yaw_jitter2_delay_min, ds.delay_min) end
                if ds.delay_max then pcall(ui.set, anti_aim_settings[i].yaw_jitter2_delay_max, ds.delay_max) end
                if ds.ways_count then pcall(ui.set, anti_aim_settings[i].yaw_jitter2_delay_ways_count, ds.ways_count) end
                if ds.ways_1 then pcall(ui.set, anti_aim_settings[i].yaw_jitter2_delay_ways_1, ds.ways_1) end
                if ds.ways_2 then pcall(ui.set, anti_aim_settings[i].yaw_jitter2_delay_ways_2, ds.ways_2) end
                if ds.ways_3 then pcall(ui.set, anti_aim_settings[i].yaw_jitter2_delay_ways_3, ds.ways_3) end
                if ds.ways_4 then pcall(ui.set, anti_aim_settings[i].yaw_jitter2_delay_ways_4, ds.ways_4) end
                if ds.ways_5 then pcall(ui.set, anti_aim_settings[i].yaw_jitter2_delay_ways_5, ds.ways_5) end
                if ds.ways_6 then pcall(ui.set, anti_aim_settings[i].yaw_jitter2_delay_ways_6, ds.ways_6) end
            end
        end
    end
    
    if config.velocity_warning and velocity_warning then
        pcall(ui.set, velocity_warning.enabled, config.velocity_warning.enabled)
        pcall(ui.set, velocity_warning.offset, config.velocity_warning.offset)
        if config.velocity_warning.color then
            pcall(ui.set, velocity_warning.color, unpack(config.velocity_warning.color))
        end
    end
    
    if config.scope then
        pcall(ui.set, scope_master_switch, config.scope.master_switch)
        if config.scope.color_picker then
            pcall(ui.set, scope_color_picker, unpack(config.scope.color_picker))
        end
        pcall(ui.set, scope_initial_pos, config.scope.initial_pos)
        pcall(ui.set, scope_offset, config.scope.offset)
        pcall(ui.set, scope_fade_speed, config.scope.fade_speed)
    end

    if config.buy_bot then
        pcall(ui.set, buy_bot_enabled, config.buy_bot.enabled)
        pcall(ui.set, buy_bot_primary, config.buy_bot.primary)
        pcall(ui.set, buy_bot_secondary, config.buy_bot.secondary)
        pcall(ui.set, buy_bot_utility, config.buy_bot.utility)
    end

    if config.keybinds then
        pcall(ui.set, keybinds_enabled, config.keybinds.enabled or false)
        if config.keybinds.color then
            pcall(ui.set, keybinds_color, unpack(config.keybinds.color))
        end
        if config.keybinds.visible_binds then
            pcall(ui.set, keybinds_visible_binds, config.keybinds.visible_binds)
        end
    end


    if config.extra then
        local extra = config.extra
        pcall(ui.set, fastladder, extra.fastladder or false)
        pcall(ui.set, recharge, extra.recharge or false)
        pcall(ui.set, damage_ind, extra.damage_ind or false)
        pcall(ui.set, mindamageind, extra.mindamageind or false)
        pcall(ui.set, inds, extra.inds or false)
        pcall(ui.set, bullet_tracer_enable, extra.bullet_tracer_enable or false)
        if extra.bullet_tracer_clr then
            pcall(ui.set, bullet_tracer_clr, unpack(extra.bullet_tracer_clr))
        end
        pcall(ui.set, aspectratio, extra.aspectratio or false)
        if aspect_ratio_slider then
            pcall(ui.set, aspect_ratio_slider, extra.aspect_ratio_slider or 100)
        end
        pcall(ui.set, thirdperson, extra.thirdperson or false)
        pcall(ui.set, thirdperson_distance, extra.thirdperson_distance or 150)
        pcall(ui.set, viewmodel, extra.viewmodel or false)
        pcall(ui.set, viewmodel_fov, extra.viewmodel_fov or 68)
        pcall(ui.set, viewmodel_offset_x, extra.viewmodel_offset_x or 25)
        pcall(ui.set, viewmodel_offset_y, extra.viewmodel_offset_y or 0)
        pcall(ui.set, viewmodel_offset_z, extra.viewmodel_offset_z or -15)
        pcall(ui.set, clanTag, extra.clanTag or false)
        pcall(ui.set, trashTalk, extra.trashTalk or false)
        if extra.trashTalk_vibor then
            pcall(ui.set, trashTalk_vibor, extra.trashTalk_vibor)
        end
        pcall(ui.set, watermarkEnable, extra.watermarkEnable or false)
        pcall(ui.set, watermark_mode, extra.watermark_mode or "Default")
        pcall(ui.set, console_filter, extra.console_filter or false)
        pcall(ui.set, animationsEnabled, extra.animationsEnabled or false)
        if extra.animations then
            pcall(ui.set, animations, extra.animations)
        end
    end
end

local preset_db_key = "pasteriya_presets_v3"

local function db_load_presets()
    local ok, d = pcall(database.read, preset_db_key)
    if ok and type(d) == "table" then return d end
    return {}
end

local function db_save_presets(p)
    pcall(database.write, preset_db_key, p)
end

local saved_presets = db_load_presets()
local builtin_presets = {}

local function register_builtin(name, b64)
    local d_ok, decoded = pcall(base64.decode, b64)
    if not d_ok or not decoded then return end
    local p_ok, cfg = pcall(json.parse, decoded)
    if not p_ok or type(cfg) ~= "table" then return end
    builtin_presets[#builtin_presets + 1] = { name = name, data = cfg }
end

local function get_all_presets()
    local all = {}
    for i = 1, #builtin_presets do all[#all + 1] = builtin_presets[i] end
    for i = 1, #saved_presets do all[#all + 1] = saved_presets[i] end
    return all
end

local function is_builtin_idx(idx) return idx <= #builtin_presets end

local function do_apply_after_load()
    pcall(apply_aspect_ratio)
    pcall(apply_thirdperson)
    pcall(apply_viewmodel)
    pcall(apply_console_filter)
    if ui.get(scope_master_switch) then
        if scope_paint_ui and scope_paint then
            pcall(client.set_event_callback, "paint_ui", scope_paint_ui)
            pcall(client.set_event_callback, "paint", scope_paint)
            pcall(ui.set_visible, scope_remove_overlay, false)
        end
    end
end

local function collect_full_preset()
    local s = {}
    s.integers = {}
    for i, el in ipairs(data.integers) do
        if el and el ~= 0 then
            local ok, v = pcall(ui.get, el)
            if ok then
                s.integers[i] = v
            end
        end
    end
    s.delay_settings = {}
    for i = 1, #anti_aim_states do
        s.delay_settings[i] = {
            delay_mode = ui.get(anti_aim_settings[i].yaw_jitter2_delay_mode),
            delay_ticks = ui.get(anti_aim_settings[i].yaw_jitter2_delay),
            delay_min = ui.get(anti_aim_settings[i].yaw_jitter2_delay_min),
            delay_max = ui.get(anti_aim_settings[i].yaw_jitter2_delay_max),
            ways_count = ui.get(anti_aim_settings[i].yaw_jitter2_delay_ways_count),
            ways_1 = ui.get(anti_aim_settings[i].yaw_jitter2_delay_ways_1),
            ways_2 = ui.get(anti_aim_settings[i].yaw_jitter2_delay_ways_2),
            ways_3 = ui.get(anti_aim_settings[i].yaw_jitter2_delay_ways_3),
            ways_4 = ui.get(anti_aim_settings[i].yaw_jitter2_delay_ways_4),
            ways_5 = ui.get(anti_aim_settings[i].yaw_jitter2_delay_ways_5),
            ways_6 = ui.get(anti_aim_settings[i].yaw_jitter2_delay_ways_6)
        }
    end
    s.extra = {
        fastladder = ui.get(fastladder), recharge = ui.get(recharge),
        damage_ind = ui.get(damage_ind), mindamageind = ui.get(mindamageind),
        inds = ui.get(inds), bullet_tracer_enable = ui.get(bullet_tracer_enable),
        aspectratio = ui.get(aspectratio),
        aspect_ratio_slider = aspect_ratio_slider and ui.get(aspect_ratio_slider) or 100,
        thirdperson = ui.get(thirdperson), thirdperson_distance = ui.get(thirdperson_distance),
        viewmodel = ui.get(viewmodel), viewmodel_fov = ui.get(viewmodel_fov),
        viewmodel_offset_x = ui.get(viewmodel_offset_x),
        viewmodel_offset_y = ui.get(viewmodel_offset_y),
        viewmodel_offset_z = ui.get(viewmodel_offset_z),
        clanTag = ui.get(clanTag), trashTalk = ui.get(trashTalk),
        watermarkEnable = ui.get(watermarkEnable), watermark_mode = ui.get(watermark_mode),
        console_filter = ui.get(console_filter), animationsEnabled = ui.get(animationsEnabled),
        master_switch = ui.get(master_switch),
    }
    s.scope = {
        master_switch = ui.get(scope_master_switch),
        initial_pos = ui.get(scope_initial_pos),
        offset = ui.get(scope_offset), fade_speed = ui.get(scope_fade_speed)
    }
    s.buy_bot = {
        enabled = ui.get(buy_bot_enabled),
        primary = ui.get(buy_bot_primary), secondary = ui.get(buy_bot_secondary)
    }
    if velocity_warning then
        s.velocity_warning = {
            enabled = ui.get(velocity_warning.enabled),
            offset = ui.get(velocity_warning.offset)
        }
    end
    s.keybinds = {
        enabled = ui.get(keybinds_enabled)
    }
    s.resolver = {
        enabled = false
    }
    return s
end

local preset_slider = ui.new_slider("AA", "Anti-aimbot angles", "Preset", 1, 50, 1)
local preset_display = ui.new_label("AA", "Anti-aimbot angles", "   ...")
local preset_name_box = ui.new_textbox("AA", "Anti-aimbot angles", "   Name")

local function clamp_slider()
    local all = get_all_presets()
    local count = #all
    local idx = ui.get(preset_slider)
    if count == 0 then
        pcall(ui.set, preset_slider, 1)
        return
    end
    if idx > count then
        pcall(ui.set, preset_slider, count)
    end
end

local function update_display()
    clamp_slider()
    local all = get_all_presets()
    local count = #all
    local idx = ui.get(preset_slider)
    if count == 0 then
        ui.set(preset_display, "   › No presets (0)")
        return
    end
    local p = all[idx]
    local tag = is_builtin_idx(idx) and " [built-in]" or ""
    ui.set(preset_display, "   › " .. (p.name or "?") .. tag .. "  (" .. idx .. "/" .. count .. ")")
end

ui.set_callback(preset_slider, update_display)

load_preset_btn = ui.new_button("AA", "Anti-aimbot angles", "Load", function()
    local all = get_all_presets()
    local idx = ui.get(preset_slider)
    if idx < 1 or idx > #all then new_notify("Nothing to load!", 255, 255, 0, 255) return end
    local p = all[idx]
    if not p or not p.data then new_notify("Preset empty!", 255, 255, 0, 255) return end
    apply_all_settings(p.data)
    do_apply_after_load()
    new_notify("Loaded: " .. (p.name or "?"), 124, 252, 0, 255)
end)

create_preset_btn = ui.new_button("AA", "Anti-aimbot angles", "Create", function()
    local name = ui.get(preset_name_box)
    if not name or name == "" then name = "Preset " .. (#saved_presets + 1) end
    table.insert(saved_presets, { name = name, data = collect_full_preset() })
    db_save_presets(saved_presets)
    pcall(ui.set, preset_slider, #get_all_presets())
    update_display()
    new_notify("Created: " .. name, 124, 252, 0, 255)
end)

save_preset_btn = ui.new_button("AA", "Anti-aimbot angles", "Save", function()
    local all = get_all_presets()
    local idx = ui.get(preset_slider)
    if idx < 1 or idx > #all then return end
    if is_builtin_idx(idx) then new_notify("Can't save built-in!", 255, 255, 0, 255) return end
    local si = idx - #builtin_presets
    if si < 1 or si > #saved_presets then return end
    saved_presets[si].data = collect_full_preset()
    db_save_presets(saved_presets)
    new_notify("Saved: " .. (saved_presets[si].name or "?"), 124, 252, 0, 255)
end)

delete_preset_btn = ui.new_button("AA", "Anti-aimbot angles", "Delete", function()
    local all = get_all_presets()
    local idx = ui.get(preset_slider)
    if idx < 1 or idx > #all then return end
    if is_builtin_idx(idx) then new_notify("Can't delete built-in!", 255, 255, 0, 255) return end
    local si = idx - #builtin_presets
    if si < 1 or si > #saved_presets then return end
    local dn = saved_presets[si].name or "?"
    table.remove(saved_presets, si)
    db_save_presets(saved_presets)
    local na = get_all_presets()
    if ui.get(preset_slider) > #na and #na > 0 then pcall(ui.set, preset_slider, #na) end
    update_display()
    new_notify("Deleted: " .. dn, 255, 100, 100, 255)
end)

export_btn = ui.new_button("AA", "Anti-aimbot angles", "Export clipboard", function()
    clipboard.set(base64.encode(json.stringify(collect_full_preset())))
    new_notify("Exported to clipboard", 124, 252, 0, 255)
end)

import_btn = ui.new_button("AA", "Anti-aimbot angles", "Import clipboard", function()
    local text = clipboard.get()
    if not text or text == "" then new_notify("Clipboard empty!", 255, 255, 0, 255) return end
    local d_ok, decoded = pcall(base64.decode, text)
    if not d_ok or not decoded then new_notify("Decode failed!", 255, 0, 0, 255) return end
    local p_ok, config = pcall(json.parse, decoded)
    if not p_ok or type(config) ~= "table" then new_notify("Parse failed!", 255, 0, 0, 255) return end
    if config.integers or config.extra or config.scope then apply_all_settings(config)
    elseif config[1] then apply_all_settings({ integers = config[1] })
    else apply_all_settings(config) end
    do_apply_after_load()
    new_notify("Imported from clipboard", 124, 252, 0, 255)
end)

update_display()

local function update_config_buttons_visibility()
    if not ui.is_menu_open() then return end
    local c = (ui.get(current_tab) == "Config")
    if c then update_display() end
    local has_presets = #get_all_presets() > 0
    ui.set_visible(preset_slider, c and has_presets)
    ui.set_visible(preset_display, c)
    ui.set_visible(load_preset_btn, c and has_presets)
    ui.set_visible(preset_name_box, c)
    ui.set_visible(create_preset_btn, c)
    ui.set_visible(save_preset_btn, c)
    ui.set_visible(delete_preset_btn, c)
    ui.set_visible(export_btn, c)
    ui.set_visible(import_btn, c)
end

client.set_event_callback("paint_ui", update_config_buttons_visibility)
update_config_buttons_visibility()

do
    local tab_ref = ui.reference("AA", "Anti-aimbot angles", "\n ")
    if tab_ref then
        local current_items = ui.get(tab_ref, nil, true)
        if current_items and type(current_items) == "table" then
            local new_items = {}
            for i, item in ipairs(current_items) do
                table.insert(new_items, item)
                if item == "Config" then
                    table.insert(new_items, "Info")
                end
            end
            ui.set(tab_ref, new_items)
        end
    end

    local info_creator = ui.new_label("AA", "Anti-aimbot angles", "› Creator: lordyuri1337")
    local info_discord = ui.new_label("AA", "Anti-aimbot angles", "› Discord: dsc.Pasteriya.lua")
    local info_version = ui.new_label("AA", "Anti-aimbot angles", "› Version: Pasteriya / recode")
    local info_thanks = ui.new_label("AA", "Anti-aimbot angles", "› Pasteriya recode by lordyuri1337")
    local info_space = ui.new_label("AA", "Anti-aimbot angles", "\n")
    
    local info_buttons = {}
    
    local function copy_to_clipboard(text)
        clipboard.set(text)
        new_notify("Copied: " .. text, 95, 50, 100, 1)
    end
    
    info_buttons.copy_discord = ui.new_button("AA", "Anti-aimbot angles", "\aFFFFFFFFCopy \a5865F2FFDiscord", function()
        copy_to_clipboard("discord.gg/cQQfjurEgs")
    end)
    
    local function update_info_visibility()
        if not ui.is_menu_open() then return end
        
        local is_info_tab = (ui.get(current_tab) == "Info")
       
        ui.set_visible(info_creator, is_info_tab)
        ui.set_visible(info_discord, is_info_tab)
        ui.set_visible(info_version, is_info_tab)
        ui.set_visible(info_thanks, is_info_tab)
        ui.set_visible(info_space, is_info_tab)
        ui.set_visible(info_buttons.copy_discord, is_info_tab)
    end
    

    client.set_event_callback("paint_ui", update_info_visibility)
    update_info_visibility()
end
do
    local air_lag_enabled = ui.new_checkbox("AA", "Anti-aimbot angles", "› Air Lag Exploit")
    local air_lag_key = ui.new_hotkey("AA", "Anti-aimbot angles", "\nAir Lag Exploit", true)
    local air_lag_ticks = ui.new_slider("AA", "Anti-aimbot angles", "   › Spam rate (ticks)", 1, 15, 10, true, "t")
    
    local air_lag_reset = false
    
    local refs_air = {
        aimbot_enabled = ui.reference("RAGE", "Aimbot", "Enabled"),
        weapon_type = ui.reference("RAGE", "Weapon type", "Weapon type"),
        duck_peek_assist = ui.reference("RAGE", "Other", "Duck peek assist"),
        fakelag_limit = ui.reference("AA", "Fake lag", "Limit"),
        double_tap = { ui.reference("RAGE", "Aimbot", "Double tap") }
    }
    
    local weapons_list = { "Global", "G3SG1 / SCAR-20", "SSG 08", "AWP", "R8 Revolver", "Desert Eagle", "Pistol", "Zeus", "Rifle", "Shotgun", "SMG", "Machine gun" }
    
    local function restore_original_settings()
        if air_lag_reset then
            local prev_weapon = ui.get(refs_air.weapon_type)
            
            for _, weapon in next, weapons_list do
                ui.set(refs_air.weapon_type, weapon)
                ui.set(refs_air.aimbot_enabled, true)
            end
            
            ui.set(refs_air.weapon_type, prev_weapon)
            
            pcall(ui.set, refs_air.duck_peek_assist, "On hotkey")
            pcall(ui.set, refs_air.fakelag_limit, 14)
            
            air_lag_reset = false
        end
    end
    
    local function is_double_tap_active()
        return ui.get(refs_air.double_tap[1]) and ui.get(refs_air.double_tap[2])
    end
    
    local function handle_air_lag(cmd)
        if not ui.get(air_lag_enabled) then
            restore_original_settings()
            return
        end
        
        if not ui.get(air_lag_key) then
            restore_original_settings()
            return
        end
        
        if not is_double_tap_active() then
            restore_original_settings()
            return
        end
        
        local me = entity.get_local_player()
        if me == nil or not entity.is_alive(me) then
            restore_original_settings()
            return
        end
        
        local flags = entity.get_prop(me, "m_fFlags")
        if flags == nil then
            restore_original_settings()
            return
        end
       
        local is_airborne = bit.band(flags, 1) == 0
        
        if not is_airborne then
            restore_original_settings()
            return
        end
        
        local spam_rate = ui.get(air_lag_ticks)
        local should_spam = globals.tickcount() % spam_rate == 0
        
        pcall(ui.set, refs_air.fakelag_limit, 14)
        
        if should_spam then
            ui.set(refs_air.aimbot_enabled, true)
            pcall(ui.set, refs_air.duck_peek_assist, "Always on")
        else
            ui.set(refs_air.aimbot_enabled, false)
            pcall(ui.set, refs_air.duck_peek_assist, "On hotkey")
        end
        
        air_lag_reset = true
    end
    
    local function air_lag_setup_command(cmd)
        handle_air_lag(cmd)
    end
 
    local function update_air_lag_visibility()
        if not ui.is_menu_open() then return end
        
        local is_anti_aim_tab = (ui.get(current_tab) == "Anti-Aim")
        local is_other_subtab = (ui.get(current_state_menu) == "other")
        
        local should_show = is_anti_aim_tab and is_other_subtab
        
        ui.set_visible(air_lag_enabled, should_show)
        
        local show_children = should_show and ui.get(air_lag_enabled)
        ui.set_visible(air_lag_key, show_children)
        ui.set_visible(air_lag_ticks, show_children)
    end
    
    local function on_air_lag_enabled()
        local enabled = ui.get(air_lag_enabled)
        
        if enabled then
            client.set_event_callback("setup_command", air_lag_setup_command)
        else
            client.unset_event_callback("setup_command", air_lag_setup_command)
            restore_original_settings()
        end
        update_air_lag_visibility()
    end
    
    ui.set_callback(air_lag_enabled, on_air_lag_enabled)

    ui.set_callback(current_state_menu, update_air_lag_visibility)
    client.set_event_callback("paint_ui", update_air_lag_visibility)
    
    if ui.get(air_lag_enabled) then
        client.set_event_callback("setup_command", air_lag_setup_command)
    end
end

do
    local keybinds_bind_list = {"Double tap", "Hide shots", "Fake duck", "Slow walk", "Min damage", "Safe point", "Body aim", "Quick peek", "Freestanding", "Ping spike"}
    keybinds_custom_names = database.read("pasteriya_keybinds_custom_names") or {}
    local keybinds_position = database.read("pasteriya_keybinds_position") or {x = 20, y = 20}
    local keybinds_dragging = {active = false, x = 0, y = 0}
    local keybinds_hotkey_modes = {"hold", "toggle", "off"}
    local keybinds_spacing = 15
    local keybinds_padding = 8

    local keybinds_refs = {
        ["Double tap"] = {ui.reference("RAGE", "Aimbot", "Double tap")},
        ["Hide shots"] = {ui.reference("AA", "Other", "On shot anti-aim")},
        ["Fake duck"] = ui.reference("RAGE", "Other", "Duck peek assist"),
        ["Slow walk"] = {ui.reference("AA", "Other", "Slow motion")},
        ["Min damage"] = {ui.reference("RAGE", "Aimbot", "Minimum damage override")},
        ["Safe point"] = ui.reference("RAGE", "Aimbot", "Force safe point"),
        ["Body aim"] = ui.reference("RAGE", "Aimbot", "Force body aim"),
        ["Quick peek"] = {ui.reference("RAGE", "Other", "Quick peek assist")},
        ["Freestanding"] = {ui.reference("AA", "Anti-aimbot angles", "Freestanding")},
        ["Ping spike"] = {ui.reference("MISC", "Miscellaneous", "Ping spike")}
    }

    local keybinds_min_dmg_refs = {
        override = {ui.reference("RAGE", "Aimbot", "Minimum damage override")},
        value = ui.reference("RAGE", "Aimbot", "Minimum damage")
    }

    local function keybinds_table_contains(tbl, item)
        if not tbl then return false end
        for _, v in pairs(tbl) do
            if v == item then return true end
        end
        return false
    end

    local function keybinds_get_display_name(bind_name)
        local custom = keybinds_custom_names[bind_name]
        return custom and custom ~= "" and custom or bind_name
    end

    local function keybinds_is_hotkey_active(reference)
        if type(reference) ~= "table" then
            return false, nil
        end
        local state = {ui.get(reference[2])}
        if state[2] == nil or state[2] == 0 then
            return false, nil
        end
        local mode = keybinds_hotkey_modes[state[2]]
        local is_active = state[2] == 3 and not state[1] or state[2] ~= 3 and state[1]
        return is_active, mode
    end

    local function keybinds_get_active()
        if not ui.get(keybinds_enabled) then return {} end
        local active = {}
        local visible = ui.get(keybinds_visible_binds)
        for name, reference in pairs(keybinds_refs) do
            if not keybinds_table_contains(visible, name) then goto keybinds_continue end
            if name == "Min damage" then
                local is_active, mode = keybinds_is_hotkey_active(keybinds_min_dmg_refs.override)
                if is_active then
                    local value = mode and ("[" .. mode .. "]") or ui.get(keybinds_min_dmg_refs.override[3])
                    table.insert(active, {name = keybinds_get_display_name(name), original_name = name, value = value})
                end
            elseif name == "Ping spike" then
                local is_active, mode = keybinds_is_hotkey_active(reference)
                if is_active then
                    table.insert(active, {name = keybinds_get_display_name(name), original_name = name, value = tostring(ui.get(reference[3]))})
                end
            elseif type(reference) == "table" then
                local item_enabled = ui.get(reference[1])
                local is_active, mode = keybinds_is_hotkey_active(reference)
                if item_enabled and is_active then
                    local value = mode and ("[" .. mode .. "]") or "[on]"
                    table.insert(active, {name = keybinds_get_display_name(name), original_name = name, value = value})
                end
            elseif ui.get(reference) then
                table.insert(active, {name = keybinds_get_display_name(name), original_name = name, value = "[on]"})
            end
            ::keybinds_continue::
        end
        return active
    end

    local function keybinds_render_header(x, y, w, h)
        local a = 255
        local header_h = 13
        renderer.rectangle(x - 10, y, w + 20, header_h + 16, 12, 12, 12, a)
        renderer.rectangle(x - 9, y + 1, w + 18, header_h + 14, 60, 60, 60, a)
        renderer.rectangle(x - 8, y + 2, w + 16, header_h + 12, 40, 40, 40, a)
        renderer.rectangle(x - 5, y + 5, w + 10, header_h + 6, 60, 60, 60, a)
        renderer.rectangle(x - 4, y + 6, w + 8, header_h + 4, 12, 12, 12, a)
        local grad_w = w + 8
        local left_w = math.floor(grad_w / 2)
        local right_w = grad_w - left_w
        local r, g, b, _ = ui.get(keybinds_color)
        renderer.gradient(x - 4, y + 6, left_w, 1, r, g, b, a, r * 0.7, g * 0.7, b * 0.7, a, true)
        renderer.gradient(x - 4 + left_w, y + 6, right_w, 1, r * 0.7, g * 0.7, b * 0.7, a, r, g, b, a, true)
        renderer.rectangle(x, y + 7, w, header_h, 17, 17, 17, a)
        local text = 'keybinds'
        local text_w, _ = renderer.measure_text(nil, text)
        renderer.text(x + (w - text_w) / 2, y + 9, 255, 255, 255, 255, '', 0, text)
    end

    local function keybinds_on_paint()
        if not ui.get(keybinds_enabled) then return end
        local active = keybinds_get_active()
        if #active == 0 then return end

        local max_width, max_value_width = 0, 0
        for _, item in ipairs(active) do
            local w = renderer.measure_text(nil, item.name)
            local v_w = item.original_name == "Ping spike" and 40 or renderer.measure_text(nil, item.value)
            max_width, max_value_width = math.max(max_width, w), math.max(max_value_width, v_w)
        end

        local width = max_width + max_value_width + keybinds_padding * 6
        local height = #active * keybinds_spacing
        local screen_width, screen_height = client.screen_size()

        if keybinds_dragging.active then
            if not client.key_state(0x01) then
                keybinds_dragging.active = false
                database.write("pasteriya_keybinds_position", keybinds_position)
            else
                local mouse_x, mouse_y = ui.mouse_position()
                keybinds_position.x = math.max(10, math.min(mouse_x - keybinds_dragging.x, screen_width - width - 10))
                keybinds_position.y = math.max(0, math.min(mouse_y - keybinds_dragging.y, screen_height - height))
            end
        else
            if client.key_state(0x01) then
                local mouse_x, mouse_y = ui.mouse_position()
                if mouse_x >= keybinds_position.x - 10 and mouse_x <= keybinds_position.x + width + 10 and
                   mouse_y >= keybinds_position.y and mouse_y <= keybinds_position.y + height + 16 then
                    keybinds_dragging.x, keybinds_dragging.y = mouse_x - keybinds_position.x, mouse_y - keybinds_position.y
                    keybinds_dragging.active = true
                end
            end
        end

        local x, y = keybinds_position.x, keybinds_position.y
        keybinds_render_header(x, y, width, height)

        local r, g, b, a = ui.get(keybinds_color)
        for i, item in ipairs(active) do
            local text_y = y + 29 + (i - 1) * keybinds_spacing + 3
            renderer.text(x + 5, text_y, 255, 255, 255, 255, nil, 0, item.name)
            if item.original_name == "Ping spike" then
                local bar_x = x + width - 44
                renderer.rectangle(bar_x, text_y + 4, 40, 4, 40, 40, 40, 255)
                renderer.rectangle(bar_x, text_y + 4, math.floor((tonumber(item.value) / 200) * 40), 4, r, g, b, a)
            else
                local val_w = renderer.measure_text(nil, item.value)
                renderer.text(x + width - val_w - 5, text_y, r, g, b, a, nil, 0, item.value)
            end
        end
    end

    local function keybinds_update_visibility()
        if not ui.is_menu_open() then return end
        local is_visuals = ui.get(current_tab) == "Visuals"
        ui.set_visible(keybinds_enabled, is_visuals)
        local show_children = is_visuals and ui.get(keybinds_enabled)
        ui.set_visible(keybinds_color, show_children)
        ui.set_visible(keybinds_visible_binds, show_children)
        ui.set_visible(keybinds_rename_bind, show_children)
        ui.set_visible(keybinds_new_name, show_children)
        ui.set_visible(keybinds_apply_rename, show_children)
    end

    ui.set_callback(keybinds_enabled, keybinds_update_visibility)
    ui.set_callback(current_tab, keybinds_update_visibility)
    client.set_event_callback("paint_ui", keybinds_update_visibility)
    client.set_event_callback("paint", keybinds_on_paint)
    keybinds_update_visibility()
end



do
    local session_hits = {}
    local SESSION_MAX = 10

    client.set_event_callback("aim_hit", function(e)
        if not e.target then return end
        local name = entity.get_player_name(e.target) or "?"
        local group = ({"generic","head","chest","stomach","l.arm","r.arm","l.leg","r.leg","neck","?","gear"})[e.hitgroup + 1] or "?"
        local text = string.format("Hit %s (%s) %ddmg", name, group, e.damage or 0)
        table.insert(session_hits, 1, text)
        if #session_hits > SESSION_MAX then table.remove(session_hits) end
    end)

    client.set_event_callback("aim_miss", function(e)
        if not e.target then return end
        local name = entity.get_player_name(e.target) or "?"
        local reason = e.reason or "?"
        local text = string.format("Miss %s (%s)", name, reason)
        table.insert(session_hits, 1, text)
        if #session_hits > SESSION_MAX then table.remove(session_hits) end
    end)

    local function save_session()
        local features = {}
        if pcall(ui.get, master_switch) and ui.get(master_switch) then features[#features + 1] = "Hitlogs" end
        if pcall(ui.get, damage_ind) and ui.get(damage_ind) then features[#features + 1] = "3D Hitmarker" end
        if pcall(ui.get, inds) and ui.get(inds) then features[#features + 1] = "Crosshair Indicators" end
        if pcall(ui.get, bullet_tracer_enable) and ui.get(bullet_tracer_enable) then features[#features + 1] = "Bullet Tracers" end
        if pcall(ui.get, watermarkEnable) and ui.get(watermarkEnable) then features[#features + 1] = "Watermark" end
        if pcall(ui.get, clanTag) and ui.get(clanTag) then features[#features + 1] = "Clantag" end
        if pcall(ui.get, aspectratio) and ui.get(aspectratio) then features[#features + 1] = "Aspect Ratio" end
        if pcall(ui.get, thirdperson) and ui.get(thirdperson) then features[#features + 1] = "Thirdperson" end
        if pcall(ui.get, viewmodel) and ui.get(viewmodel) then features[#features + 1] = "Viewmodel" end
        if pcall(ui.get, scope_master_switch) and ui.get(scope_master_switch) then features[#features + 1] = "Custom Scope" end
        if pcall(ui.get, keybinds_enabled) and ui.get(keybinds_enabled) then features[#features + 1] = "Keybinds" end
        if velocity_warning and pcall(ui.get, velocity_warning.enabled) and ui.get(velocity_warning.enabled) then features[#features + 1] = "Velocity Indicator" end
        if pcall(ui.get, fastladder) and ui.get(fastladder) then features[#features + 1] = "Fast Ladder" end
        if pcall(ui.get, recharge) and ui.get(recharge) then features[#features + 1] = "Unsafe Charge" end
        if pcall(ui.get, console_filter) and ui.get(console_filter) then features[#features + 1] = "Console Filter" end
        if pcall(ui.get, animationsEnabled) and ui.get(animationsEnabled) then features[#features + 1] = "Anim Breakers" end
        if pcall(ui.get, buy_bot_enabled) and ui.get(buy_bot_enabled) then features[#features + 1] = "Buy Bot" end
        if pcall(ui.get, trashTalk) and ui.get(trashTalk) then features[#features + 1] = "Trashtalk" end
        pcall(database.write, "pasteriya_last_session", {
            features = features,
            hits = session_hits
        })
    end

    client.set_event_callback("shutdown", save_session)
end

end


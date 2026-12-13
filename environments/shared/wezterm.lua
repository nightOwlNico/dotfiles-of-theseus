local wezterm = require("wezterm")
local mux = wezterm.mux
local config = wezterm.config_builder()

-- Explicitly watch the symlink target for automatic configuration reloading.
-- "filesystem watching and symlinks are generally speaking a recipe for pain."
-- - Wez Furlong, March 10, 2022
-- https://github.com/wezterm/wezterm/issues/1697
-- https://wezterm.org/config/lua/wezterm/add_to_config_reload_watch_list.html
wezterm.add_to_config_reload_watch_list(wezterm.home_dir .. "/dotfiles-of-theseus/environments/shared/wezterm.lua")

-- Operating system detection
-- https://wezterm.org/config/lua/wezterm/target_triple.html
-- https://freedesktop.org/software/systemd/man/latest/os-release.html
local target = wezterm.target_triple
local is_windows = false
local is_pop_os = false

if target:find("linux", 1, true) then
	local file = io.open("/etc/os-release", "r") or io.open("/usr/lib/os-release", "r")

	if file then
		for line in file:lines() do
			local id = line:match("^ID=(.*)$")

			if id then
				is_pop_os = id == "pop" or id == '"pop"' or id == "'pop'"
			end
		end

		file:close()
	end
elseif target:find("windows", 1, true) then
	is_windows = true
end

-- Default working directories by operating system.
local windows_default_cwd = [[E:\]]
local pop_os_default_cwd = wezterm.home_dir .. "/dev"

-- Temporarily set to false when upgrading local
-- dotfiles-of-theseus/external-resources/btop4win-LHM/ current version
-- to latest release version (Windows only)
local enable_windows_btop_startup = true

-- Open the default/initial tabs on WezTerm gui-startup
if is_windows and enable_windows_btop_startup then
	-- Use the version-pinned btop4win-LHM distribution included in
	-- the dotfiles repository under external-resources.
	-- The LHM variant provides LibreHardwareMonitor sensor support.
	-- https://github.com/aristocratos/btop4win/releases
	--
	-- !!! WARNING: DO NOT SIMPLY CHANGE THE VERSION OR PATH !!!
	-- Before upgrading, relocating, reinstalling, or removing btop4win-LHM:
	-- 1. Set enable_windows_btop_startup to false and quit all btop4win instances.
	-- 2. Stop and unregister any lingering R0btop4win kernel driver.
	-- 3. Restart Windows and verify a clean system state.
	-- 4. Update the distribution path, re-enable startup, and verify the new paths
	--    if continuing to use btop4win-LHM.
	--
	-- Follow the complete upgrade procedure before changing this path:
	-- external-resources/btop4win-LHM/README.md
	--
	-- The kernel driver service name is not version-specific, so a newer
	-- release may otherwise reuse a driver loaded from an older release.
	local btop_dir = wezterm.home_dir
		.. "/dotfiles-of-theseus/external-resources/btop4win-LHM/v1.0.5/btop4win-LHM-x64/btop4win"

	-- Set up the startup window with btop4win-LHM in the first tab,
	-- the normal dev shell in the second tab, and leave the dev tab focused
	wezterm.on("gui-startup", function()
		-- The executable name that is located inside the directory specified by btop_dir.
		local btop_exe = btop_dir .. "/btop4win.exe"

		-- Tab 1: Run btop4win-LHM from its install directory with elevated privileges
		-- because some LibreHardwareMonitor sensors require administrator access.
		-- https://github.com/LibreHardwareMonitor/LibreHardwareMonitor#administrator-rights
		--
		-- Requires native Sudo for Windows (Windows 11 24H2 or later),
		-- enabled in Settings > System > Advanced and configured in Inline mode.
		-- Alternatively, configure it from an elevated PowerShell session:
		--   sudo config --enable normal
		-- Inline mode keeps btop4win interactive within the existing terminal pane.
		-- See Microsoft's documentation for configuration and security considerations:
		-- https://learn.microsoft.com/en-us/windows/advanced-settings/sudo/
		--
		-- Explicit args intentionally override config.default_prog.
		-- Specifying sudo.exe explicitly avoids potential conflicts with PowerShell aliases or functions introduced in the future.
		local btop_tab, btop_pane, window = mux.spawn_window({
			cwd = btop_dir,
			args = {
				"pwsh.exe",
				"-NoLogo",
				"-NoExit",
				"-Command",
				string.format([[sudo.exe "%s"]], btop_exe),
			},
		})

		btop_tab:set_title("btop4win-LHM")

		-- Request maximization before running the dev-shell startup commands
		window:gui_window():maximize()

		-- ====================================================================================================
		-- -- Tab 2: Open the normal dev shell
		-- -- Explicit args here intentionally bypass config.default_prog,
		-- local dev_tab, dev_pane = window:spawn_tab {
		--   cwd = windows_default_cwd,

		--   -- Currently commenting out args (which will then use config.default_prog's args)
		--   -- because WezTerm has a bug where it ignores `cwd` when `spawn_tab` specifies both `cwd` and `args`
		--   -- (https://github.com/wezterm/wezterm/issues/8150) and we need/want cwd to be respected
		--   -- args = {
		--   --   "pwsh.exe",
		--   --   "-NoLogo",
		--   -- },
		-- }

		-- -- Use cls to clear the pane before running fastfetch and ls
		-- dev_pane:send_text("cls; fastfetch; ls\r")
		-- ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^
		-- ====================================================================================================
		-- Tab 2: Open the dev shell and run startup commands after profile loading.
		-- Use PowerShell's -WorkingDirectory instead of WezTerm's cwd to work
		-- around the bug affecting spawn_tab when cwd and args are both specified.
		-- https://github.com/wezterm/wezterm/issues/8150
		-- https://github.com/wezterm/wezterm/pull/8197
		-- https://learn.microsoft.com/powershell/module/microsoft.powershell.core/about/about_pwsh
		--
		-- Explicit args replace config.default_prog entirely, ensuring that
		-- ls runs exactly once, after fastfetch, in this startup tab.
		-- Other tabs, panes, and windows that use config.default_prog
		-- continue to run ls normally.
		--
		-- Using -Command eliminates the need for WezTerm to determine whether PowerShell is ready
		-- since PowerShell manages its own initialization and command execution.
		-- It also eliminates the redundant ls execution that default_prog performs.
		-- Also, no explicit screen clearing is necessary first/anymore (cls command) because startup
		-- commands are executed before the first interactive prompt is displayed.
		local dev_tab = window:spawn_tab({
			args = {
				"pwsh.exe",
				"-NoLogo",
				"-NoExit",
				"-WorkingDirectory",
				windows_default_cwd,
				"-Command",
				"fastfetch; ls",
			},
		})
		-- ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^
		-- TODO: Once the following WezTerm bug is fixed and the fix is available
		-- in the installed build, replace PowerShell's -WorkingDirectory argument
		-- with cwd = windows_default_cwd in window:spawn_tab().
		-- Retain explicit args and -Command for deterministic startup execution.
		-- https://github.com/wezterm/wezterm/issues/8150
		-- https://github.com/wezterm/wezterm/pull/8197
		--
		-- (once https://github.com/wezterm/wezterm/issues/8150 is fixed use this instead??? :)
		-- ====================================================================================================
		-- -- Tab 2: Open the dev shell and run startup commands after profile loading.
		-- -- Explicit args replace config.default_prog entirely, ensuring that
		-- -- ls runs exactly once, after fastfetch.
		-- -- Using -Command avoids injecting commands into an interactive shell.
		-- local dev_tab = window:spawn_tab({
		-- 	cwd = windows_default_cwd,
		-- 	args = {
		-- 		"pwsh.exe",
		-- 		"-NoLogo",
		-- 		"-NoExit",
		-- 		"-Command",
		-- 		"fastfetch; ls",
		-- 	},
		-- })
		-- ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^

		-- Leave the normal dev tab focused
		dev_tab:activate()
	end)
elseif is_pop_os then
	-- Use the native btop package installed through APT.
	-- https://github.com/aristocratos/btop
	--
	-- Linux exposes hardware monitoring through native kernel interfaces
	-- and GPU-specific libraries, including NVIDIA's NVML.
	-- Unlike btop4win-LHM on Windows, elevated privileges are not required
	-- for normal hardware monitoring on this machine.
	--
	-- Tested both btop and sudo btop on the System76 desktop running
	-- Pop!_OS 24.04 LTS with an NVIDIA GeForce RTX 5090.
	-- No additional dashboard information was observed with sudo.
	-- https://github.com/aristocratos/btop/blob/v1.3.0/README.md#installation
	-- https://github.com/aristocratos/btop/blob/v1.3.0/README.md#gpu-compatibility

	-- Set up the startup window with btop in the first tab,
	-- the normal dev shell in the second tab, and leave the dev tab focused.
	wezterm.on("gui-startup", function()
		-- Tab 1: Run the native APT-installed btop executable through PATH.
		-- Explicit args intentionally override config.default_prog.
		local btop_tab, btop_pane, window = mux.spawn_window({
			cwd = pop_os_default_cwd,
			args = { "btop" },
		})

		btop_tab:set_title("btop")

		-- Request maximization before running the dev-shell startup commands.
		window:gui_window():maximize()

		-- Tab 2: Open the dev shell and run startup commands after
		-- normal Zsh configuration loading.
		--
		-- Use GNU env's --chdir instead of WezTerm's cwd to work around
		-- the bug affecting spawn_tab when cwd and args are both specified.
		-- https://github.com/wezterm/wezterm/issues/8150
		-- https://github.com/wezterm/wezterm/pull/8197
		-- https://manpages.ubuntu.com/manpages/noble/man1/env.1.html
		--
		-- Unlike PowerShell, Zsh does not provide a -NoExit equivalent
		-- for executing startup commands and then remaining interactive.
		-- https://zsh.sourceforge.io/Doc/Release/Invocation.html
		--
		-- Pass a temporary environment variable to the interactive Zsh
		-- session so that .zshrc executes fastfetch followed by ls.
		-- This avoids initializing Zsh twice, injecting commands into
		-- an interactive shell, or executing ls redundantly.
		--
		-- Explicit args replace config.default_prog entirely.
		-- Other tabs, panes, and windows that use config.default_prog
		-- continue to run ls normally.
		local dev_tab = window:spawn_tab({
			args = {
				"env",
				"--chdir",
				pop_os_default_cwd,
				"DOTFILES_WEZTERM_STARTUP=fastfetch",
				"zsh",
				"-i",
			},
		})

		-- TODO: Once the following WezTerm bug is fixed and the fix is
		-- available in the installed build, replace GNU env's --chdir
		-- argument with cwd = pop_os_default_cwd in window:spawn_tab().
		-- https://github.com/wezterm/wezterm/issues/8150
		-- https://github.com/wezterm/wezterm/pull/8197

		-- Leave the normal dev tab focused.
		dev_tab:activate()
	end)
end

wezterm.on("format-tab-title", function(tab)
	local title = tab.tab_title

	if not title or title == "" then
		local pane = tab.active_pane
		local cwd = pane.current_working_dir
		-- Fall back to the pane title if the working directory is unavailable
		title = (cwd and cwd.file_path) or pane.title
	end

	return string.format("%d: %s", tab.tab_index + 1, title)
end)

-- Default shell for panes/tabs/windows that don't specify their own program.
if is_windows then
	-- Load the normal PowerShell profile, run the custom `ls`, then stay interactive.
	-- "powershell.exe" is the old/default powershell - "pwsh.exe" is the modern powershell
	config.default_prog = {
		"pwsh.exe",
		"-NoLogo",
		"-NoExit",
		"-Command",
		"ls",
	}
elseif is_pop_os then
	-- Load the normal Zsh configuration, run the custom ls,
	-- then remain interactive.
	--
	-- Pass a temporary environment variable to .zshrc rather than
	-- executing startup commands through zsh -c, which would exit
	-- after executing the supplied commands.
	config.default_prog = {
		"env",
		"DOTFILES_WEZTERM_STARTUP=ls",
		"zsh",
		"-i",
	}
end

-- Initial/fallback working directory - Not necessary for most use cases, but specified here for completeness.
-- (subsequent panes/tabs/windows will generally inherit the active
-- pane's working directory when WezTerm can determine it.)
if is_windows then
	config.default_cwd = windows_default_cwd
elseif is_pop_os then
	config.default_cwd = pop_os_default_cwd
end

config.window_decorations = "RESIZE"
config.hide_tab_bar_if_only_one_tab = true

-- ============?NO LONGER NEEDED NOW THAT USING THE 'NIGHTLY' BUILD?============
-- Necessary ***SOLELY*** to fix bug where closing a non-rightmost tab
-- with `Ctrl+Shift+W` did not immediately update the tab-bar UI.
-- (https://github.com/wezterm/wezterm/issues/5003)
-- config.switch_to_last_active_tab_when_closing_tab = true
-- ^^^^^^^^^^^^?NO LONGER NEEDED NOW THAT USING THE 'NIGHTLY' BUILD?^^^^^^^^^^^^

-- config.background = {
--   -- Layer 1: Black terminal background at 100% width, height, and opacity
--   {
--     source = { Color = '#000000' },
--     width = '100%',
--     height = '100%',
--   },
--   -- Layer 2: NASA Moon with its original transparent background at 10% brightness
--   {
--     source = {
--       File = 'C:/Users/Nico/Downloads/moon.7106.tif',
--     },
--     width = 'Contain',
--     height = 'Contain',
--     horizontal_align = 'Center',
--     vertical_align = 'Middle',
--     repeat_x = 'NoRepeat',
--     repeat_y = 'NoRepeat',
--     -- opacity = .5,
--     hsb = {
--       hue = 1.0,
--       saturation = 1.0,
--       brightness = 0.1,
--     },
--   },
-- }

-- config.font = wezterm.font {
--   family = 'MonoLisa',
--   harfbuzz_features = { 'calt=0', 'clig=0', 'liga=0' },
-- }

-- MonoLisa must be installed separately on this operating system.
-- Use MonoLisa for text and prioritize Nerd Font Symbols for characters
-- MonoLisa lacks. WezTerm's automatic fallbacks otherwise try JetBrains
-- Mono before Nerd Font Symbols, potentially mixing symbol designs with
-- different sizes and vertical alignment.
--
-- Example: this Starship configuration added a moon before the prompt caret:
--   [character]
--   format = "\uE38D$symbol "
--
-- The moon appeared lower than the caret. Font inspection confirmed that
-- the moon came from Symbols Nerd Font Mono, while the caret (❯, U+276F,
-- not the ASCII > character) came from JetBrains Mono: the selected
-- MonoLisa font did not supply it, so WezTerm used its automatic fallback.
--
-- Putting Nerd Font Symbols first makes it supply both characters,
-- resolving that visual mismatch without any font scaling.
config.font = wezterm.font_with_fallback({
	{
		family = "MonoLisaCode",
		harfbuzz_features = { "calt=0", "clig=0", "liga=0" },
	},
	{
		family = "Symbols Nerd Font Mono",
	},
})
config.font_size = 15

-- Allow square-like symbols to extend beyond their character cell even
-- when the next cell contains text. The default, 'WhenFollowedBySpace',
-- allows this only when the next cell is a space.
--
-- Example: in Starship, the moon stayed small when touching the caret:
--   [character]
--   format = "\uE38D$symbol "
--
-- Adding a space let it render at its intended size:
--   [character]
--   format = "\uE38D $symbol "
--
-- 'Always' permits that larger rendering in either case, keeping sizing
-- independent of the following character. Icons can overlap adjacent
-- text, so add a space when visual separation is desired.
config.allow_square_glyphs_to_overflow_width = "Always"

config.default_cursor_style = "BlinkingBlock"

-- Key bindings
config.keys = {
	-- Ctrl+C: Copy if text is selected, otherwise send Ctrl+C to terminal
	{
		key = "c",
		mods = "CTRL",
		action = wezterm.action_callback(function(window, pane)
			local selection = window:get_selection_text_for_pane(pane)
			if selection and selection ~= "" then
				window:copy_to_clipboard(selection)
			else
				window:perform_action(wezterm.action.SendKey({ key = "c", mods = "CTRL" }), pane)
			end
		end),
	},
	-- Ctrl+Shift+9: Open the tab navigator
	{
		key = "phys:9",
		mods = "CTRL|SHIFT",
		action = wezterm.action.ShowTabNavigator,
	},
	-- CTRL+Shift+Q: Quit/Terminate the WezTerm application, killing all tabs
	{
		key = "q",
		mods = "CTRL|SHIFT",
		action = wezterm.action.QuitApplication,
	},
}

return config

-- FixDesktopAssignments.applescript
--
-- Works around a macOS bug where apps set to "Assign To: All Desktops" in the
-- Dock lose that assignment after a restart and end up pinned to a single
-- Desktop. This script re-applies the setting automatically by toggling each
-- app's Dock assignment to "None" and back to "All Desktops" -- the same
-- manual fix, just automated.
--
-- SETUP (see chat for full walkthrough):
--   1. Open this file in Script Editor.
--   2. File > Export... > File Format: Application. Save as
--      "FixDesktopAssignments.app" (e.g. in /Applications).
--   3. System Settings > Privacy & Security > Accessibility -> add and
--      enable FixDesktopAssignments.app.
--   4. System Settings > General > Login Items & Extensions -> "Open at
--      Login" -> + -> add FixDesktopAssignments.app.
--
-- Edit targetApps below so the names exactly match what's shown in your
-- Dock (hover a Dock icon, or check the app's name in the Force Quit
-- Applications window -- Option-Cmd-Esc -- to be sure).

property targetApps : {"WhatsApp", "Messages", "Notes", "iTerm2", "Finder"}
property startupDelay : 0 -- 45 -- seconds to wait after login before touching anything
property perAppSettleDelay : 2.5 -- seconds to let a freshly-launched app's Dock tile settle
property menuDelay : 0.6 -- seconds between menu interactions, so the Dock keeps up

on run
	delay startupDelay
	my logMessage("=== Run started ===")
	repeat with appName in targetApps
		my fixAssignment(appName as string)
	end repeat
	my logMessage("=== Run finished ===")
end run

on fixAssignment(appName)
	try
		-- The Dock's "Options > Assign To" menu only appears for apps that are
		-- currently running, so make sure each one is open first.
		tell application appName to activate
		delay perAppSettleDelay
		
		my toggleAssign(appName, "None")
		delay menuDelay
		my toggleAssign(appName, "All Desktops")
		
		my logMessage("OK: " & appName & " reset to All Desktops")
	on error errMsg
		my logMessage("FAILED: " & appName & " -> " & errMsg)
	end try
end fixAssignment

on toggleAssign(appName, optionName)
	tell application "System Events"
		tell process "Dock"
			set dockItem to first UI element of list 1 whose name is appName
			perform action "AXShowMenu" of dockItem
			delay menuDelay
			set mainMenu to menu 1 of dockItem
			set optionsItem to menu item "Options" of mainMenu
			perform action "AXPress" of optionsItem
			delay menuDelay
			set subMenu to menu 1 of optionsItem
			click menu item optionName of subMenu
		end tell
	end tell
end toggleAssign

on logMessage(msg)
	set logPath to (POSIX path of (path to home folder)) & "Library/Logs/assign-all-desktops.log"
	try
		set fileRef to open for access logPath with write permission
		write (((current date) as string) & " - " & msg & linefeed) to fileRef starting at eof
		close access fileRef
	end try
end logMessage

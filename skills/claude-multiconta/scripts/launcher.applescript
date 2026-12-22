use framework "AppKit"
use scripting additions

-- Stays open while its account is open, so the Dock shows the colored icon with the running dot.
global accountPid, closing

on launch(flag)
	return do shell script "/bin/bash " & quoted form of (POSIX path of (path to resource "launch.sh")) & flag
end launch

on accountApp()
	return current application's NSRunningApplication's runningApplicationWithProcessIdentifier:accountPid
end accountApp

on raiseAccount()
	set target to accountApp()
	if target is missing value then return
	-- macOS 14+: the frontmost app has to yield; before that, activating is enough.
	set me_ to current application's NSRunningApplication's currentApplication()
	set nsApp_ to current application's NSApplication's sharedApplication()
	repeat 12 times
		if (target's respondsToSelector:"activateFromApplication:options:") as boolean then
			nsApp_'s activateIgnoringOtherApps:true
			nsApp_'s yieldActivationToApplication:target
			target's activateFromApplication:me_ options:1
		else
			target's activateWithOptions:3
		end if
		delay 0.15
		if (target's isActive()) as boolean then exit repeat
	end repeat
end raiseAccount

on leave()
	set closing to true
	quit
end leave

on openAccount()
	set isPT to (user locale of (system info)) starts with "pt"
	set answer to launch("")
	if answer is "login-conflict" then
		if isPT then
			set msg to "Esta conta ainda não fez login e há outro Claude aberto. O login pode cair na janela errada." & return & return & "Feche o outro Claude com Cmd+Q e clique neste atalho de novo."
			set btns to {"Abrir mesmo assim", "Entendi"}
		else
			set msg to "This account has not signed in yet and another Claude is open. The sign-in may land in the wrong window." & return & return & "Quit the other Claude with Cmd+Q, then click this shortcut again."
			set btns to {"Open anyway", "Got it"}
		end if
		set choice to button returned of (display dialog msg buttons btns default button 2 with icon caution)
		if choice is (item 2 of btns) then
			leave()
			return
		end if
		set answer to launch(" --force")
	end if
	if answer starts with "running:" then
		set accountPid to (text 9 thru -1 of answer) as integer
		raiseAccount()
	else if answer starts with "started:" then
		set accountPid to (text 9 thru -1 of answer) as integer
	else
		if isPT then
			display alert "O Claude não abriu com esta conta." message "Uma atualização pode ter mudado o app. Peça ao Claude para rodar o diagnóstico do claude-multiconta."
		else
			display alert "Claude did not open with this account." message "An update may have changed the app. Ask Claude to run the claude-multiconta doctor."
		end if
		leave()
	end if
end openAccount

on run
	set accountPid to 0
	set closing to false
	openAccount()
end run

on reopen
	openAccount()
end reopen

on idle
	if closing or accountPid is 0 then return 2
	set target to accountApp()
	if target is missing value then
		-- The app may have restarted itself, for example after an update.
		set answer to launch(" --status")
		if answer starts with "running:" then
			set accountPid to (text 9 thru -1 of answer) as integer
		else
			leave()
		end if
	else if (current application's NSApplication's sharedApplication()'s isActive()) as boolean then
		raiseAccount()
	end if
	return 2
end idle

-- Quitting the shortcut quits its account, and only that one.
on quit
	if not closing and accountPid is not 0 then
		set target to accountApp()
		if target is not missing value then target's terminate()
	end if
	continue quit
end quit

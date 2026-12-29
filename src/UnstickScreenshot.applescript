-- Unstick Screenshot
-- Clears a stuck macOS screenshot overlay (the screen stays dimmed after Cmd+Shift+4 or Cmd+Shift+5).
--
-- macOS draws the screenshot overlay with a helper process called screencaptureui.
-- When that process hangs, the dim layer stays on screen. Ending the process clears
-- the overlay, and macOS starts it again the next time you take a screenshot.
--
-- https://github.com/RickKotlarz/Unstick-video

on run
	try
		do shell script "killall screencaptureui"
		display notification "Screenshot overlay reset" with title "Unstick Screenshot"
	on error
		display notification "Nothing was stuck" with title "Unstick Screenshot"
	end try
end run

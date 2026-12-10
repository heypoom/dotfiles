# Rex CLI, bundled inside Rex.app on macOS.
set -l rex_bin "/Applications/Rex.app/Contents/Helpers/Rex Server.rex/Contents/MacOS"

if test -d "$rex_bin"
  fish_add_path --global --path "$rex_bin"
end

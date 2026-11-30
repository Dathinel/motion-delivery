# Shared helpers for the md-* scripts. Sourced, not run.
# Works with the bash 3.2 that ships with macOS and with bash 5 on Linux.

set -euo pipefail

MD_NAME="$(basename "$0")"

die() { printf '%s: %s\n' "$MD_NAME" "$*" >&2; exit 1; }
info() { printf '%s\n' "$*" >&2; }

need() {
  command -v "$1" >/dev/null 2>&1 || die "needs '$1'. Install it with: $2"
}

need_ffmpeg() {
  need ffmpeg "brew install ffmpeg   (Linux: sudo apt install ffmpeg)"
  need ffprobe "brew install ffmpeg   (Linux: sudo apt install ffmpeg)"
}

has_encoder() { ffmpeg -hide_banner -encoders 2>/dev/null | grep -qE "^ [A-Z.]{6} $1 "; }

# Prints the help block at the top of the calling script (lines starting with "#?").
show_help() { sed -n 's/^#? \{0,1\}//p' "$0"; exit 0; }

# value of a flag that takes an argument; errors if missing
arg_value() { [ $# -ge 2 ] && [ -n "$2" ] && [ "${2#--}" = "$2" ] || die "$1 needs a value"; printf '%s' "$2"; }

# file name without folder and extension
stem() { local b; b="$(basename "$1")"; printf '%s' "${b%.*}"; }

# stream property of the first video stream, e.g. probe in.mov pix_fmt
probe() { ffprobe -v error -select_streams v:0 -show_entries "stream=$2" -of default=nw=1:nk=1 "$1" | head -n1; }

# does the source have an alpha channel?
has_alpha() {
  case "$(probe "$1" pix_fmt)" in
    *a*p*|rgba|bgra|argb|abgr|ya8|ya16*|gbrap*|pal8) return 0 ;;
    *) return 1 ;;
  esac
}

# input options for image sequences: "frame_%04d.png" or "folder/*.png"
input_opts() {
  local src="$1" fps="$2"
  case "$src" in
    *%0*d*|*%d*) printf -- '-framerate\n%s\n-i\n%s\n' "$fps" "$src" ;;
    *'*'*) printf -- '-framerate\n%s\n-pattern_type\nglob\n-i\n%s\n' "$fps" "$src" ;;
    *) printf -- '-i\n%s\n' "$src" ;;
  esac
}

run_ffmpeg() {
  info "→ ffmpeg $*"
  ffmpeg -hide_banner -loglevel error -stats -y "$@"
}

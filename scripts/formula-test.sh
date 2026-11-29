#!/usr/bin/env bash
set -euo pipefail

root=$(cd -- "$(dirname -- "$0")/.." && pwd)
export HOMEBREW_NO_AUTO_UPDATE=1

usage() {
  echo "Usage: $0 archive {skillator|tless|tview} | published-bottle | build-bottle OUTPUT MACHINE" >&2
  exit 2
}

mode=${1:-}
case "$mode" in
  archive)
    [[ $# -eq 2 ]] || usage
    formula=$2
    case "$formula" in skillator|tless|tview) ;; *) usage ;; esac
    ;;
  published-bottle)
    [[ $# -eq 1 ]] || usage
    formula=tq
    ;;
  build-bottle)
    [[ $# -eq 3 && -n $2 && -n $3 ]] || usage
    formula=tq
    ;;
  *) usage ;;
esac

tap=commandzero/tools
formula_name=$tap/$formula
formula_file=$root/Formula/$formula.rb
tap_root=$(brew --repo "$tap")
tap_formula_file=$tap_root/Formula/$formula.rb
if ! cmp -s -- "$formula_file" "$tap_formula_file"; then
  echo "Install the candidate checkout as $tap in a disposable Homebrew environment." >&2
  exit 1
fi

if [[ -n $(brew list --versions "$formula_name") ]]; then
  echo "$formula_name is already installed. Use a fresh Homebrew environment." >&2
  exit 1
fi

cleanup() {
  if brew list --versions "$formula_name" | grep -q .; then
    brew uninstall "$formula_name"
  fi
}
trap cleanup EXIT

verify_bottle_receipt() {
  brew info --json=v2 "$formula_name" | brew ruby -- -rjson -e '
    formula = JSON.parse(STDIN.read).fetch("formulae").fetch(0)
    version = formula.fetch("versions").fetch("stable")
    unless formula.fetch("installed").any? { |i| i.fetch("poured_from_bottle") && i.fetch("version") == version }
      abort "Missing a poured bottle for #{version}"
    end
    puts "Verified bottle installation for #{version}"
  '
}

case "$mode" in
  archive)
    brew style "$tap_formula_file"
    brew install "$formula_name"
    brew test "$formula_name"
    ;;
  published-bottle)
    brew install --force-bottle "$formula_name"
    brew test "$formula_name"
    verify_bottle_receipt
    ;;
  build-bottle)
    if [[ $(uname -m) != "$3" ]]; then
      echo "Expected $3 for this bottle build." >&2
      exit 1
    fi
    mkdir -p -- "$2"
    cd -- "$2"
    output_entries=$(ls -A)
    if [[ -n $output_entries ]]; then
      echo "Use an empty output directory for the candidate bottle." >&2
      exit 1
    fi
    brew config
    brew install --build-bottle "$formula_name"
    brew bottle --json --no-rebuild \
      --root-url https://github.com/commandzero/homebrew-tools/releases/download/bottles "$formula_name"
    bottles=(tq--*.bottle.tar.gz)
    [[ ${#bottles[@]} -eq 1 && -f ${bottles[0]} ]]
    HOMEBREW_NO_AUTOREMOVE=1 brew uninstall "$formula_name"
    # A local path does not grant the formula trust of a qualified install.
    brew trust --formula "$formula_name"
    HOMEBREW_DEVELOPER=1 brew install --force-bottle "$PWD/${bottles[0]}"
    brew test "$formula_name"
    binary=$(brew --prefix "$formula_name")/bin/tq
    "$binary" --version
    actual=$(printf '"a\\u0001b"\n' | "$binary" -i toon -o json -c explode)
    [[ $actual == '[97,1,98]' ]]
    verify_bottle_receipt
    brew ruby -- -rjson -rfileutils -e '
      ARGV.each do |path|
        JSON.parse(File.read(path)).each_value do |metadata|
          metadata.fetch("bottle").fetch("tags").each_value do |tag|
            source = tag.fetch("local_filename")
            target = tag.fetch("filename")
            FileUtils.mv(source, target) unless source == target
          end
        end
      end
    ' ./*.bottle.json
    ;;
esac

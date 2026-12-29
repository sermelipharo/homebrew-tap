#!/bin/bash
# Points each cask at the latest stable release of its app.
# A rebuilt release with the same version is picked up by its new checksum.
set -euo pipefail
cd "$(dirname "$0")/.."

update()
{ # cask, repository, archive name with VERSION in place of the number
  local cask="Casks/$1.rb" repo="$2" release tag version asset digest current old actual tmp
  release=$(gh api "repos/${repo}/releases/latest")
  tag=$(jq -r .tag_name <<<"${release}")
  # Release data ends up in Ruby code: accept nothing but plain numbers and hex.
  [[ ${tag} =~ ^v[0-9]+(\.[0-9]+){1,3}$ ]] || {
    echo "::error::${repo}: unexpected tag"; return 1
  }
  version=${tag#v}
  asset=${3/VERSION/${version}}
  digest=$(jq -r --arg n "${asset}" '.assets[] | select(.name == $n) | .digest // empty' <<<"${release}")
  [[ ${digest} =~ ^sha256:[0-9a-f]{64}$ ]] || {
    echo "::error::${repo}: no checksum for ${asset}"; return 1
  }
  digest=${digest#sha256:}

  current=$(sed -n 's/^  version "\(.*\)"$/\1/p' "${cask}")
  old=$(sed -n 's/^  sha256 "\(.*\)"$/\1/p' "${cask}")
  if [[ ${version} == "${current}" && ${digest} == "${old}" ]]
  then
    echo "$1 ${current} is current"
    return
  fi
  if [[ $(printf '%s\n%s\n' "${current}" "${version}" | sort -V | tail -1) != "${version}" ]]
  then
    echo "::error::$1: ${version} is older than ${current}"
    return 1
  fi

  tmp=$(mktemp)
  curl -fsSL --retry 3 -o "${tmp}" "https://github.com/${repo}/releases/download/${tag}/${asset}"
  actual=$(shasum -a 256 "${tmp}" | cut -d' ' -f1)
  rm -f "${tmp}"
  [[ ${actual} == "${digest}" ]] || {
    echo "::error::$1: checksum mismatch"; return 1
  }

  sed -e "s/^  version \".*\"$/  version \"${version}\"/" \
    -e "s/^  sha256 \".*\"$/  sha256 \"${digest}\"/" "${cask}" >"${cask}.new"
  mv "${cask}.new" "${cask}"
  echo "$1 ${current} -> ${version}"
}

# One app's broken release must not hold back the others.
failed=0
run() { (
  set -e
  update "$@"
); }
for entry in \
  "qbittorrent-neo sermelipharo/qBittorrent-Neo qBittorrent-Neo-VERSION-arm64.zip" \
  "qbit-neors sermelipharo/qBit-NeoRS qBit-NeoRS-VERSION-arm64.zip" \
  "tinycast-space sermelipharo/tinycast-space Tinycast-VERSION.zip"
do
  read -r cask repo archive <<<"${entry}"
  set +e
  run "${cask}" "${repo}" "${archive}"
  status=$?
  set -e
  if ((status != 0)); then failed=1; fi
done
exit "${failed}"

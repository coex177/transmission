#!/usr/bin/env bash
# Replay the local customisations on top of a newer upstream release.
#
#   ./update-from-upstream.sh           # list the newest upstream tags
#   ./update-from-upstream.sh 4.1.4     # rebase onto tag 4.1.4

set -euo pipefail
cd "$(dirname "$(readlink -f "$0")")"

BRANCH=custom-ui-tweaks

echo ">> fetching upstream"
git fetch upstream --tags --quiet

TAG=${1:-}
if [[ -z $TAG ]]; then
    echo
    echo "Newest upstream tags:"
    git tag --sort=-v:refname | head -10 | sed 's/^/  /'
    echo
    echo "Currently based on: $(git describe --tags --abbrev=0 "$BRANCH"^ 2>/dev/null || echo unknown)"
    echo "Re-run with a tag, e.g.: $0 4.1.4"
    exit 0
fi

git rev-parse -q --verify "refs/tags/$TAG" >/dev/null || { echo "!! no such tag: $TAG"; exit 1; }

echo ">> rebasing $BRANCH onto $TAG"
git checkout "$BRANCH"

if ! git rebase "$TAG"; then
    echo
    echo "!! Conflicts while replaying your commits onto $TAG."
    echo "!! Fix the files, then:  git add -A && git rebase --continue"
    echo "!! Or back out entirely: git rebase --abort"
    exit 1
fi

echo ">> syncing submodules"
git submodule update --init --recursive

echo
echo ">> rebased cleanly onto $TAG. Next:"
echo "     ./rebuild-and-install.sh          # build + install, then test it"
echo "     git push --force-with-lease origin $BRANCH"

# --node 22 --shards 5
export CYPRESS_INSTALL_BINARY=0
yarn install --frozen-lockfile >/tmp/i.log 2>&1 || { tail -40 /tmp/i.log; exit 1; }
case $SHARD in
0|4) yarn vitest --run --shard=$((SHARD/4+1))/2 2>&1 | tail -80 ;;
1) yarn type-check 2>&1 | tail -40 ;;
2) f=$(git diff --name-only origin/main...HEAD 2>/dev/null || true)
   git fetch -q --depth=50 https://github.com/frappe/frappe-ui.git main
   f=$(git diff --name-only $(git merge-base HEAD FETCH_HEAD 2>/dev/null || echo FETCH_HEAD) HEAD -- src docs .changeset)
   echo "$f"; for x in $f; do yarn -s prettier --check $x || yarn -s prettier $x | diff $x - || true; done
   yarn api:check 2>&1 | tail -30; yarn docs:check 2>&1 | tail -20 ;;
3) # the new tests against the old code: expected to fail
   git fetch -q --depth=50 https://github.com/frappe/frappe-ui.git main
   T=$(git diff --name-only $(git merge-base HEAD FETCH_HEAD) HEAD -- src | grep "\.test\." )
   git checkout -q FETCH_HEAD -- $(git diff --name-only --diff-filter=M FETCH_HEAD HEAD -- src | grep -v "\.test\.")
   yarn vitest --run $T 2>&1 | grep -E "✓|×|FAIL|Tests|passed|failed" | head -40 || true ;;
esac

# luatest

[![codecov](https://codecov.io/gh/mblayman/luatest/branch/main/graph/badge.svg?token=DBYXXLQXKB)](https://codecov.io/gh/mblayman/luatest)

A Lua test runner

Lua has a handful of test runners like Busted.
These tools are good, but the ones that I've encountered use a BDD-style.
My preferences have moved away from BDD-style runners
(for reasons that I may document elsewhere at a later time).

The goal of this test runner is provide a fairly opinionated test runner
in the style of pytest for Python.
The feature set will be highly constrained initially
to satisfy my use cases and keep maintenance light.

Assertion functionality is delegated to `luassert`.

```bash
$ luatest
Collected 24 tests

tests/test_collection.lua .....
tests/test_coverage.lua .
tests/test_executor.lua ..
tests/test_reporter.lua ................

24 passed in 0.0s
```

## Install

luatest is tested on Lua 5.4 and 5.5.

```bash
luarocks install luatest
```

## Features

1. Discover, collect, and execute test code.
2. Measure code coverage via luacov.

### Test filtering

You can execute a subset of your test suite
by using positional arguments to luatest.
These arguments can be in one of three forms,
and these forms can be used in combination.
The three forms are:

1. A directory within the test suite will collect tests within that directory.
2. A test file within the test suite will collect all tests within that file.
3. A test file with a test name, separated by `::`, will collect an individual test.

Here's an example invocation (using verbose output)
from luatest's own test suite
to illustrate.

```bash
$ luatest --verbose \
    tests/test_executor.lua \
    tests/test_collection.lua::test_collects_test_modules
Searching /Users/matt/projects/luatest/tests
Collected 3 tests

tests/test_collection.lua::test_collects_test_modules PASSED
tests/test_executor.lua::test_fail PASSED
tests/test_executor.lua::test_pass PASSED

3 passed in 0.0s
```

### stdout/stderr capturing

By default, luatest will attempt to capture any usage of stdout and stderr
via `io.stdout`, `io.stderr`, or `print`.
Anything captured during test exeuction will be stored upon failures
and displayed with assertion detail diagnostics.

To disable this behavior, use the `--no-capture` flag.

## Configuration

luatest checks for configuration from two sources:

1. Command line flags
2. A configuration file named `luaproject.toml`

### Command line flags

See `luatest -h` for the full list of all available flags.

* `--cov` - Use this flag to measure code coverage for a given directory.
* `--no-capture` - Use this flag to disable stdout/stderr capturing.

### Configuration file

The `luaproject.toml` example is shown below with inline comments
to explain the supported configuration.
Each configuration value shows the default configuration.

```toml
# All configuration options are under the tool.luatest table.
[tool.luatest]

# The directory to search when looking for tests.
tests_dir = "tests"

# The pattern that will be used to discover test modules.
# This default pattern will match a file that looks like "test_<something>.lua".
test_file_pattern = "test_.+%.lua"
```

## Test files

By default, luatest will search for files in a top-level `tests` directory.
A test file should be standard Lua module.
luatest will execute every function that is added
to the test file's module table.

This is an example file to show what your test module may look like.
Assume that this file is `tests/test_example.lua`

```lua
local assert = require "luassert"

local my_module = require "my_module"

local tests = {}

-- my_func answers the meaning of life.
function tests.test_my_func()
    local meaning_of_life = my_module.my_func()

    assert.is_equal(42, meaning_of_life)
end

return tests
```

## Making releases

The commands below use release `0.4` as an example. Replace it with the
version being released throughout. The rock version is `0.4-1`, and the
Git tag is `v0.4`.

### Prepare the PR

1. Update `CHANGELOG.md` with the release version and date in
   `v0.4 - YYYY-MM-DD` format.
2. Generate the release rockspec from the development rockspec, explicitly
   setting the source tag:

   ```bash
   luarocks new_version luatest-dev-1.rockspec 0.4 \
     --tag v0.4 --dir rockspecs
   luarocks lint rockspecs/luatest-0.4-1.rockspec
   ```

3. Check that the generated rockspec has `version = "0.4-1"`,
   `source.tag = "v0.4"`, and dependencies matching `luatest-dev-1.rockspec`.
   Leave historical release rockspecs unchanged.
4. Include the changelog and release rockspec in the PR. Wait for the tests
   and coverage checks to pass, then merge.

### Publish the release

1. Update local `main` and confirm that the working tree is clean:

   ```bash
   git switch main
   git pull --ff-only
   git status --short
   ```

2. Create an annotated tag on the merged release commit and push it:

   ```bash
   git tag -a v0.4 -m "0.4"
   git push origin v0.4
   ```

3. Install the release rockspec into a fresh tree for each CI-tested Lua
   version, currently 5.4 and 5.5. Run this example once for each version,
   changing `--lua-version` accordingly:

   ```bash
   release_tree="$(mktemp -d)"
   luarocks --lua-version=5.5 --tree="$release_tree" \
     install rockspecs/luatest-0.4-1.rockspec
   "$release_tree/bin/luatest" --help
   ```

   Use `luarocks install`, not `luarocks make`, to verify that LuaRocks can
   fetch and install the tagged source. Run the installed CLI against a
   small test suite in a separate project. Do not run this smoke test from
   the luatest checkout, where local modules take precedence over installed
   modules.

4. With `LUAROCKS_KEY` set in the environment, upload the release rockspec.
   This command also builds the source rock locally:

   ```bash
   luarocks upload rockspecs/luatest-0.4-1.rockspec \
     --api-key="$LUAROCKS_KEY"
   ```

5. Verify the published package using another fresh tree for each tested
   Lua version, then repeat the smoke test in the separate project:

   ```bash
   release_tree="$(mktemp -d)"
   luarocks --lua-version=5.5 --tree="$release_tree" install luatest 0.4-1
   "$release_tree/bin/luatest" --help
   ```

Do not move a published release tag. For a packaging-only correction, add a
new rockspec revision, such as `0.4-2`, using the same source tag. For a
source-code correction, make a new release with a new tag.

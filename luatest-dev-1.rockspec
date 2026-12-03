rockspec_format = "3.0"
package = "luatest"
version = "dev-1"

source = {url = "git+https://github.com/mblayman/luatest"}

description = {
    summary = "A Lua test runner",
    detailed = "A Lua test runner",
    homepage = "https://github.com/mblayman/luatest",
    license = "MIT"
}

dependencies = {
    "lua >= 5.1, < 5.6", -- Testing against 5.4 and 5.5
    "ansicolors", -- For colors in the output
    "argparse >= 0.7.2", -- For parsing command line arguments
    "inspect", -- Debugging only
    "lua-toml", -- For configuration file support
    "luassert", -- The assertions that tests should use
    "luacov >= 0.17.0", -- For collection test coverage metrics
    "luacov-reporter-lcov", -- Report coverage data in lcov format
    "penlight >= 1.15.0" -- Utilities used throughout the library
}

build = {type = "builtin", install = {bin = {"bin/luatest"}}}

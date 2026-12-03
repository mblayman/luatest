# Changelog

## v0.4 - 2026-12-02

* Support Lua 5.5, including compatible dependency versions and CI coverage.

## v0.3 - 2025-11-11

* Fix failure reporting to show test failure counts instead of test file counts.

## v0.2 - 2023-07-16

* Validate the tests directory before trying collection.
* Validate the coverage directory before initializing coverage.
* Prefer source files over a local installation in a LuaRocks tree.

## v0.1 - 2023-07-14

* Initial release
* Runs any discovered tests
* Measure code coverage
* Filters tests with positional arguments
* Captures stdout/stderr
* Controls configuration with configuration file.

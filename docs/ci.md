# CI and Image Publishing

This repo is designed to build and test images via CI (e.g. GitHub Actions) and publish them to a container registry.

## Tagging

A suggested convention is:

- `ghcr.io/<org>/<stack>:<flavor>-<version>`

Examples:
- `ghcr.io/<org>/zephyr:sdk-0.16.1-arm`
- `ghcr.io/<org>/yocto:4.0-arm`
- `ghcr.io/<org>/baremetal:arm-none-eabi-13`
- `ghcr.io/<org>/rust:embedded-arm-1.78`
- `ghcr.io/<org>/ros2:humble-minimal`
- `ghcr.io/<org>/testing:c-unity`

CI workflows can build selected stacks/flavors, run smoke tests, and (optionally) push tags.
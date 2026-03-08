# Unity basic example

This is a minimal Unity C test example used for smoke testing the `testing/c-cpp/unity` image.

## How to run

1. Build the image from the repo root:

   docker build -t testing-c-unity testing/c-cpp/unity

2. Run the container and execute the tests:

   docker run --rm -it \
       -v "$PWD":/work \
       -w /work/testing/c-cpp/unity/examples/basic/test \
       testing-c-unity \
       make run

   Where:
   - `--rm` removes the container after it exits.
   - `-it` runs it interactively so you see test output.
   - `-v "$PWD":/work` mounts your current project into `/work` inside the container.
   - `-w /work/testing/c-cpp/unity/examples/basic/test` sets the working directory for running `make run`.
   - `testing-c-unity` is the Unity image you built.
   - `make run` builds and runs the Unity tests as defined in the Makefile.

3. Run the container and enter commands manually:

   docker run --rm -it \
       -v "$PWD":/work \
       -w /work/testing/c-cpp/unity/examples/basic/test \
       testing-c-unity \
       /bin/bash

   Where:
   - `--rm` removes the container after it exits.
   - `-it` keeps an interactive shell open so you can type commands.
   - `-v "$PWD":/work` mounts your current project into `/work` inside the container.
   - `-w /work/testing/c-cpp/unity/examples/basic/test` sets the starting directory inside the container.
   - `testing-c-unity` is the Unity image you built.
   - `/bin/bash` drops you into a shell instead of running `make` directly.

   Inside the container shell, you can then run, for example:

   make run

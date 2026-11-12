# PARSEC Benchmark RISC-V Edition

PARSEC benchmarks for native Linux and RV64 Linux, with optional NEMU
checkpoint/profiling hooks. The default build is static and uses pthreads;
freqmine always uses OpenMP.

## Dependencies

On Debian/Ubuntu, install the build tools and native development libraries:

```sh
sudo apt-get install build-essential autoconf automake libtool pkg-config gettext curl \
    libssl-dev zlib1g-dev libgsl-dev libjpeg-dev libglib2.0-dev libxml2-dev \
    libffi-dev libpcre2-dev
```

For cross compilation, also install `gcc-riscv64-linux-gnu` and
`g++-riscv64-linux-gnu`, then download the bundled target libraries:

```sh
./install_rv_libs.sh
```

The installer verifies the release archive's SHA-256 checksum and extracts it
into the ignored `parsec_rv_libs/` directory. Set `RV_LIB_PREFIX` to use another
installation. Compiler tools can be overridden through `CC`, `CXX`, `AR`, etc.,
or `CROSS_COMPILE_PREFIX`. Libraries must match the compiler's RV64 Linux ABI.

## Build

```sh
./build.sh -p all                 # Native Linux, normal mode
./build.sh -p all -r              # RV64 Linux, normal mode
./build.sh -p blackscholes -r -u checkpoint
./build.sh -p blackscholes -r -u profiling
./build.sh -p bodytrack -v openmp -j 8
```

Options: `-p program|all`, `-r` for RV64, `-v pthreads|openmp`,
`-u normal|checkpoint|profiling`, and `-j jobs` (default: 8, or `$JOBS`).
The default program is blackscholes. `USE_STATIC=no` enables dynamic linking.
Build commands return nonzero on any failed target, including with `-p all`.

Binaries are installed into `<program>/build/<platform>/<usage>/bin/`;
objects and generated configuration files stay inside the corresponding build
folder. Object directories are separate for pthreads and OpenMP builds.

`all` contains blackscholes, bodytrack, canneal, dedup, facesim, ferret,
fluidanimate, freqmine, streamcluster, swaptions, x264 and vips. Only
blackscholes and bodytrack provide separate OpenMP implementations; freqmine
always selects OpenMP, and the other thread-based programs select pthreads.
The vips and x264 build variants use their existing threading implementation.
x264 falls back to C code on native hosts without yasm.

`raytrace` remains experimental and is excluded from `all`. It needs additional
OpenGL/GLU/GLUT libraries and retains x86-specific code; RV64 support is not
complete. `USE_STATIC=no ./build.sh -p raytrace` can be used to investigate it
on a suitably configured native host.

## Inputs and execution

The repository includes losslessly compressed `test` and `simdev` inputs.
Identical sets share one archive through a relative symbolic link.
Streamcluster and swaptions generate their inputs internally. To install
`simsmall`, `simmedium` and `simlarge` inputs:

```sh
./install_inputs.sh
```

The installer verifies the release checksum. These larger input sets and their
download archive are ignored by Git. Runners accept both bundled `.tar.gz`
inputs and downloaded `.tar` inputs.

```sh
./run.sh -p blackscholes -i test -n 2
./run.sh -p swaptions -i simdev -n 2
./run.sh -p blackscholes -r -i test -n 2   # On an RV64 Linux machine
RUNNER=qemu-riscv64 ./run.sh -p blackscholes -r -n 2  # On a host with qemu-user
```

Run options also include `-v pthreads|openmp` and
`-u normal|checkpoint|profiling`. Swaptions `test` has only one swaption, so use
one thread or a larger input. Run outputs go into `<program>/build/<platform>/run/`.

RV64 checkpoint/profiling binaries contain NEMU-specific custom instructions.
Use the matching simulator for those modes; ordinary QEMU user mode can run
the normal binaries.

## RISC-V package

After building all RV64 targets:

```sh
./gen_rv_pack.sh -i 'test simdev' -u normal
```

The ignored `parsec_rv_pack/` contains benchmark executables, selected inputs and portable
shell runners. Auxiliary library tools are omitted to keep the package small.
Copy it to the target and use its `run.sh -r`. Packaging checks
for missing inputs/binaries before replacing an existing package and copies
symbolic-link inputs as regular archives, so selecting only `test` also works.

See [BUILD_VALIDATION.md](BUILD_VALIDATION.md) for the latest local validation
and the limits of those checks.

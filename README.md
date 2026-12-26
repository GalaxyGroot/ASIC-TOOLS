# ASIC-TOOLS

A small Docker image with the command-line tools that rSVsim and rMagic can call:

| Tool | Version | For |
|---|---|---|
| Verilator | 5.054 | fast Verilog/SystemVerilog simulation |
| Icarus Verilog | 13.0 | Verilog simulation with X and Z |
| ngspice | 47 | analog and transistor simulation |
| IRSIM | 9.7.121 | switch-level simulation of extracted layouts |
| Netgen | 1.5.337 | layout versus schematic (LVS) |

PDKs are not included: the image [`open-pdks`](https://github.com/GalaxyGroot/OPEN-PDKs) has them.

The examples say `asic-tools`: use `ghcr.io/galaxygroot/asic-tools`, or build it yourself:

```sh
docker pull ghcr.io/galaxygroot/asic-tools
```

## Build and test

```sh
docker build -t asic-tools .
docker run --rm asic-tools sh /opt/test/run.sh
```

## Use

Your folder is `/work` in the container:

```sh
docker run --rm -v "D:/my/design:/work" asic-tools ngspice -b tb.cir
docker run --rm -i -v "D:/my/design:/work" asic-tools irsim scmos100.prm counter.sim
```

IRSIM does not switch on its supplies by itself: start with `h Vdd` and `l GND`.

With rSVsim:

```sh
rsvsim config set docker.image asic-tools
rsvsim config set build.backend docker      # Verilator
rsvsim config set spice.backend docker      # ngspice, from rSVsim 0.1.7
```

With rMagic, for `irsim` and `lvs`:

```tcl
edatools docker asic-tools
```

## Update a tool

Change its version at the top of `Dockerfile`, build, and run the test.

## Releases

A tag such as `v1.0.0` builds and tests the image on GitHub and publishes it with that version and
as `latest`, for Intel/AMD and ARM computers.

## Licences

The files of this repository are under the MIT licence. Each tool keeps its own licence: the texts are in `/opt/licenses`, and `/opt/versions.txt` lists
the exact versions and where their source code is.

# JasperGold Formal Verification Labs

Formal verification labs in Cadence JasperGold: SystemVerilog and VHDL designs, Tcl proof scripts, black-box examples and small property-checking exercises. JasperGold session folders and logs are not in the repo.

## Project structure

- `BlackBox1` - SystemVerilog black-box setup with checker and bind files.
- `BlackBox2` - black-box model exercise with a JasperGold Tcl flow.
- `Tasks` - VHDL design with SystemVerilog top-level harness and Makefile.
- `Game` - SystemVerilog exercise based on the `panex` module.

## Requirements

- Cadence JasperGold available in the shell.
- A working command or wrapper for launching Tcl flows. The Makefile defaults to `jaspergo`, but it can be overridden with `JASPER=...`.

## Run one lab

```sh
cd BlackBox1
jaspergo do.tcl
```

For an interactive JasperGold console, open JasperGold and run:

```tcl
source do.tcl
```

## Run from the repo root

```sh
make BlackBox1
make BlackBox2
make Tasks
make Game
```

To run every lab target:

```sh
make all
```

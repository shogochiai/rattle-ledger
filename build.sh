#!/bin/sh
# Builds the program `ledger` with one command of the compiler, and checks no proof: sh build.sh RATTLE OUT, in the folder of this repository's public copy.
#   RATTLE  the folder `rattle` of a checkout of https://github.com/anthropics/rattle, with linux-calls.patch of rattle-std in it and its compiler built
#   OUT     the program
# The units that this repository borrows from rattle-std lie in `from`, and from/UNITS names each of them below those that it needs.
set -eu
crates='' below=''
crate() { crates="$crates $1=$2$below" below="$below,$1"; }
for name in core os access heap global alloc std; do crate $name "$1/library/$name/src/lib.rt"; done
for name in $(sed -n 's/^taken \([^ ]*\).*/\1/p' from/UNITS); do crate "$name" "from/$name/src/lib.rt"; done
for name in $(sed -n 's/^lib \([^ ]*\).*/\1/p' UNITS); do crate "$name" "units/$name/src/lib.rt"; done
crate ledger units/ledger/src/main.rt
"${COMPILER:-$1/build/rattle}" build --unproved --library-crates core,os,access,heap,global,alloc,std --crate-name ledger --output "$2" $crates

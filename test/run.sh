#!/bin/sh
# Check every tool in the image:  docker run --rm asic-tools sh /opt/test/run.sh
T=/opt/test; W=$(mktemp -d); cd "$W" || exit 1; bad=0
check() { # name, expected text, file
  if grep -q "$2" "$3"; then echo "ok    $1"; else echo "FAIL  $1"; tail -15 "$3"; bad=1; fi
}
verilator --binary --timing -Wno-fatal --top-module counter_test $T/counter.v >v.log 2>&1
./obj_dir/Vcounter_test >>v.log 2>&1
check "verilator: counter" "COUNTER OK" v.log
verilator --binary --timing --trace-fst --Mdir fst --top-module trace_test $T/trace.v >f.log 2>&1
./fst/Vtrace_test >>f.log 2>&1; [ -s trace.fst ] && echo "TRACE OK" >>f.log
check "verilator: FST trace" "TRACE OK" f.log
iverilog -g2012 -o c.vvp $T/counter.v >i.log 2>&1; vvp c.vvp >>i.log 2>&1
check "iverilog: counter" "COUNTER OK" i.log
cp $T/inv_tb.cir $T/inv_flat.spice .; ngspice -b inv_tb.cir >n.log 2>&1
awk '/^low /{l=$3} /^high /{h=$3} END{if (h>4.9 && l<0.1 && l>-0.1) print "INVERTER OK"}' n.log >>n.log
check "ngspice: inverter" "INVERTER OK" n.log
irsim scmos100.prm $T/counter.sim <$T/counter.irsim >r.log 2>&1
grep -o 'bits=[01X]*' r.log | tr '\n' ' ' >>r.log
check "irsim: 4-bit counter layout" "bits=0001 bits=0010 .*bits=1110 bits=1111 bits=0000" r.log
for s in good badwire badsize; do
  netgen -batch lvs "$T/inv_layout.spice inv" "$T/inv_$s.spice inv" $T/netgen_setup.tcl $s.out >$s.log 2>&1
done
check "netgen: right schematic matches" "Netlists match uniquely" good.out
check "netgen: wrong wire is found" "Netlists do not match" badwire.out
check "netgen: wrong width is found" "W circuit1: 8e-06" badsize.out
exit $bad

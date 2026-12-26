permute default
property default
foreach d {nfet pfet} { foreach c {1 2} {
  catch {permute "-circuit$c $d" 1 3}
  catch {property "-circuit$c $d" remove as ad ps pd}
  catch {property "-circuit$c $d" tolerance {w 0.01} {l 0.01}}
}}

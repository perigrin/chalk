our $d = 0; sub depth { my $n = shift; local $d = $d + 1; return $n ? depth($n - 1) : $d } print depth(3), " $d\n";

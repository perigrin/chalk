use strict; sub s2 { my $n = shift; ref($n) eq "ARRAY" ? @$n[0, 1] : @$n{qw(a b)} } print join(",", s2([1, 2]), s2({a => 3, b => 4})), "\n";

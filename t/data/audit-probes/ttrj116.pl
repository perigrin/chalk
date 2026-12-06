use strict; sub s2 { my $n = shift; return @$n[0, 1] if ref($n) eq "ARRAY"; return @$n{qw(a b)} } print join(",", s2([1, 2]), s2({a => 3, b => 4})), "\n";

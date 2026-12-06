use strict; sub s2 { my $n = shift; my @r; if (ref($n) eq "ARRAY") { @r = @$n[0, 1] } else { @r = @$n{qw(a b)} } @r } print join(",", s2([1, 2]), s2({a => 3, b => 4})), "\n";

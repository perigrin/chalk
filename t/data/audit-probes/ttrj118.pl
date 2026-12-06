use strict; for my $n ([1, 2], {a => 3}) { my @c = ref($n) eq "ARRAY" ? @$n[0, 1] : @$n{"a"}; print "@c;" } print "\n";

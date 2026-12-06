use strict; my $n = {a => 1}; my @c = ref($n) eq "ARRAY" ? @$n[0, 1] : @$n{"a"}; print "@c\n";

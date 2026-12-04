my $x; for $x (1..3) { last } print defined $x ? "d" : "u", "\n"; for $x (1..3) { } print defined $x ? "d" : "u", "\n";

my $x = 7; for $x (reverse 1..3) { last if $x == 2 } print "$x\n"; for $x (map { $_ } 1..3) { last } print "$x\n";

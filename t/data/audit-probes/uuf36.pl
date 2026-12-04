use feature 'try'; no warnings; my $s = 0; for my $i (1..3) { try { $s += $i; die "x\n" if $i == 2; $s += 10 } catch ($e) { $s += 100 } } print "$s\n";

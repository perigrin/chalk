my $s = 0; for my $i (1..3) { my $ok = eval { $s += $i; die "x\n" if $i == 2; $s += 10; 1 }; $s += 100 unless $ok } print "$s\n";

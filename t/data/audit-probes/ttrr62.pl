my @n = (2, 7, 11, 15); my $t = 9; my %ix; my @ans; for my $i (0 .. $#n) { if (exists $ix{$t - $n[$i]}) { @ans = ($ix{$t - $n[$i]}, $i); last } $ix{$n[$i]} = $i } print "@ans\n";

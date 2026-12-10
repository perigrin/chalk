my @a = (1, 2, 3); my $n = 0; for (@a) { $n++; $_ += $n; last if $n == 2 } print "@a\n";

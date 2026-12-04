my @a = (1,2,3); my $s = join ",", map { $_ // "u" } grep({ $_ > 1 } @a), do { $a[1] = 9; "d" }; print "$s\n";

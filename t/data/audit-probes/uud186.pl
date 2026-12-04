my @a = (1,2,3); my $s = join ",", map { $_ // "u" } map({ $_ + 0 } @a), do { $a[1] = 9; "d" }; print "$s\n";

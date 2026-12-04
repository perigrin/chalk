my @a = (1,2,3); my $s = join ",", map { $_ // "u" } shift(@a), do { $a[0] = 9; "d" }; print "$s\n";

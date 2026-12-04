my @a = (1,2,3); my $s = join ",", map { $_ // "u" } reverse(@a), do { $a[1] = 9; "d" }; print "$s\n";

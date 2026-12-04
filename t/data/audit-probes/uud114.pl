my @a = (1,2,3); my $s = join ",", map { $_ // "u" } $a[0], do { unshift @a, 9; "d" }; print "$s\n";

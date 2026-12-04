my @a = (1,2,3); my $s = join ",", map { $_ // "u" } (grep { 1 } @a)[1], do { $a[1] = 9; "d" }; print "$s\n";

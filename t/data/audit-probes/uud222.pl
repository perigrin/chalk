my @a = (1,2,3); my $s = join ",", map { $_ // "u" } "@a", do { push @a, 9; "d" }; print "$s\n";

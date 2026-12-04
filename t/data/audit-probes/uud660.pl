eval { die "a\n" }; my $s = join ",", map { $_ // "u" } $@, do { eval { die "b\n" }; "d" }; print "$s\n";

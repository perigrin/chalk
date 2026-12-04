eval { die "a\n" }; my @l = ($@, eval { die "b\n" }); print join(",", map { $_ // "u" } @l), "\n";

eval { die "a\n" }; sub c { eval { die "b\n" }; "c" } my @l = ($@, c()); print join(",", map { $_ // "u" } @l), "\n";

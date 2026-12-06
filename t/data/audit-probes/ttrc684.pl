my $x = "a"; sub c { $x = "z"; "c" } my @l = (uc $x, c()); print join(",", map { $_ // "u" } @l), "\n";

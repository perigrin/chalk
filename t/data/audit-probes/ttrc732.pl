my $x = "a b"; sub c { $x = "z"; "c" } my @l = (split(/ /, $x), c()); print join(",", map { $_ // "u" } @l), "\n";

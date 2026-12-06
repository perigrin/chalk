my $x = "a"; sub c { $x = "z"; "c" } print join(",", map { $_ // "u" } uc $x, c()), "\n";

my $x = "a b"; sub c { $x = "z"; "c" } print join(",", map { $_ // "u" } split(/ /, $x), c()), "\n";

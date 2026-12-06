my $x = "a"; sub c { $x = "z"; "c" } print join(",", map { $_ // "u" } sprintf("%s", $x), c()), "\n";

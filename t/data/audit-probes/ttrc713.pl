my $x = "a"; sub c { $x = "z"; "c" } print join(",", map { $_ // "u" } join("", $x), c()), "\n";

my $x = "a"; sub c { $x = 9; "c" } print join(",", map { $_ // "u" } (my $cp = $x), c()), "\n";

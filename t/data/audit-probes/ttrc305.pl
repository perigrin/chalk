my $x = "a"; my $cp; sub c { $cp = 9; "c" } print join(",", map { $_ // "u" } ($cp = $x), c()), "\n";

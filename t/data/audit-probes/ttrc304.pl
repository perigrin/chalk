my $x = "a"; my $cp; sub c { $cp = 9; "c" } print join(",", map { c(); $_ // "u" } ($cp = $x)), "\n";

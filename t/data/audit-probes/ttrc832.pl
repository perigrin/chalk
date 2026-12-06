my $x = "a"; my $w = \$x; sub c { $w = \"n"; "c" } print join(",", map { $_ // "u" } $$w, c()), "\n";

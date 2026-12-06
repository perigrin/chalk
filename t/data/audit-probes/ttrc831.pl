my $x = "a"; my $w = \$x; sub c { $w = \"n"; "c" } print join(",", map { c(); $_ // "u" } $$w), "\n";

my $x = "a"; sub c { $x = 9; "c" } print join(",", map { c(); $_ // "u" } do { 1; $x }), "\n";

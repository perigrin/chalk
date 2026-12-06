my $x = "a"; sub c { $x = 9; "c" } print join(",", map { c(); $_ // "u" } ref(\$x)), "\n";

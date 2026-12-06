my $x = "a"; sub c { $x = "z"; "c" } print join(",", map { c(); $_ // "u" } sprintf("%s", $x)), "\n";

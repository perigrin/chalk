my $x = "a"; sub c { $x x= 2; "c" } print join(",", map { $_ // "u" } ($x, c())[0, 1]), "\n";

my $x = 1; sub c { $x .= "z"; "c" } print join(",", map { $_ // "u" } ($x, c())[0, 1]), "\n";

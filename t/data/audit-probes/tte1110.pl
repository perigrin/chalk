my $x = 0; sub c { $x ||= 5; "c" } print join(",", map { $_ // "u" } ($x, c())[0, 1]), "\n";

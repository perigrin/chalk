my $x = "abc"; sub c { $x = "xyz"; "c" } print join(",", map { $_ // "u" } (substr($x, 0, 1), c())[0, 1]), "\n";

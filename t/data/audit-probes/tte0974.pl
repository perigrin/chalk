my $x = "a1"; sub c { $x = "b2"; "c" } print join(",", map { $_ // "u" } (($x =~ /(\d)/), c())[0, 1]), "\n";

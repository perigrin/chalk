my $x = "ab"; sub c { $x =~ s/a/Q/; "c" } print join(",", map { $_ // "u" } ($x, c())[0, 1]), "\n";

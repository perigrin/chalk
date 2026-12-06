my $x = "ab"; print join(",", map { $x =~ tr/a/z/; $_ // "u" } $x), "\n";

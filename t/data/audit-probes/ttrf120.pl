my $x = "ab"; print join(",", map { $x =~ s/a/z/; $_ // "u" } $x), "\n";

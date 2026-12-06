my $x = "a\n"; print join(",", map { chomp $x; $_ // "u" } $x), "\n";

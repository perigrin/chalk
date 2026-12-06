my $x = 1; print join(",", map { my $q = \$x; $$q = 9; $_ // "u" } $x), "\n";

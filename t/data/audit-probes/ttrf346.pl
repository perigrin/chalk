my $x = 1; for ($x) { my $q = \$x; $$q = 9; print $_ // "u", "\n" }

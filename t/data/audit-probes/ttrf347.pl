my $x = 1; for my $e ($x) { my $q = \$x; $$q = 9; print $e // "u", "\n" }

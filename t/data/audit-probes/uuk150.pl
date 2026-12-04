my $x = 1; sub rf { \$x } my @o; for my $e (${rf()}) { $x = 9; push @o, $e // "u" } print "@o\n";

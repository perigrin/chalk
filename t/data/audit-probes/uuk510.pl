my $x = 1; my @o; for my $e (defined($x)) { undef $x; push @o, $e // "u" } print "@o\n";

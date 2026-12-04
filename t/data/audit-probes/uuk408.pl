my $x = "a"; my @o; for my $e (lc($x =~ s/a/B/r)) { $x = 9; push @o, $e // "u" } print "@o\n";

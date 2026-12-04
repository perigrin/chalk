my $x = "a"; my $w = 0; my @o; for my $e (($x =~ s/a/b/r)) { $w = 9; push @o, $e // "u" } print "@o\n";

my $x = "a"; my @o; for my $e (($x =~ tr/a/b/r)) { $x = 9; push @o, $e // "u" } print "@o\n";

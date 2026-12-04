my $x = "a"; my @o; for my $e (("q" =~ s/q/b/r)) { $x = 9; push @o, $e // "u" } print "@o\n";

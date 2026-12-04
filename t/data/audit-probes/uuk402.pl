our $x = "a"; my @o; for my $e (($x =~ s/a/b/r)) { $x = 9; push @o, $e // "u" } print "@o\n";

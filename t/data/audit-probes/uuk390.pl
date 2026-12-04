my $x = "a"; my @o; for my $e (($x =~ s/a/b/r)) { my $q = 1; push @o, $e // "u" } print "@o\n";

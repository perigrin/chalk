my $x = "a"; my @o; for my $e (($x =~ s/a/b/gr)) { $x = 9; push @o, $e // "u" } print "@o\n";

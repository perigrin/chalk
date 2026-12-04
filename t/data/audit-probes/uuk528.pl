my $x = [1]; my @o; for my $e (scalar(@$x)) { push @$x, 9; push @o, $e // "u" } print "@o\n";

my $x = 1; my $o = {k => \$x}; my @o; for my $e (${$o->{k}}) { $x = 9; push @o, $e // "u" } print "@o\n";

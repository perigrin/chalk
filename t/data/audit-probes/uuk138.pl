my $x = 1; my %r = (k => \$x); my @o; for my $e (${$r{k}}) { $x = 9; push @o, $e // "u" } print "@o\n";

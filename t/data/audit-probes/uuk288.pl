my %x = (a => 1); my $r = \%x; my @o; for my $e (%$r) { $x{a} = 9; push @o, $e // "u" } print "@o\n";

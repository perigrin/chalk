my %x = (a => 1); my @o; for my $e (values %x) { $x{a} = 9; push @o, $e // "u" } print "@o\n";

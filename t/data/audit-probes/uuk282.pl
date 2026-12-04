my %x = (a => 1); my @o; for my $e (@x{"a"}) { $x{a} = 9; push @o, $e // "u" } print "@o\n";

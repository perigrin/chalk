my %x = (a => 1); my $k = "a"; my @o; for my $e ($x{$k}) { $k = "b"; push @o, $e // "u" } print "@o\n";

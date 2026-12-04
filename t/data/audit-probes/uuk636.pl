my $x = 1; sub id { $_[0] } my @o; for my $e (id($x)) { $x = 9; push @o, $e // "u" } print "@o\n";

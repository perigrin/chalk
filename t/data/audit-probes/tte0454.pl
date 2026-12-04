my $d = {a => [1]}; sub c { $d->{a}[0] = 9; "c" } my @o; for my $e ($d->{a}[0], c()) { push @o, $e // "u" } print "@o\n";

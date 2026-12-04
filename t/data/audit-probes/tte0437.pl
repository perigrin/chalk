my $r = {a => 1}; sub c { $r->{a} = 9; "c" } my @o; for my $e ($r->{a}, c()) { push @o, $e // "u" } print "@o\n";

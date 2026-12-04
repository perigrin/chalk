my %h = (a => 1); sub c { $h{a} = 9; "c" } my @o; for my $e ((values %h), c()) { push @o, $e // "u" } print "@o\n";

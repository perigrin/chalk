my %h = (a => 1, b => 2); sub c { $h{a} = 9; "c" } my @o; for my $e (delete $h{a}, c()) { push @o, $e // "u" } print "@o\n";

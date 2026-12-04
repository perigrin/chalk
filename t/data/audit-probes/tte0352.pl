my %h = (a => 1); sub c { $h{a} = 9; "c" } my @o; for my $e (@h{"a"}, c()) { push @o, $e // "u" } print "@o\n";

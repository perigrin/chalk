my %h = (a => {b => 1}); sub c { $h{a}{b} = 9; "c" } my @o; for my $e ($h{a}{b}, c()) { push @o, $e // "u" } print "@o\n";

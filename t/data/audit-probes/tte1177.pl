my %h = (a => {b => 1}); my @o; push @o, $h{a}{b}, ($h{a}{b} = 9); print join(",", map { $_ // "u" } @o), "\n";

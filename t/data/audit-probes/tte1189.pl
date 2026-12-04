my %h = (a => {b => 1}); my $g = sub { $h{a}{b} = 9; join(",", map { $_ // "u" } @_) }; print $g->($h{a}{b}), "\n";

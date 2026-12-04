my %h = (a => 1); my $g = sub { $h{a} = 9; join(",", map { $_ // "u" } @_) }; print $g->((values %h)), "\n";

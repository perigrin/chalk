my %h = (a => 1, b => 2); my $g = sub { $h{a} = 9; join(",", map { $_ // "u" } @_) }; print $g->(delete $h{a}), "\n";

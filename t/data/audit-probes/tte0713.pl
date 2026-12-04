my @x = (1, 2); my $g = sub { push(@x, 9); join(",", map { $_ // "u" } @_) }; print $g->(scalar(@x)), "\n";

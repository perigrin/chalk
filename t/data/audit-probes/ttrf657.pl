my %x = (k => 1); my $g = sub { $_++ for values %x; my @c = @_; join ",", map { $_ // "u" } @c }; print $g->($x{k}), "\n";

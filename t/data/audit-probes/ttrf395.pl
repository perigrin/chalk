my $x = 1; sub st { $_[0] = 9 } my $g = sub { st($x); my @c = @_; join ",", map { $_ // "u" } @c }; print $g->($x), "\n";

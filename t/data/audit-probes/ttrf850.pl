my $x = 1; my $g = sub { undef $x for 1; my @c = @_; join ",", map { $_ // "u" } @c }; print $g->($x), "\n";

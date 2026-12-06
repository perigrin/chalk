my $x = 1; my $g = sub { undef $x if @_ > 0; my @c = @_; join ",", map { $_ // "u" } @c }; print $g->($x), "\n";

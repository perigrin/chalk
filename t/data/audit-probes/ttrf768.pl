my $x = {k => 1}; my $g = sub { undef $x->{k}; my @c = @_; join ",", map { $_ // "u" } @c }; print $g->($x->{k}), "\n";

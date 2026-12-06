my $x = [1, 2]; my $g = sub { undef $x->[0]; my @c = @_; join ",", map { $_ // "u" } @c }; print $g->($x->[0]), "\n";

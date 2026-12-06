my $x = 1; my $g = sub { { local $_ = 5; $x = $_ }; my @c = @_; join ",", map { $_ // "u" } @c }; print $g->($x), "\n";

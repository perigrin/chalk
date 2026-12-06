our $x = 1; my $g = sub { $main::x = 9; my @c = @_; join ",", map { $_ // "u" } @c }; print $g->($x), "\n";

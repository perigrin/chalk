my $x = 1; my $g = sub { if ($x) { undef $x }; my @c = @_; join ",", map { $_ // "u" } @c }; print $g->($x), "\n";

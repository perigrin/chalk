my $x = 1; my $g = sub { my $i = 0; while ($i++ < 1) { undef $x }; my @c = @_; join ",", map { $_ // "u" } @c }; print $g->($x), "\n";

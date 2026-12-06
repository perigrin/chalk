my $x = 1; my $g = sub { for my $e ($x) { $e = 9 }; my @c = @_; join ",", map { $_ // "u" } @c }; print $g->($x), "\n";

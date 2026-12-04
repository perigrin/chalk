my $x = 1; my $cf = sub { $x }; my $g = sub { $x = 9; join(",", map { $_ // "u" } @_) }; print $g->($cf->()), "\n";

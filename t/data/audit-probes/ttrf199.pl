my $x = 1; my $g = sub { $x ||= 9; $x &&= 8; my @c = @_; join ",", map { $_ // "u" } @c }; print $g->($x), "\n";

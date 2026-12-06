my $x = 1; my $g = sub { undef $x if @_ > 0; join ",", map { $_ // "u" } @_ }; print $g->($x), "\n";

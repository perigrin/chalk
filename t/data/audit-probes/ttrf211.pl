my $x; my $u; my $g = sub { $x //= 9; join ",", map { $_ // "u" } @_ }; print $g->($x), "\n";

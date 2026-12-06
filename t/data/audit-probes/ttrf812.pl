my $x = 1; my $g = sub { { local $_ = 5; $x = $_ }; $_[0] // "u" }; print $g->($x), "\n";

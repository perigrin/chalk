my $x = 1; my $g = sub { { local $_ = 5; $x = $_ }; my $v = shift; $v // "u" }; print $g->($x), "\n";

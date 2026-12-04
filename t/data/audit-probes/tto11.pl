my $x = 1; sub h { undef $x } my $g = sub { h(); $_[0] // "u" }; print $g->($x), "\n";

my $x = 1; sub st { undef $x } my $g = sub { st(); $_[0] // "u" }; print $g->($x), "\n";

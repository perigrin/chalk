my $x = 1; sub st { $x = 9 } my $g = sub { st(); $_[0] // "u" }; print $g->($x), "\n";

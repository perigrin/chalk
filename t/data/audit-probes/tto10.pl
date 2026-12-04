my $x = 1; my $h = sub { undef $x }; my $g = sub { $h->(); $_[0] // "u" }; print $g->($x), "\n";

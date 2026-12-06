my $x = 1; sub st { $_[0] = 9 } my $g = sub { st($x); $_[0] // "u" }; print $g->($x), "\n";

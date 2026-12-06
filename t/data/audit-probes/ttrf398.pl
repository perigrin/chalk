my $x = 1; sub st { $_[0] = 9 } my $g = sub { st($x); my $v = shift; $v // "u" }; print $g->($x), "\n";

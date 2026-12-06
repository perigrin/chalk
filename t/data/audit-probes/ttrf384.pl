my $x = 1; sub st { undef $x } my $g = sub { st(); my $v = shift; $v // "u" }; print $g->($x), "\n";

my $x = [1, 2]; my $g = sub { undef $x->[0]; $_[0] // "u" }; print $g->($x->[0]), "\n";

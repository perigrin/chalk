my $x = [1, 2]; my $g = sub { undef $x->[0]; my $v = shift; $v // "u" }; print $g->($x->[0]), "\n";

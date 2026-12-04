my $x = 1; print sub { undef $x; $_[0] // "u" }->($x), "\n";

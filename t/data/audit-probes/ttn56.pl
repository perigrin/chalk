my $x = 1; my $g = sub { my $v = $_[0]; undef $x; $v . ($_[0] // "u") }; print $g->($x), "\n";

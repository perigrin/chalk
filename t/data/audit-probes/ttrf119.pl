my $x = "ab"; my $g = sub { my $b = $_[0] // "u"; $x =~ s/a/z/; $b . "," . ($_[0] // "u") }; print $g->($x), "\n";

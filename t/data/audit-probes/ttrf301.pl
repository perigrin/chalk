my $x = 1; my $rx = \$x; my $g = sub { my $b = $_[0] // "u"; undef $x; $b . "," . ($_[0] // "u") }; print $g->($$rx), "\n";

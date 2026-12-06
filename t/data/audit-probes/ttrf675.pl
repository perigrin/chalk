my %x = (k => 1); my $g = sub { my $b = $_[0] // "u"; $x{k} = 9; $b . "," . ($_[0] // "u") }; print $g->(values %x), "\n";

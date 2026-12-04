sub c1 { my $x = shift; $x and return "t"; () } my @l = (1, c1(0), 2); print "@l\n";

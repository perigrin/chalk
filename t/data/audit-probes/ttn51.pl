my $x = 1; my @l = ($x, undef($x)); print defined $l[0] ? "d" : "u", scalar(@l), "\n";

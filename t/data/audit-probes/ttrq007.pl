our $x = 1; our $y; { local *y = \$x; $y = 5 } print $x, defined $y ? "d" : "u", "\n";

my @x; my $v = ++$x[0][0]; print defined $v ? "[$v]" : "u", defined $x[0][0] ? "[" . $x[0][0] . "]" : "u", "\n";

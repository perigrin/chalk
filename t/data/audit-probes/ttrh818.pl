our $x = 1; my $v = --local $x; print defined $v ? "[$v]" : "u", defined $x ? "[" . $x . "]" : "u", "\n";

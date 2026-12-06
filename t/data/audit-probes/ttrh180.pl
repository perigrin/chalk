my $x = -1; my $v = --$x; print defined $v ? "[$v]" : "u", defined $x ? "[" . $x . "]" : "u", "\n";

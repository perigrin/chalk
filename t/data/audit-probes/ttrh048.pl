my $x = "a"; my $v = --$x; print defined $v ? "[$v]" : "u", defined $x ? "[" . $x . "]" : "u", "\n";

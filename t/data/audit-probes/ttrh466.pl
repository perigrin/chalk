my $x = undef; my $v = --$x; print defined $v ? "[$v]" : "u", defined $x ? "[" . $x . "]" : "u", "\n";

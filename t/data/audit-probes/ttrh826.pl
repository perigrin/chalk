our $x; local $x; my $v = --$x; print defined $v ? "[$v]" : "u", defined $x ? "[" . $x . "]" : "u", "\n";

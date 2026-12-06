my $x = "1e2"; my $v = $x++; print defined $v ? "[$v]" : "u", defined $x ? "[" . $x . "]" : "u", "\n";

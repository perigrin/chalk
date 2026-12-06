my $x = -9223372036854775808; my $v = $x++; print defined $v ? "[$v]" : "u", defined $x ? "[" . $x . "]" : "u", "\n";

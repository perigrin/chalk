my $x = "0x10"; my $v = $x++; print defined $v ? "[$v]" : "u", defined $x ? "[" . $x . "]" : "u", "\n";

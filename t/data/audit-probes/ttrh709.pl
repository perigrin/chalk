my $x = []; my $v = ++$x->[1]; print defined $v ? "[$v]" : "u", defined $x->[1] ? "[" . $x->[1] . "]" : "u", "\n";

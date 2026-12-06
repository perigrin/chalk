my %x = (k => 1); local $x{k}; my $v = $x{k}++; print defined $v ? "[$v]" : "u", defined $x{k} ? "[" . $x{k} . "]" : "u", "\n";

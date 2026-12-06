my %x = (k => "a"); my $v = $x{k}++; print defined $v ? "[$v]" : "u", defined $x{k} ? "[" . $x{k} . "]" : "u", "\n";

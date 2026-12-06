my $x = {}; my $v = $x->{k}--; print defined $v ? "[$v]" : "u", defined $x->{k} ? "[" . $x->{k} . "]" : "u", "\n";

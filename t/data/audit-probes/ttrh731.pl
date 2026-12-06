my $x = {}; my $v = ++$x->{a}{b}; print defined $v ? "[$v]" : "u", defined $x->{a}{b} ? "[" . $x->{a}{b} . "]" : "u", "\n";

my $h = {}; $h->{a}{b}{c} = 1; print exists $h->{a}{b} ? "y" : "n", exists $h->{x}{y} ? "y" : "n", exists $h->{x} ? "y" : "n", "\n";

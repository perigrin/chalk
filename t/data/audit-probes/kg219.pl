our $g = "xx"; my @o = grep { ($g =~ s/x/y/r) } 1, 2; print scalar(@o), "[@o]|\n";

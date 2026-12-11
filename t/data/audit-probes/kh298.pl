our $g = "aa"; my @o = grep { $g =~ s/a/b/ } 1, 2, 3; print scalar(@o), "[$g]|\n";

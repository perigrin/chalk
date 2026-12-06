my %h = (a => 1); my @m = map { $_ .= "k" } keys %h; print join(",", %h), "\n";

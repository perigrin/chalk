my %h = (a => 1); sub set { $_[1] = 9 } set(%h); print join(",", %h), "\n";

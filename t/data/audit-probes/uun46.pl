sub c1 { my $x = shift; $x and return "t"; (); } my %h = (a => c1(0), b => 1); print join(",", map { "$_=" . ($h{$_} // "u") } sort keys %h), "\n";

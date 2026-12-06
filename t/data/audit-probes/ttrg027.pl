my $f = sub { 1 }; sub id { return shift } print id($f) == id($f) ? "same" : "diff", "\n";

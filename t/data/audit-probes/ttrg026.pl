my $f = sub { 1 }; sub id { $_[0] } print id($f) == $f ? "same" : "diff", "\n";

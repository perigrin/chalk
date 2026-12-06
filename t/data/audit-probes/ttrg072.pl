my $r = [1]; sub id { $_[0] } print id($r) == $r ? "same" : "diff", "\n";

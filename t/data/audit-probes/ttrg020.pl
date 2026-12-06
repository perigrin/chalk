sub mk { my $v = shift; sub { $v } } print mk(1) == mk(1) ? "same" : "diff", "\n";

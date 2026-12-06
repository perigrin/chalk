sub mk { my $x; sub { 1 } } print mk() == mk() ? "same" : "diff", "\n";

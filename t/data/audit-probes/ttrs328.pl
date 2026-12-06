sub mk { my $x = 1; sub { $x } } print mk() == mk() ? "same" : "diff", "\n";

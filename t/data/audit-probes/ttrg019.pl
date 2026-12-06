sub mk { sub { 1 } } print mk() == mk() ? "same" : "diff", "\n";

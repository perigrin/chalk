my $v = eval { for my $e (1, 2) { $e++ } 1 }; print $v ? "v" : "died", "\n";

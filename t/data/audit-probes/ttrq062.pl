my %h; sub hv :lvalue { $h{$_[0]} } hv("a") = 1; hv("b") //= 2; hv("a") ||= 3; print join(",", map { "$_=$h{$_}" } sort keys %h), "\n";

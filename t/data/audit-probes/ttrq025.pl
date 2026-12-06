my $n = "nope"; { no strict "refs"; print defined &$n ? "d" : "u", defined ${$n} ? "d" : "u", "\n" }

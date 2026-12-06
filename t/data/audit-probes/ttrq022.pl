our %t = (k => 1); my $n = "t"; { no strict "refs"; print ${$n}{k}, $$n{k}, join(",", keys %$n), "\n" }

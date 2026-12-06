my %h = (a => 1); sub c { $h{a} = 9; "c" } printf("%s-%s-%s\n", values %h, c(), "z");

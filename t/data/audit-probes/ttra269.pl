my %h = (a => 1); sub c { $h{a} = 9; "c" } eval { die values %h, c(), "\n" }; print $@;

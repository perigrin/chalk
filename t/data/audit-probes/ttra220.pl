my %h = (a => 1); sub c { $h{a} = 9; "c" } eval { die @h{"a"}, c(), "\n" }; print $@;

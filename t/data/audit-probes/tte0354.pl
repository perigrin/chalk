my %h = (a => 1); sub c { $h{a} = 9; "c" } my @l = map { $$_ } \(@h{"a"}, c()); print join(",", map { $_ // "u" } @l), "\n";

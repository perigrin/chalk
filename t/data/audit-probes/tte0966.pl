my %h = (a => 1, b => 2); sub c { $h{a} = 9; "c" } my @l = map { $$_ } \(delete $h{a}, c()); print join(",", map { $_ // "u" } @l), "\n";

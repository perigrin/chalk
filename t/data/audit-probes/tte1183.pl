my %h = (a => {b => 1}); sub c { $h{a}{b} = 9; "c" } my @l = reverse($h{a}{b}, c()); print join(",", map { $_ // "u" } @l), "\n";

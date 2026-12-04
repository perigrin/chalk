my %h = (a=>1); my $r = \$h{a}; sub c { $$r = 9; "c" } my @l = (delete($h{a}), c()); print join(",", map { $_ // "u" } @l), "\n";

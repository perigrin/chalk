my %h = (a=>1); my $r = \$h{a}; my @l = (delete($h{a}), $$r = 9); print join(",", map { $_ // "u" } @l), "\n";

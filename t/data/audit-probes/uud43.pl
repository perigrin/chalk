my %h = (a=>1); my @l = (@h{"a"}, $h{a} = 9); print join(",", map { $_ // "u" } @l), "\n";

our %h = (a => 1, b => 2); sub g { local @h{qw(a b)} = (8, 9); print "$h{a}$h{b} " } g(); print "$h{a}$h{b}\n";

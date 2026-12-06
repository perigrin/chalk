my %h = (a => 1); sub c { $h{a} = 9; "c" } print "@{[ values %h, c() ]}\n";

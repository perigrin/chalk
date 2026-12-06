my %h = (a => 1); sub c { $h{a} = 9; "c" } print "@{[ %h, c() ]}\n";

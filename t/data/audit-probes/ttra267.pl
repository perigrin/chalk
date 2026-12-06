my %h = (a => 1); sub c { $h{a} = 9; "c" } print sprintf("%s-%s-%s", values %h, c(), "z"), "\n";

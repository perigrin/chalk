my %h = (a => 1); sub c { $h{a} = 9; "c" } local $, = "-"; local $\ = "\n"; print values %h, c();

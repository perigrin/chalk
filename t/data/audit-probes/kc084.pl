my %h = (a => { b => 1 }); my %c = %h; $c{a}{b} = 9; print "$h{a}{b}\n";

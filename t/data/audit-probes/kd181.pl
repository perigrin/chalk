my %h = (a => { x => 1 }); my %c = %{ $h{a} }; $c{x} = 9; print "$h{a}{x} $c{x}\n";

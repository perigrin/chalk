my %h = (a => {b => 1}); sub c { $h{a}{b} = 9; "c" } my $s = $h{a}{b} . "," . c(); print "$s\n";

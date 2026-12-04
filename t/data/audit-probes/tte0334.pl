my %h = (a => 1); sub c { $h{a} = 9; "c" } my $s = %h . "," . c(); print "$s\n";

my %h = (a => 1); sub c { $h{a} = 9; "c" } my $s = (values %h) . "," . c(); print "$s\n";

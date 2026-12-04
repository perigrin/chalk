my %h = (a => 1); sub c { $h{a} = 9; "c" } my $s = @h{"a"} . "," . c(); print "$s\n";

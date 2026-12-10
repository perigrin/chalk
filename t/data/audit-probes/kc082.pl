my $r = []; push @{ $r->[1] }, 'a' for 1 .. 2; print scalar(@$r), " @{ $r->[1] }\n";

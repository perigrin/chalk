my %h; $h{a} //= []; push @{ $h{a} }, 1; $h{a} //= [9]; my $x = 0; $x ||= 5; my $y = 3; $y &&= 7; print scalar(@{ $h{a} }), " $x $y\n";

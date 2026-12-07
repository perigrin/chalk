my $s = $ENV{CHALK_NO_SUCH} // "a1b22c333"; my @n = $s =~ /(\d+)/g; my $c = 0; $c++ while $s =~ /\d/g; print "@n $c\n";

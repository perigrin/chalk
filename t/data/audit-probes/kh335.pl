my @a = ('b', 'a'); my $cmp = sub { $a .= '.' unless $a =~ /\./; $a cmp $b }; my @s = sort $cmp @a; print "[@a][@s]\n";
